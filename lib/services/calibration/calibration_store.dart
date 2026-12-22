/// What a finished calibration leaves behind (PLAN_SHA_95): the values written
/// into the active picture preset, and a short summary for the set-up screen's
/// "Last calibration" line. Both are device settings.
library;

import '../picture_tuning/picture_tuning_catalog.dart';
import '../picture_tuning/picture_tuning_presets.dart';
import 'calibration_math.dart';

class CalibrationSummary {
  final DateTime date;
  final String meter;
  final String target;
  final double white;
  final double black;
  final double averageError;
  final String lutPath;
  final String preset;

  const CalibrationSummary({
    required this.date,
    required this.meter,
    required this.target,
    required this.white,
    required this.black,
    required this.averageError,
    required this.lutPath,
    required this.preset,
  });

  Map<String, Object?> toJson() => {
    'date': date.toIso8601String(),
    'meter': meter,
    'target': target,
    'white': white,
    'black': black,
    'averageError': averageError,
    'lutPath': lutPath,
    'preset': preset,
  };

  static CalibrationSummary? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final date = DateTime.tryParse(raw['date']?.toString() ?? '');
    final lutPath = raw['lutPath'];
    if (date == null || lutPath is! String) return null;
    double number(Object? v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0;
    return CalibrationSummary(
      date: date,
      meter: raw['meter']?.toString() ?? '',
      target: raw['target']?.toString() ?? '',
      white: number(raw['white']),
      black: number(raw['black']),
      averageError: number(raw['averageError']),
      lutPath: lutPath,
      preset: raw['preset']?.toString() ?? '',
    );
  }
}

/// mpv's `target-contrast` for a measured white and black: a whole number, or
/// "inf" when black reads as nothing.
String contrastValue(double white, double black) {
  if (black <= 0 || !(white / black).isFinite) return 'inf';
  return (white / black).round().clamp(10, 1000000).toString();
}

/// The active preset with the calibration's values for every content type:
/// peak and contrast from the measured screen, the correction LUT, and the
/// target colours and gamma the LUT was made for (the LUT is only right for
/// those, so they travel together).
PictureTuningPresets applyCalibration(
  PictureTuningPresets presets, {
  required CalibrationTarget target,
  required double white,
  required double black,
  required String lutPath,
}) {
  final calibrated = {
    'target-peak': white.round().clamp(10, 10000).toString(),
    'target-contrast': contrastValue(white, black),
    'target-prim': target.primaries.mpvName,
    'target-trc': target.gamma.mpvName,
    calibrationLutProperty: lutPath,
  };
  var preset = presets.activePreset;
  for (final type in PictureContentType.values) {
    preset = preset.withValues(type, {...preset.valuesFor(type), ...calibrated});
  }
  return presets.withPreset(presets.active, preset);
}
