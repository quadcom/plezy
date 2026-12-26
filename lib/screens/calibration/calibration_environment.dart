import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../mpv/mpv.dart';
import '../../services/calibration/calibration_math.dart';
import '../../services/calibration/calibration_meter.dart';
import '../../services/calibration/calibration_patches.dart';
import '../../services/calibration/calibration_run.dart';
import '../../services/playback_coordinator.dart';
import '../../services/settings_service.dart';
import '../../utils/app_logger.dart';

/// Where the patches are shown while measuring.
abstract class PatchStage implements PatchDisplay {
  /// The picture (mpv's video) to put full screen.
  Widget buildView(BuildContext context);

  Future<void> close();
}

/// Everything the calibration screen needs from outside, so tests can swap
/// in fakes (no ArgyllCMS, no meter, no mpv).
abstract class CalibrationEnvironment {
  Future<bool> toolInstalled();

  Future<void> installTool(void Function(double progress) progress);

  Future<List<SpotreadPort>> findMeters();

  CalibrationMeter meter(SpotreadPort port);

  /// Opens the picture for [target], with [lutPath] applied (verify) or none.
  /// [blackSurround]: black around the patch window instead of the
  /// constant-light grey (projectors, auto-calibration.md Amendment 10).
  Future<PatchStage> openStage(CalibrationTarget target, {String? lutPath, bool blackSurround = false});

  /// Saves a correction LUT and returns its path.
  Future<String> saveLut(String fileName, String contents);

  Future<void> deleteLut(String path);

  /// Saves a report (HTML) and returns its path.
  Future<String> saveReport(String fileName, String contents);
}

/// The real one: ArgyllCMS for the meter, mpv for the patches.
class AppCalibrationEnvironment implements CalibrationEnvironment {
  AppCalibrationEnvironment() : tools = ArgyllTools(rootDirectory: getApplicationSupportDirectory);

  final ArgyllTools tools;

  @override
  Future<bool> toolInstalled() => tools.isInstalled();

  @override
  Future<void> installTool(void Function(double progress) progress) => tools.install(progress: progress);

  @override
  Future<List<SpotreadPort>> findMeters() async {
    if (!await tools.isInstalled()) return const [];
    return tools.findMeters();
  }

  @override
  CalibrationMeter meter(SpotreadPort port) => tools.meter(port);

  @override
  Future<PatchStage> openStage(CalibrationTarget target, {String? lutPath, bool blackSurround = false}) async =>
      (await MpvPatchStage.open(target, lutPath: lutPath))..blackSurround = blackSurround;

  @override
  Future<String> saveLut(String fileName, String contents) async {
    final dir = Directory(p.join((await getApplicationSupportDirectory()).path, 'calibration', 'luts'));
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(contents, flush: true);
    return file.path;
  }

  @override
  Future<String> saveReport(String fileName, String contents) async {
    final dir = Directory(p.join((await getApplicationSupportDirectory()).path, 'calibration', 'reports'));
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(contents, flush: true);
    return file.path;
  }

  @override
  Future<void> deleteLut(String path) async {
    try {
      await File(path).delete();
    } catch (_) {}
  }
}

/// Shows patches through mpv with the film's own output settings (the custom
/// mpv config: vo=gpu-next on the theater PC), with everything that would
/// change a colour switched off: the patch is tagged in the target colour space
/// so mpv passes its values straight through.
class MpvPatchStage implements PatchStage {
  MpvPatchStage._(this.player, this._dir, this._target);

  final Player player;
  final Directory _dir;
  final CalibrationTarget _target;

  /// The surround around the patch window: the constant-light grey for
  /// monitors, black for projectors (Amendment 10: on a projector the meter
  /// reads the grey beside a dark window; contrast came out 49:1).
  bool blackSurround = false;
  File? _current;
  var _counter = 0;

  static Future<MpvPatchStage> open(CalibrationTarget target, {String? lutPath}) async {
    await PlaybackCoordinator.instance.shutdownVideo();
    await PlaybackCoordinator.instance.claimVideo();
    final player = Player(hardwareDecoding: false);
    final settings = await SettingsService.getInstance();
    final custom = SettingsService.parseMpvConfigText(settings.read(SettingsService.mpvConfigText));
    for (final entry in custom.entries) {
      await _set(player, entry.key, entry.value);
    }
    final overrides = <String, String>{
      'hwdec': 'no',
      'image-display-duration': 'inf',
      'keep-open': 'always',
      'vf': 'format=primaries=${target.primaries.mpvName}:gamma=${target.gamma.mpvName}',
      'target-prim': target.primaries.mpvName,
      'target-trc': target.gamma.mpvName,
      'target-lut': lutPath ?? '',
      'target-colorspace-hint': 'no',
      'icc-profile-auto': 'no',
      'tone-mapping': 'clip',
      'gamut-mapping-mode': 'clip',
      'hdr-compute-peak': 'no',
      'glsl-shaders': '',
      'deband': 'no',
      'brightness': '0',
      'contrast': '0',
      'saturation': '0',
      'gamma': '0',
      'sub-visibility': 'no',
      'osd-level': '0',
    };
    for (final entry in overrides.entries) {
      await _set(player, entry.key, entry.value);
    }
    final dir = await Directory.systemTemp.createTemp('plezy-calibration-');
    return MpvPatchStage._(player, dir, target);
  }

  static Future<void> _set(Player player, String name, String value) async {
    try {
      await player.setProperty(name, value);
    } catch (e) {
      appLogger.w('Calibration: mpv refused $name=$value', error: e);
    }
  }

  @override
  Future<void> show(CalibrationPatch patch, double windowPercent) async {
    final file = File(p.join(_dir.path, 'patch-${_counter++}.png'));
    // Black is read on an all-black frame, so nothing bright sits beside it
    // (Amendment 10).
    final window = patch.codes.every((c) => c == 0) ? 100.0 : windowPercent;
    final surround = blackSurround
        ? 0
        : constantLightSurround(
            codes: patch.codes,
            windowPercent: window,
            gamma: _target.gamma.nominal,
            lumaWeights: _target.primaries == CalibrationPrimaries.bt2020 ? rec2020Luma : rec709Luma,
          );
    lastSurround = surround;
    await file.writeAsBytes(encodePatchPng(codes: patch.codes, windowPercent: window, surround: surround), flush: true);
    final shown = player.streams.playbackRestart.first.timeout(const Duration(seconds: 10));
    await player.open(Media(file.path, title: 'Plezy calibration'));
    await shown;
    final previous = _current;
    _current = file;
    if (previous != null) unawaited(previous.delete().catchError((_) => previous));
  }

  /// The surround code of the patch on screen now (for raw-reading logs).
  int lastSurround = 0;

  @override
  Widget buildView(BuildContext context) => Video(player: player);

  @override
  Future<void> close() async {
    try {
      await player.dispose();
    } catch (e) {
      appLogger.w('Calibration: player dispose failed', error: e);
    }
    try {
      await _dir.delete(recursive: true);
    } catch (_) {}
  }
}

/// A stage drawn by Flutter instead of mpv, for the simulated meter (developer
/// use): the flow runs without touching the player.
class FlutterPatchStage implements PatchStage {
  final ValueNotifier<(CalibrationPatch, double)?> _patch = ValueNotifier(null);

  @override
  Future<void> show(CalibrationPatch patch, double windowPercent) async => _patch.value = (patch, windowPercent);

  @override
  Widget buildView(BuildContext context) => ValueListenableBuilder<(CalibrationPatch, double)?>(
    valueListenable: _patch,
    builder: (context, value, _) {
      if (value == null) return const ColoredBox(color: Color(0xFF000000));
      final (patch, window) = value;
      final side = math.sqrt(window / 100);
      final grey = constantLightSurround(codes: patch.codes, windowPercent: window, gamma: 2.4);
      return ColoredBox(
        color: Color.fromARGB(255, grey, grey, grey),
        child: Center(
          child: FractionallySizedBox(
            widthFactor: side,
            heightFactor: side,
            child: ColoredBox(color: Color.fromARGB(255, patch.codes[0], patch.codes[1], patch.codes[2])),
          ),
        ),
      );
    },
  );

  @override
  Future<void> close() async => _patch.dispose();
}
