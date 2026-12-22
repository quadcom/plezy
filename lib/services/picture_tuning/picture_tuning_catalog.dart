/// The rows of the picture tuner (local/plans/tone-map-tuner.md, PLAN_SHA_93):
/// every mpv property the tuner can change, the values a remote steps through,
/// and how each value reads on screen.
///
/// Each row's [PictureTuningRow.values] starts with `null`, meaning "not set by
/// the tuner": the property keeps whatever Plezy and the custom mpv config gave
/// it. Only properties the user moved off `null` are ever written to mpv.
library;

enum PictureTuningGroup { output, toneCurve, sceneMeasuring, contrast, colour, cleanUp, basic }

enum PictureTuningRowKind { choice, number }

class PictureTuningRow {
  /// The mpv property this row writes.
  final String property;
  final PictureTuningGroup group;
  final PictureTuningRowKind kind;

  /// The values left/right step through, as mpv strings. Index 0 is `null`.
  final List<String?> values;

  /// Unit shown after a number ("nits", ":1"); empty for none.
  final String unit;

  const PictureTuningRow({
    required this.property,
    required this.group,
    required this.kind,
    required this.values,
    this.unit = '',
  });

  bool get isNumber => kind == PictureTuningRowKind.number;

  /// The index of [value] in [values], or the nearest number to it, so a value
  /// the user typed in the custom config (or that a preset saved before the
  /// list changed) still lands somewhere sensible.
  int indexOf(String? value) {
    if (value == null) return 0;
    final exact = values.indexOf(value);
    if (exact >= 0) return exact;
    final parsed = double.tryParse(value);
    if (parsed == null) return 0;
    var best = 0;
    var bestDistance = double.infinity;
    for (var i = 1; i < values.length; i++) {
      final candidate = double.tryParse(values[i] ?? '');
      if (candidate == null) continue;
      final distance = (candidate - parsed).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        best = i;
      }
    }
    return best;
  }

  /// The value one step left (`delta` -1) or right (+1) of [current].
  ///
  /// From "not set", the first step on a number row starts next to [baseline]
  /// (the value mpv holds now) rather than at the end of the list, so a nudge
  /// stays a nudge.
  String? step(String? current, int delta, {String? baseline}) {
    var index = indexOf(current);
    if (current == null && isNumber && delta != 0) {
      final fromBaseline = baseline == null ? 0 : indexOf(baseline);
      if (fromBaseline > 0) {
        final baselineValue = double.tryParse(baseline ?? '');
        final nearest = double.tryParse(values[fromBaseline] ?? '');
        // The nearest listed value already counts as one step when it lies in
        // the direction pressed; otherwise step on from it.
        if (baselineValue != null && nearest != null) {
          final ahead = delta > 0 ? nearest > baselineValue : nearest < baselineValue;
          if (ahead) return values[fromBaseline];
        }
        index = fromBaseline;
      }
    }
    final next = (index + delta).clamp(0, values.length - 1);
    return values[next];
  }

  /// OK on a choice row moves to the next choice, wrapping round to "not set".
  String? cycle(String? current) {
    final index = indexOf(current);
    return values[(index + 1) % values.length];
  }
}

List<String?> _numbers(double from, double to, double step, {int decimals = 0, List<String> extra = const []}) {
  final out = <String?>[null, ...extra];
  final count = ((to - from) / step).round();
  for (var i = 0; i <= count; i++) {
    out.add((from + step * i).toStringAsFixed(decimals));
  }
  return out;
}

/// Every row, in the order the panel shows them.
final List<PictureTuningRow> pictureTuningRows = List.unmodifiable([
  PictureTuningRow(
    property: 'target-peak',
    group: PictureTuningGroup.output,
    kind: PictureTuningRowKind.number,
    values: _numbers(50, 400, 5, extra: const ['auto']),
    unit: 'nits',
  ),
  const PictureTuningRow(
    property: 'target-contrast',
    group: PictureTuningGroup.output,
    kind: PictureTuningRowKind.number,
    values: [
      null,
      'auto',
      '500',
      '750',
      '1000',
      '1500',
      '2000',
      '2500',
      '3000',
      '3500',
      '4000',
      '4500',
      '5000',
      '6000',
      '7500',
      '10000',
      '15000',
      '20000',
      '30000',
      '50000',
      '100000',
      'inf',
    ],
    unit: ':1',
  ),
  const PictureTuningRow(
    property: 'target-prim',
    group: PictureTuningGroup.output,
    kind: PictureTuningRowKind.choice,
    values: [null, 'auto', 'bt.709', 'bt.2020', 'dci-p3'],
  ),
  const PictureTuningRow(
    property: 'target-trc',
    group: PictureTuningGroup.output,
    kind: PictureTuningRowKind.choice,
    values: [null, 'auto', 'gamma2.2', 'gamma2.4', 'bt.1886'],
  ),
  const PictureTuningRow(
    property: 'tone-mapping',
    group: PictureTuningGroup.toneCurve,
    kind: PictureTuningRowKind.choice,
    values: [
      null,
      'auto',
      'spline',
      'bt.2446a',
      'st2094-40',
      'st2094-10',
      'bt.2390',
      'mobius',
      'hable',
      'reinhard',
      'gamma',
      'linear',
      'clip',
    ],
  ),
  PictureTuningRow(
    property: 'tone-mapping-param',
    group: PictureTuningGroup.toneCurve,
    kind: PictureTuningRowKind.number,
    values: _numbers(0.05, 2.0, 0.05, decimals: 2, extra: const ['default']),
  ),
  const PictureTuningRow(
    property: 'hdr-compute-peak',
    group: PictureTuningGroup.sceneMeasuring,
    kind: PictureTuningRowKind.choice,
    values: [null, 'auto', 'yes', 'no'],
  ),
  const PictureTuningRow(
    property: 'hdr-peak-percentile',
    group: PictureTuningGroup.sceneMeasuring,
    kind: PictureTuningRowKind.number,
    values: [null, '99.000', '99.500', '99.900', '99.950', '99.990', '99.995', '99.999', '100.000'],
  ),
  PictureTuningRow(
    property: 'hdr-peak-decay-rate',
    group: PictureTuningGroup.sceneMeasuring,
    kind: PictureTuningRowKind.number,
    values: _numbers(0, 100, 5),
  ),
  PictureTuningRow(
    property: 'hdr-scene-threshold-low',
    group: PictureTuningGroup.sceneMeasuring,
    kind: PictureTuningRowKind.number,
    values: _numbers(0, 20, 0.5, decimals: 1),
    unit: 'dB',
  ),
  PictureTuningRow(
    property: 'hdr-scene-threshold-high',
    group: PictureTuningGroup.sceneMeasuring,
    kind: PictureTuningRowKind.number,
    values: _numbers(0, 20, 0.5, decimals: 1),
    unit: 'dB',
  ),
  PictureTuningRow(
    property: 'hdr-contrast-recovery',
    group: PictureTuningGroup.contrast,
    kind: PictureTuningRowKind.number,
    values: _numbers(0, 2, 0.05, decimals: 2),
  ),
  PictureTuningRow(
    property: 'hdr-contrast-smoothness',
    group: PictureTuningGroup.contrast,
    kind: PictureTuningRowKind.number,
    values: _numbers(1, 10, 0.5, decimals: 1),
  ),
  const PictureTuningRow(
    property: 'gamut-mapping-mode',
    group: PictureTuningGroup.colour,
    kind: PictureTuningRowKind.choice,
    values: [
      null,
      'auto',
      'clip',
      'perceptual',
      'relative',
      'saturation',
      'absolute',
      'desaturate',
      'darken',
      'linear',
      'warn',
    ],
  ),
  const PictureTuningRow(
    property: 'deband',
    group: PictureTuningGroup.cleanUp,
    kind: PictureTuningRowKind.choice,
    values: [null, 'no', 'yes'],
  ),
  PictureTuningRow(
    property: 'deband-iterations',
    group: PictureTuningGroup.cleanUp,
    kind: PictureTuningRowKind.number,
    values: _numbers(1, 16, 1),
  ),
  PictureTuningRow(
    property: 'deband-threshold',
    group: PictureTuningGroup.cleanUp,
    kind: PictureTuningRowKind.number,
    values: _numbers(0, 200, 4),
  ),
  for (final property in const ['brightness', 'contrast', 'saturation', 'gamma'])
    PictureTuningRow(
      property: property,
      group: PictureTuningGroup.basic,
      kind: PictureTuningRowKind.number,
      values: _numbers(-20, 20, 1),
    ),
]);

/// The rows most people need (tone-map-tuner.md Amendment 1), shown first under
/// "Most useful"; the rest sit under "Advanced" in their groups.
const Set<String> pictureTuningMostUseful = {
  'target-peak',
  'target-contrast',
  'tone-mapping',
  'hdr-compute-peak',
  'deband',
  'brightness',
  'contrast',
  'saturation',
  'gamma',
};

/// The rows in the order the panel shows them: "Most useful" first, then the
/// rest, each part keeping the catalogue's order.
List<PictureTuningRow> get pictureTuningRowsInPanelOrder => [
  for (final row in pictureTuningRows)
    if (pictureTuningMostUseful.contains(row.property)) row,
  for (final row in pictureTuningRows)
    if (!pictureTuningMostUseful.contains(row.property)) row,
];

/// Every property the tuner may write, plus the curve view it toggles.
/// mpv's `target-lut`: the calibration's correction LUT (PLAN_SHA_95). Not a
/// row (there is nothing to step through); calibration writes it into a preset.
const String calibrationLutProperty = 'target-lut';

/// Every property a preset may hold and the tuner writes to mpv: the rows plus
/// the calibration LUT.
final List<String> pictureTuningAppliedProperties = List.unmodifiable([
  for (final row in pictureTuningRows) row.property,
  calibrationLutProperty,
]);

final Set<String> pictureTuningProperties = {...pictureTuningAppliedProperties};

/// Draws the live tone curve over the picture (the panel's "Show curve").
const String toneMappingVisualizeProperty = 'tone-mapping-visualize';

/// A value as the panel shows it: trims mpv's trailing zeros ("100.000000" ->
/// "100") and adds the row's unit.
String formatPictureTuningValue(PictureTuningRow row, String value) {
  if (!row.isNumber) return value;
  final parsed = double.tryParse(value);
  if (parsed == null) return value;
  var text = parsed.toStringAsFixed(3);
  text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  if (text == '-0') text = '0';
  return switch (row.unit) {
    '' => text,
    ':1' => '$text : 1',
    final unit => '$text $unit',
  };
}
