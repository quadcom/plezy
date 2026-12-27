/// The USB meter, read through ArgyllCMS's `spotread` (PLAN_SHA_95). Argyll is
/// downloaded from argyllcms.com on first use (Adrian OK'd that 2026-12-20),
/// checked against a pinned SHA-256, and only `spotread.exe` is kept. Plezy runs
/// it hidden. The first reading is a one-shot call (`-O`); after it, one
/// spotread stays open for the rest of the pass (Amendment 18 item 3), fed a
/// key per reading over stdin: with ARGYLL_NOT_INTERACTIVE set, spotread reads
/// "a character and a return" from stdin instead of the console (argyllcms.com
/// doc/Environment.html; numsup.c check_if_not_interactive, conv.c con_char).
/// The session must read the same as the one-shot call first, and any failure
/// sends the pass back to one call per reading.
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

/// Starts a long-running spotread for a [SpotreadSession] (tests pass a fake).
typedef MeterProcessStarter =
    Future<SpotreadProcess> Function(String executable, List<String> arguments, Map<String, String> environment);

/// Finds, downloads and runs ArgyllCMS.
class ArgyllTools {
  /// A test that fakes [run] gets no session unless it fakes [start] too.
  ArgyllTools({
    required this.rootDirectory,
    http.Client Function()? clientFactory,
    MeterProcessRunner? run,
    MeterProcessStarter? start,
  }) : _clientFactory = clientFactory ?? http.Client.new,
       _run = run ?? _defaultRun,
       _start = start ?? (run == null ? _defaultStart : null);

  final Future<Directory> Function() rootDirectory;
  final http.Client Function() _clientFactory;
  final MeterProcessRunner _run;
  final MeterProcessStarter? _start;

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

  CalibrationMeter meter(SpotreadPort port, {String? displayType}) => ArgyllMeter(
    name: port.name,
    spotread: spotreadPath,
    port: port.port,
    displayType: displayType,
    run: _run,
    start: _start,
  );

  static Future<ProcessResult> _defaultRun(String executable, List<String> arguments) =>
      Process.run(executable, arguments, stdoutEncoding: latin1, stderrEncoding: latin1);

  static Future<SpotreadProcess> _defaultStart(
    String executable,
    List<String> arguments,
    Map<String, String> environment,
  ) async => _IoSpotreadProcess(await Process.start(executable, arguments, environment: environment));
}

/// The parts of a running spotread a [SpotreadSession] uses.
abstract class SpotreadProcess {
  /// stdout and stderr, as they arrive.
  Stream<String> get output;

  /// Writes [text] to stdin in one write (spotread on Windows wants the key
  /// and its return together).
  void write(String text);

  Future<int> get exitCode;

  void kill();
}

class _IoSpotreadProcess implements SpotreadProcess {
  _IoSpotreadProcess(this._process) {
    var open = 2;
    void done() {
      if (--open == 0) unawaited(_output.close());
    }

    for (final stream in [_process.stdout, _process.stderr]) {
      stream.transform(latin1.decoder).listen(_output.add, onError: (Object _) {}, onDone: done);
    }
  }

  final Process _process;
  final StreamController<String> _output = StreamController<String>();

  @override
  Stream<String> get output => _output.stream;

  @override
  void write(String text) {
    _process.stdin.add(latin1.encode(text));
    unawaited(_process.stdin.flush().catchError((Object _) {}));
  }

  @override
  Future<int> get exitCode => _process.exitCode;

  @override
  void kill() => _process.kill();
}

/// One spotread kept open for a whole pass: each [read] sends a key over stdin
/// and waits for the `Result is XYZ:` line and the next prompt. spotread must
/// run with ARGYLL_NOT_INTERACTIVE=1 so it reads keys from stdin.
class SpotreadSession {
  SpotreadSession(this._process) {
    _subscription = _process.output.listen(_onText, onError: (Object _) {});
    unawaited(
      _process.exitCode.then((code) {
        _exitCode = code;
        _fail(MeterException('spotread stopped (exit $code)'));
      }),
    );
  }

  /// The end of spotread's "any other key to take a reading" prompt.
  static const prompt = 'to take a reading';

  /// The key that takes a reading: not a letter (letters are FWA or commands)
  /// and not q/Esc (quit).
  static const trigger = ' \n';

  static const startTimeout = Duration(seconds: 60);

  /// A dark patch integrates for up to ~5 s on the i1 Display Pro; far more
  /// than that means spotread is waiting for something else.
  static const readTimeout = Duration(seconds: 45);

  final SpotreadProcess _process;
  late final StreamSubscription<String> _subscription;
  final StringBuffer _text = StringBuffer();
  int? _exitCode;
  Completer<String>? _waiter;
  bool Function(String text)? _done;
  Future<void>? _closing;

  bool get isOpen => _exitCode == null && _closing == null;

  /// Waits for spotread's first prompt (instrument open and ready).
  Future<void> ready({Duration timeout = startTimeout}) => _until((text) => text.contains(prompt), timeout, 'start');

  Future<Xyz> read({Duration timeout = readTimeout}) async {
    if (!isOpen) throw const MeterException('spotread session is closed');
    _text.clear();
    _process.write(trigger);
    final text = await _until(_hasResultAndPrompt, timeout, 'reading');
    final xyz = parseSpotreadXyz(text);
    if (xyz == null) throw const MeterException('spotread session gave no reading');
    return xyz;
  }

  static bool _hasResultAndPrompt(String text) {
    final result = text.indexOf('Result is XYZ:');
    if (result < 0) return false;
    final lineEnd = text.indexOf('\n', result);
    return lineEnd > 0 && text.indexOf(prompt, lineEnd) > 0;
  }

  Future<String> _until(bool Function(String text) done, Duration timeout, String what) {
    if (!isOpen) return Future.error(const MeterException('spotread session is closed'));
    final waiter = Completer<String>();
    _waiter = waiter;
    _done = done;
    _check();
    return waiter.future.timeout(
      timeout,
      onTimeout: () {
        _waiter = null;
        throw MeterException('spotread session stalled ($what took over ${timeout.inSeconds} s)');
      },
    );
  }

  void _onText(String chunk) {
    _text.write(chunk);
    _check();
  }

  void _check() {
    final waiter = _waiter;
    if (waiter == null) return;
    final text = _text.toString();
    // spotread's error paths: no instrument, a failed reading asking to
    // retry, or a fatal error. A session never answers those; one-shot does.
    for (final marker in const ['Diagnostic:', 'to give up', 'fatal error']) {
      final at = text.indexOf(marker);
      if (at >= 0) {
        final end = text.indexOf('\n', at);
        _fail(MeterException('spotread: ${text.substring(at, end < 0 ? text.length : end).trim()}'));
        return;
      }
    }
    if (_done!(text)) {
      _waiter = null;
      waiter.complete(text);
    }
  }

  void _fail(Object error) {
    final waiter = _waiter;
    _waiter = null;
    if (waiter != null && !waiter.isCompleted) waiter.completeError(error);
  }

  /// Asks spotread to quit ('q'), then kills it if it hasn't gone, so the next
  /// pass (or a one-shot reading) can open the meter.
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _fail(const MeterException('spotread session closed'));
    if (_exitCode == null) {
      try {
        _process.write('q\n');
      } on Object catch (_) {}
      var gone = await _waitExit(const Duration(seconds: 3));
      if (!gone) {
        _process.kill();
        gone = await _waitExit(const Duration(seconds: 3));
        if (!gone) appLogger.w('Calibration: spotread session did not stop after kill');
      }
    }
    await _subscription.cancel();
  }

  Future<bool> _waitExit(Duration timeout) =>
      _process.exitCode.then((_) => true).timeout(timeout, onTimeout: () => false);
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

/// Count and total time of one kind of reading, for the end-of-pass log line.
class _ReadTimes {
  int count = 0;
  Duration total = Duration.zero;

  void add(Duration took) {
    count++;
    total += took;
  }

  String get average => count == 0 ? '-' : (total.inMilliseconds / count / 1000).toStringAsFixed(2);
}

class ArgyllMeter extends CalibrationMeter {
  ArgyllMeter({
    required this.name,
    required this.spotread,
    this.port = 1,
    this.displayType,
    required this.run,
    this.start,
    this.log,
    this.sessionStartTimeout = SpotreadSession.startTimeout,
    this.sessionReadTimeout = SpotreadSession.readTimeout,
  });

  @override
  final String name;
  final int port;

  /// spotread's `-y` letter; null keeps the meter's own default.
  final String? displayType;

  /// Where spotread.exe is (it may still be downloading when the meter is made).
  final Future<String> Function() spotread;
  final MeterProcessRunner run;

  /// Starts the long-running session; null reads one call at a time only.
  final MeterProcessStarter? start;

  /// Where the session's start, fallback and end-of-pass lines go.
  final void Function(String message)? log;

  final Duration sessionStartTimeout;
  final Duration sessionReadTimeout;

  /// The session's first reading must match a one-shot reading of the same
  /// patch this closely, or the pass stays on one call per reading.
  static const selfCheckLuminance = 0.01;
  static const selfCheckChromaticity = 0.002;

  /// The self-check waits for a patch at least this bright (cd/m²): near
  /// black, meter noise alone passes 1%.
  static const selfCheckMinimumY = 1.0;

  static bool sessionAgrees(Xyz oneShot, Xyz session) =>
      (oneShot.y - session.y).abs() <= selfCheckLuminance * math.max(oneShot.y, session.y) &&
      (oneShot.cx - session.cx).abs() <= selfCheckChromaticity &&
      (oneShot.cy - session.cy).abs() <= selfCheckChromaticity;

  SpotreadSession? _session;

  /// True once the session passed its self-check.
  bool _trusted = false;
  bool _sessionTried = false;
  bool _closed = false;
  String? _fallback;
  final _ReadTimes _sessionTimes = _ReadTimes();
  final _ReadTimes _oneShotTimes = _ReadTimes();

  /// Which path the next reading takes ('session' or 'one-shot'); for tests and the log.
  String get path => _trusted ? 'session' : 'one-shot';

  /// Why the session isn't used, when it was tried and dropped.
  String? get fallbackReason => _fallback;

  List<String> get _sessionArgs => [
    '-e',
    '-x',
    '-c',
    '$port',
    if (displayType case final type?) ...['-y', type],
  ];

  void _log(String message) {
    final sink = log;
    if (sink != null) {
      sink(message);
    } else {
      appLogger.i(message);
    }
  }

  @override
  Future<Xyz> read() async {
    final session = _session;
    if (session != null && _trusted) {
      final watch = Stopwatch()..start();
      try {
        final xyz = await session.read(timeout: sessionReadTimeout);
        _sessionTimes.add(watch.elapsed);
        return xyz;
      } on Object catch (e) {
        if (_closed) rethrow;
        await _drop('a session reading failed: $e');
      }
    }
    final watch = Stopwatch()..start();
    final xyz = await _readOnce();
    _oneShotTimes.add(watch.elapsed);
    if (start != null && !_sessionTried && !_closed && xyz.y >= selfCheckMinimumY) {
      await _startSession(xyz);
    }
    return xyz;
  }

  /// Opens the session on the patch [reference] was just read from, and keeps
  /// it only if its first reading matches.
  Future<void> _startSession(Xyz reference) async {
    _sessionTried = true;
    final watch = Stopwatch()..start();
    try {
      final session = SpotreadSession(
        await start!(await spotread(), _sessionArgs, const {'ARGYLL_NOT_INTERACTIVE': '1'}),
      );
      _session = session;
      if (_closed) throw const MeterException('closed while starting');
      await session.ready(timeout: sessionStartTimeout);
      final opened = watch.elapsed;
      final check = await session.read(timeout: sessionReadTimeout);
      if (!sessionAgrees(reference, check)) {
        await _drop(
          'self-check mismatch (one-shot Y ${reference.y.toStringAsFixed(3)} x ${reference.cx.toStringAsFixed(4)} '
          'y ${reference.cy.toStringAsFixed(4)}, session Y ${check.y.toStringAsFixed(3)} '
          'x ${check.cx.toStringAsFixed(4)} y ${check.cy.toStringAsFixed(4)})',
        );
        return;
      }
      _trusted = true;
      _log(
        'Calibration meter: spotread session open in ${(opened.inMilliseconds / 1000).toStringAsFixed(1)} s; '
        'self-check matched (Y ${reference.y.toStringAsFixed(3)} vs ${check.y.toStringAsFixed(3)})',
      );
    } on Object catch (e) {
      await _drop('the session did not start: $e');
    }
  }

  Future<void> _drop(String reason) async {
    _fallback ??= reason;
    _trusted = false;
    final session = _session;
    _session = null;
    if (!_closed) _log('Calibration meter: back to one spotread per reading: $reason');
    if (session != null) await session.close();
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    final session = _session;
    _session = null;
    _trusted = false;
    if (session != null) await session.close();
    final total = _sessionTimes.count + _oneShotTimes.count;
    if (total == 0) return;
    final used = _sessionTimes.count > 0 ? 'spotread session' : 'one spotread per reading';
    _log(
      'Calibration meter: $total readings, $used; session ${_sessionTimes.count} '
      '(avg ${_sessionTimes.average} s), one-shot ${_oneShotTimes.count} (avg ${_oneShotTimes.average} s)'
      '${_fallback == null ? '' : '; fell back: $_fallback'}',
    );
  }

  Future<Xyz> _readOnce() async {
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
