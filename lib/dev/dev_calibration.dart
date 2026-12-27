import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../screens/calibration/calibration_environment.dart';
import '../services/calibration/calibration_math.dart';
import '../services/calibration/calibration_meter.dart';
import '../services/calibration/calibration_patches.dart';
import '../services/calibration/calibration_run.dart';

/// A developer-only measuring run for chasing calibration faults (plan 95,
/// 2026-12-23): shows patches through the same mpv patch stage the wizard uses,
/// reads the real meter, and writes every single reading to a CSV. It never
/// builds or applies a correction, and never touches presets or settings.
class DevCalibration {
  DevCalibration._();

  static bool _running = false;

  /// Patch ids from the full set (e.g. `grey50,redRamp30`), a set name
  /// (`quick`, `full`, `verify`), or custom codes `c:R/G/B` (0..255).
  static List<CalibrationPatch> parsePatches(String spec) {
    final byId = {for (final patch in PatchSet.full.patches) patch.id: patch};
    final out = <CalibrationPatch>[];
    for (final raw in spec.split(',')) {
      final item = raw.trim();
      if (item.isEmpty) continue;
      final set = PatchSet.values.where((s) => s.name == item).firstOrNull;
      if (set != null) {
        out.addAll(set.patches);
      } else if (item.startsWith('c:')) {
        final codes = [for (final c in item.substring(2).split('/')) int.parse(c.trim()).clamp(0, 255)];
        if (codes.length != 3) throw ArgumentError('Custom patch "$item" needs three codes, like c:76/0/0.');
        out.add(CalibrationPatch('custom${codes.join('-')}', PatchKind.colour, 0, codes));
      } else {
        final patch = byId[item];
        if (patch == null) throw ArgumentError('Unknown patch "$item".');
        out.add(patch);
      }
    }
    if (out.isEmpty) throw ArgumentError('No patches given.');
    return out;
  }

  static Future<Map<String, dynamic>> run({
    required NavigatorState navigator,
    required String patches,
    required double window,
    required bool blackSurround,
    String? lutPath,
    String label = 'run',
    CalibrationTarget target = const CalibrationTarget(),
  }) async {
    if (_running) throw StateError('A developer calibration run is already going.');
    _running = true;
    final list = parsePatches(patches);
    final tools = ArgyllTools(rootDirectory: getApplicationSupportDirectory);
    MpvPatchStage? stage;
    CalibrationMeter? opened;
    var routePushed = false;
    final rows = <List<Object>>[];
    final kept = <String, List<double>>{};
    try {
      if (!await tools.isInstalled()) await tools.install();
      final ports = await tools.findMeters();
      if (ports.isEmpty) throw StateError('No meter found.');
      final meter = _RecordingMeter(tools.meter(ports.first));
      opened = meter;
      stage = await MpvPatchStage.open(target, lutPath: lutPath);
      stage.blackSurround = blackSurround;
      final display = _RecordingDisplay(stage, meter);
      final view = stage;
      unawaited(
        navigator.push(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => Scaffold(
              backgroundColor: Colors.transparent,
              body: SizedBox.expand(child: view.buildView(context)),
            ),
          ),
        ),
      );
      routePushed = true;
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 500));

      final started = DateTime.now();
      final whiteBefore = await meter.inner.read();
      meter.onRead = (reading) => rows.add([
        display.current?.id ?? '',
        display.current?.codes.join('/') ?? '',
        window,
        display.surround,
        reading.repeat,
        reading.xyz.x,
        reading.xyz.y,
        reading.xyz.z,
        reading.xyz.cx,
        reading.xyz.cy,
      ]);
      final runner = CalibrationRunner(meter: meter, display: display);
      final readings = await runner.measure(list, window);
      for (final entry in readings.entries) {
        kept[entry.key] = entry.value.toList();
      }
      meter.onRead = null;
      final whiteAfter = await meter.inner.read();

      final dir = Directory(p.join((await getApplicationSupportDirectory()).path, 'calibration', 'raw'));
      await dir.create(recursive: true);
      final stamp = started.toIso8601String().replaceAll(RegExp(r'[^0-9]'), '').substring(0, 14);
      final base = p.join(dir.path, 'raw-$label-$stamp');
      final csv = StringBuffer('patch,codes,window,surround,repeat,X,Y,Z,x,y\n');
      for (final row in rows) {
        csv.writeln(row.map((v) => v is double ? v.toStringAsFixed(6) : '$v').join(','));
      }
      await File('$base.csv').writeAsString(csv.toString(), flush: true);
      final summary = {
        'label': label,
        'window': window,
        'blackSurround': blackSurround,
        'lut': lutPath ?? '',
        'target': target.label,
        'started': started.toIso8601String(),
        'seconds': DateTime.now().difference(started).inSeconds,
        // A screen-only reading of whatever was showing before / after the run:
        // the stage's last patch, so a drifting or slipped meter shows up.
        'stageBefore': whiteBefore.toList(),
        'stageAfter': whiteAfter.toList(),
        'kept': kept,
      };
      await File('$base.json').writeAsString(const JsonEncoder.withIndent(' ').convert(summary), flush: true);
      return {'csv': '$base.csv', 'json': '$base.json', 'patches': list.length, 'reads': rows.length};
    } finally {
      if (routePushed && navigator.mounted && navigator.canPop()) navigator.pop();
      await opened?.close();
      await stage?.close();
      _running = false;
    }
  }
}

class _Read {
  final int repeat;
  final Xyz xyz;
  const _Read(this.repeat, this.xyz);
}

class _RecordingMeter extends CalibrationMeter {
  _RecordingMeter(this.inner);

  final CalibrationMeter inner;
  void Function(_Read reading)? onRead;
  int _repeat = 0;

  @override
  String get name => inner.name;

  @override
  void onPatch(List<double> signal, double windowPercent) {
    _repeat = 0;
    inner.onPatch(signal, windowPercent);
  }

  @override
  Future<Xyz> read() async {
    final xyz = await inner.read();
    _repeat++;
    onRead?.call(_Read(_repeat, xyz));
    return xyz;
  }

  @override
  Future<void> close() => inner.close();
}

class _RecordingDisplay implements PatchDisplay {
  _RecordingDisplay(this.stage, this.meter);

  final MpvPatchStage stage;
  final _RecordingMeter meter;
  CalibrationPatch? current;
  int surround = 0;

  @override
  Future<void> show(CalibrationPatch patch, double windowPercent) async {
    await stage.show(patch, windowPercent);
    current = patch;
    surround = stage.lastSurround;
  }
}
