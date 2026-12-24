/// What a finished calibration leaves behind (PLAN_SHA_95, PLAN_SHA_105): one
/// calibration per projector picture mode, laid over the active preset when a
/// film plays, and a short summary for the set-up screen. Device settings.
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

// ---- One calibration per projector picture mode (PLAN_SHA_105) -------------

/// The properties a calibration sets. [calibrationLutProperty], primaries and
/// gamma always follow the mode; peak and contrast only fill in where the
/// preset leaves them unset or 'auto', so a preset's own number still wins and
/// 'auto' follows the mode's measured screen.
const Set<String> calibrationFollowsModeProperties = {calibrationLutProperty, 'target-prim', 'target-trc'};
const Set<String> calibrationFillsAutoProperties = {'target-peak', 'target-contrast'};
Set<String> get calibrationProperties => {...calibrationFollowsModeProperties, ...calibrationFillsAutoProperties};

/// The key for a calibration made without knowing the projector's picture
/// mode (no Home Assistant): it applies only while no mode is known.
const String unnamedPictureMode = '';

/// The calibration's mpv values for a measured screen: peak and contrast from
/// white and black, the correction LUT, and the target colours and gamma the
/// LUT was made for (the LUT is only right for those, so they travel together).
Map<String, String> calibrationValues({
  required CalibrationTarget target,
  required double white,
  required double black,
  required String lutPath,
}) => {
  'target-peak': white.round().clamp(10, 10000).toString(),
  'target-contrast': contrastValue(white, black),
  'target-prim': target.primaries.mpvName,
  'target-trc': target.gamma.mpvName,
  calibrationLutProperty: lutPath,
};

/// One picture mode's calibration.
class ModeCalibration {
  const ModeCalibration({required this.mode, required this.summary, required this.values, this.reportPath});

  /// The picture mode's name as the projector gives it; [unnamedPictureMode]
  /// for one made without Home Assistant.
  final String mode;
  final CalibrationSummary summary;
  final Map<String, String> values;
  final String? reportPath;

  Map<String, Object?> toJson() => {
    'mode': mode,
    'summary': summary.toJson(),
    'values': values,
    'reportPath': reportPath,
  };

  static ModeCalibration? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final summary = CalibrationSummary.fromJson(raw['summary']);
    final values = raw['values'];
    if (summary == null || values is! Map) return null;
    final clean = <String, String>{
      for (final e in values.entries)
        if (e.key != null && e.value != null && calibrationProperties.contains(e.key.toString()))
          e.key.toString(): e.value.toString(),
    };
    if (!clean.containsKey(calibrationLutProperty)) return null;
    return ModeCalibration(
      mode: raw['mode']?.toString() ?? unnamedPictureMode,
      summary: summary,
      values: Map.unmodifiable(clean),
      reportPath: raw['reportPath']?.toString(),
    );
  }
}

/// Every picture mode's calibration on this device. Device-local.
class ModeCalibrations {
  const ModeCalibrations([this.byMode = const {}]);

  static const empty = ModeCalibrations();

  final Map<String, ModeCalibration> byMode;

  bool get isEmpty => byMode.isEmpty;

  /// The calibration in force for [mode]: that mode's own when the mode is
  /// known (none for a mode never calibrated, never another mode's), the
  /// unnamed one only while no mode is known.
  ModeCalibration? forMode(String? mode) => mode == null || mode.isEmpty ? byMode[unnamedPictureMode] : byMode[mode];

  ModeCalibrations withMode(ModeCalibration calibration) =>
      ModeCalibrations(Map.unmodifiable({...byMode, calibration.mode: calibration}));

  ModeCalibrations without(String mode) => ModeCalibrations(
    Map.unmodifiable({
      for (final e in byMode.entries)
        if (e.key != mode) e.key: e.value,
    }),
  );

  /// Modes with a calibration, the unnamed one last.
  List<ModeCalibration> get ordered => [
    for (final e in byMode.entries)
      if (e.key != unnamedPictureMode) e.value,
    ?byMode[unnamedPictureMode],
  ];

  Map<String, Object?> toJson() => {for (final e in byMode.entries) e.key: e.value.toJson()};

  static ModeCalibrations fromJson(Object? raw) {
    if (raw is! Map) return empty;
    final out = <String, ModeCalibration>{};
    for (final e in raw.entries) {
      final calibration = ModeCalibration.fromJson(e.value);
      if (calibration != null) out[e.key.toString()] = calibration;
    }
    return ModeCalibrations(Map.unmodifiable(out));
  }
}

/// [values] (a preset's, for one content type) with [calibration] laid over:
/// LUT, primaries and gamma always (the LUT is only right for its own); peak
/// and contrast only where the preset leaves them unset or 'auto'. A preset's
/// own LUT (an old one written before PLAN_SHA_105) is always dropped, so no
/// mode gets a correction it wasn't measured for.
Map<String, String> withCalibration(Map<String, String> values, ModeCalibration? calibration) {
  final out = {
    for (final e in values.entries)
      if (e.key != calibrationLutProperty) e.key: e.value,
  };
  if (calibration == null) return out;
  for (final property in calibrationFollowsModeProperties) {
    final value = calibration.values[property];
    if (value != null) out[property] = value;
  }
  for (final property in calibrationFillsAutoProperties) {
    final value = calibration.values[property];
    final own = out[property];
    if (value != null && (own == null || own == 'auto')) out[property] = value;
  }
  return out;
}

/// Moves a calibration written into the presets before PLAN_SHA_105 into the
/// per-mode store as the unnamed mode, and takes its values out of the presets.
/// Returns null when there is nothing to move (already moved, or none).
({PictureTuningPresets presets, ModeCalibrations calibrations})? migrateLegacyCalibration({
  required PictureTuningPresets presets,
  required ModeCalibrations calibrations,
  required CalibrationSummary? last,
}) {
  if (!calibrations.isEmpty) return null;
  final preset = presets.presets[presets.active];
  if (preset == null) return null;
  Map<String, String>? found;
  for (final type in PictureContentType.values) {
    final values = preset.valuesFor(type);
    if (values.containsKey(calibrationLutProperty)) {
      found = values;
      break;
    }
  }
  if (found == null) return null;
  final values = {for (final property in calibrationProperties) property: ?found[property]};
  final lut = values[calibrationLutProperty]!;
  final summary =
      last ??
      CalibrationSummary(
        date: DateTime.fromMillisecondsSinceEpoch(0),
        meter: '',
        target: '',
        white: double.tryParse(values['target-peak'] ?? '') ?? 0,
        black: 0,
        averageError: 0,
        lutPath: lut,
        preset: presets.active,
      );
  var cleaned = preset;
  for (final type in PictureContentType.values) {
    cleaned = cleaned.withValues(type, {
      for (final e in cleaned.valuesFor(type).entries)
        if (!calibrationProperties.contains(e.key) || values[e.key] != e.value) e.key: e.value,
    });
  }
  return (
    presets: presets.withPreset(presets.active, cleaned),
    calibrations: calibrations.withMode(
      ModeCalibration(mode: unnamedPictureMode, summary: summary, values: Map.unmodifiable(values)),
    ),
  );
}
