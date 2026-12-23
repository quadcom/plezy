/// The USB meter, read through ArgyllCMS's `spotread` (PLAN_SHA_95). Argyll is
/// downloaded from argyllcms.com on first use (Adrian OK'd that 2026-12-20),
/// checked against a pinned SHA-256, and only `spotread.exe` is kept. Plezy runs
/// it hidden, one reading per call (`-O`): spotread reads keys from the console,
/// not from a pipe, so a long-running session can't be fed over stdin.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../i18n/strings.g.dart';
import '../../utils/app_logger.dart';
import '../../utils/tls_errors.dart';
import 'calibration_math.dart';

class MeterException implements Exception {
  final String message;
  const MeterException(this.message);

  @override
  String toString() => message;
}

/// Something that reads the light of the patch on screen.
abstract class CalibrationMeter {
  String get name;

  /// Told what signal is on screen (only the simulated meter cares).
  void onPatch(List<double> signal, double windowPercent) {}

  Future<Xyz> read();

  Future<void> close() async {}
}

/// The pinned ArgyllCMS download (checked 2026-12-21 on argyllcms.com).
class ArgyllRelease {
  static const version = '3.5.0';
  static const address = 'https://www.argyllcms.com/Argyll_V3.5.0_win64_exe.zip';
  static const size = 35511159;
  static const sha256Hex = 'c80f78ba30e715079a00a14c2e7c9f533c58e6c8fdbc27f2d32b3d7813f9d132';
  static const spotreadEntry = 'Argyll_V3.5.0/bin/spotread.exe';
  static const licenceEntry = 'Argyll_V3.5.0/License.txt';

  static int get megabytes => (size / 1000000).round();
}

typedef MeterProcessRunner = Future<ProcessResult> Function(String executable, List<String> arguments);

/// Finds, downloads and runs ArgyllCMS.
class ArgyllTools {
  ArgyllTools({required this.rootDirectory, http.Client Function()? clientFactory, MeterProcessRunner? run})
    : _clientFactory = clientFactory ?? http.Client.new,
      _run = run ?? _defaultRun;

  final Future<Directory> Function() rootDirectory;
  final http.Client Function() _clientFactory;
  final MeterProcessRunner _run;

  Future<void>? _installing;

  Future<Directory> _dir() async =>
      Directory(p.join((await rootDirectory()).path, 'calibration', 'argyll-${ArgyllRelease.version}'));

  Future<String> spotreadPath() async => p.join((await _dir()).path, 'spotread.exe');

  Future<bool> isInstalled() async => File(await spotreadPath()).exists();

  /// Downloads and unpacks spotread once; [progress] gets 0..1.
  Future<void> install({void Function(double progress)? progress}) =>
      _installing ??= _install(progress).whenComplete(() => _installing = null);

  Future<void> _install(void Function(double progress)? progress) async {
    if (await isInstalled()) return;
    final dir = await _dir();
    await dir.create(recursive: true);
    final zip = File(p.join(dir.path, 'argyll.zip.part'));
    final client = _clientFactory();
    try {
      final response = await client.send(http.Request('GET', Uri.parse(ArgyllRelease.address)));
      if (response.statusCode != 200) {
        throw MeterException('ArgyllCMS download failed (HTTP ${response.statusCode})');
      }
      final sink = zip.openWrite();
      final digestSink = _DigestSink();
      final hasher = sha256.startChunkedConversion(digestSink);
      var received = 0;
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          hasher.add(chunk);
          received += chunk.length;
          progress?.call(math.min(1, received / ArgyllRelease.size));
        }
      } finally {
        await sink.close();
        hasher.close();
      }
      if (digestSink.value.toString() != ArgyllRelease.sha256Hex) {
        throw const MeterException('ArgyllCMS download did not match its checksum');
      }
      final archive = ZipDecoder().decodeBytes(await zip.readAsBytes());
      final wanted = {ArgyllRelease.spotreadEntry: 'spotread.exe', ArgyllRelease.licenceEntry: 'License.txt'};
      for (final file in archive.files) {
        final name = wanted[file.name];
        if (name == null || !file.isFile) continue;
        await File(p.join(dir.path, name)).writeAsBytes(file.content as List<int>, flush: true);
      }
      if (!await isInstalled()) throw const MeterException('spotread.exe was not in the ArgyllCMS download');
    } on MeterException {
      rethrow;
    } on Object catch (e) {
      // A fresh Windows lacks most root certificates until Windows Update has
      // run; say so instead of a bare TLS error (theater PC, 2026-12-22).
      if (isCertificateError(e)) {
        appLogger.w("Calibration: ArgyllCMS download failed: Windows' root certificate list is out of date", error: e);
        throw MeterException(t.calibration.certificates);
      }
      rethrow;
    } finally {
      client.close();
      if (await zip.exists()) await zip.delete();
    }
  }

  /// The meters spotread can see (its usage text lists them under -c).
  Future<List<SpotreadPort>> findMeters() async {
    final result = await _run(await spotreadPath(), const ['-?']);
    return parseSpotreadMeters('${result.stdout}\n${result.stderr}');
  }

  CalibrationMeter meter(SpotreadPort port, {String? displayType}) =>
      ArgyllMeter(name: port.name, spotread: spotreadPath, port: port.port, displayType: displayType, run: _run);

  static Future<ProcessResult> _defaultRun(String executable, List<String> arguments) =>
      Process.run(executable, arguments, stdoutEncoding: latin1, stderrEncoding: latin1);
}

/// A meter on one of spotread's ports (`-c <port>`).
class SpotreadPort {
  final int port;
  final String name;

  const SpotreadPort(this.port, this.name);

  @override
  bool operator ==(Object other) => other is SpotreadPort && other.port == port && other.name == name;

  @override
  int get hashCode => Object.hash(port, name);

  @override
  String toString() => '$port = $name';
}

/// The meters from spotread's usage text: lines like
/// `    2 = 'usb:/bus2/dev3 (X-Rite i1 DisplayPro, ColorMunki Display)'`. Plain
/// serial ports (`1 = 'COM1'`) have no instrument behind them and are left out;
/// the port number is kept, because it is what `-c` wants.
List<SpotreadPort> parseSpotreadMeters(String usage) {
  final out = <SpotreadPort>[];
  for (final match in RegExp(r"^\s+(\d+)\s*=\s*'([^']+)'", multiLine: true).allMatches(usage)) {
    final inner = RegExp(r'\(([^()]+)\)\s*$').firstMatch(match.group(2)!)?.group(1);
    if (inner == null) continue;
    out.add(SpotreadPort(int.parse(match.group(1)!), inner.trim()));
  }
  return out;
}

/// XYZ from one spotread result line: `Result is XYZ: 95.1 100.0 108.7, ...`.
Xyz? parseSpotreadXyz(String output) {
  final match = RegExp(
    r'XYZ:\s*(-?[\d.]+(?:e[-+]?\d+)?)\s+(-?[\d.]+(?:e[-+]?\d+)?)\s+(-?[\d.]+(?:e[-+]?\d+)?)',
    caseSensitive: false,
  ).firstMatch(output);
  if (match == null) return null;
  final values = [for (var i = 1; i <= 3; i++) double.tryParse(match.group(i)!)];
  if (values.any((v) => v == null)) return null;
  return Xyz(math.max(0, values[0]!), math.max(0, values[1]!), math.max(0, values[2]!));
}

class ArgyllMeter extends CalibrationMeter {
  ArgyllMeter({required this.name, required this.spotread, this.port = 1, this.displayType, required this.run});

  @override
  final String name;
  final int port;

  /// spotread's `-y` letter; null keeps the meter's own default.
  final String? displayType;

  /// Where spotread.exe is (it may still be downloading when the meter is made).
  final Future<String> Function() spotread;
  final MeterProcessRunner run;

  @override
  Future<Xyz> read() async {
    final args = [
      '-e',
      '-x',
      '-O',
      '-c',
      '$port',
      if (displayType case final type?) ...['-y', type],
    ];
    final result = await run(await spotread(), args).timeout(
      const Duration(minutes: 2),
      onTimeout: () => throw const MeterException('The meter took too long to answer'),
    );
    final text = '${result.stdout}\n${result.stderr}';
    final xyz = parseSpotreadXyz(text);
    if (xyz == null) {
      // spotread prints "Diagnostic: <why>" and then its whole usage text.
      final lines = text.trim().split('\n').where((l) => l.trim().isNotEmpty).toList();
      final diagnostic = lines.where((l) => l.contains('Diagnostic:')).firstOrNull;
      final tail = (diagnostic?.split('Diagnostic:').last ?? (lines.isEmpty ? 'no output' : lines.last)).trim();
      appLogger.w('Calibration: spotread gave no reading (exit ${result.exitCode}): $tail');
      throw MeterException(tail);
    }
    return xyz;
  }
}

/// A made-up screen for trying the whole flow without a meter: gamma about 2.2,
/// a little blue in the white, 100 cd/m², and a patch that reads slightly low
/// when it's too small to fill the meter's view. Developer use only.
class SimulatedMeter extends CalibrationMeter {
  SimulatedMeter({math.Random? random, this.delay = const Duration(milliseconds: 120)})
    : _random = random ?? math.Random(7);

  final math.Random _random;
  final Duration delay;
  List<double> _signal = const [0, 0, 0];
  double _window = 100;

  static final DisplayModel screen = _buildScreen();

  static DisplayModel _buildScreen() {
    const black = Xyz(0.045, 0.048, 0.055);
    Xyz primary(double x, double y, double lum) => black + Xyz.fromxyY(x, y, lum);
    final curves = [ChannelCurve.power(2.15), ChannelCurve.power(2.25), ChannelCurve.power(2.05)];
    final model = DisplayModel.fit(
      black: black,
      red: primary(0.655, 0.325, 22),
      green: primary(0.290, 0.625, 70),
      blue: primary(0.148, 0.050, 9.5),
      redRamp: {for (var i = 1; i < 10; i++) i / 10: primary(0.655, 0.325, 22 * curves[0].forward(i / 10))},
      greenRamp: {for (var i = 1; i < 10; i++) i / 10: primary(0.290, 0.625, 70 * curves[1].forward(i / 10))},
      blueRamp: {for (var i = 1; i < 10; i++) i / 10: primary(0.148, 0.050, 9.5 * curves[2].forward(i / 10))},
    );
    return model!;
  }

  @override
  String get name => 'Simulated meter';

  @override
  void onPatch(List<double> signal, double windowPercent) {
    _signal = signal;
    _window = windowPercent;
  }

  @override
  Future<Xyz> read() async {
    await Future<void>.delayed(delay);
    final fill = 0.85 + 0.15 * math.min(1, _window / 25);
    final noise = 1 + (_random.nextDouble() - 0.5) * 0.004;
    return screen.predict(_signal).scale(fill * noise);
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
