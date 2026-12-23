import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_patches.dart';
import 'package:plezy/services/calibration/calibration_run.dart';

/// Plan 95, 2026-12-23: a Full run on Adrian's desk LCD made the greys worse
/// (4.5 -> 13.5) because the correction's curves came from the single-channel
/// ramps, which on that panel are far brighter than their share of a grey. The
/// fixture is that night's real readings.
void main() {
  final fixture =
      jsonDecode(File('test/services/calibration/fixtures/desk_lcd_full_2026_12_23.json').readAsStringSync())
          as Map<String, dynamic>;
  final readings = (fixture['readings'] as Map<String, dynamic>).map(
    (id, v) => MapEntry(id, Xyz((v as List)[0] as double, v[1] as double, v[2] as double)),
  );
  final black = readings['grey0']!;
  final white = readings['grey100']!;
  final ref = Xyz.fromxyY(d65x, d65y, white.y);

  double greyError(DisplayModel model, int percent) {
    final v = percent / 100;
    return deltaE2000(Lab.fromXyz(model.predict([v, v, v]), ref), Lab.fromXyz(readings['grey$percent']!, ref));
  }

  test('the panel is not additive: ramps add up to far more than the grey', () {
    Xyz above(String id) => readings[id]! - black;
    final sum = above('redRamp20') + above('greenRamp20') + above('blueRamp20');
    expect(sum.y / above('grey20').y, greaterThan(1.5));
  });

  test('the fitted model reproduces the measured greys', () {
    final model = fitDisplay(PatchSet.full.patches, readings)!;
    for (var p = 10; p <= 90; p += 5) {
      expect(greyError(model, p), lessThan(1.5), reason: 'grey $p%');
    }
  });

  test('the matrix is scaled so the three channels at full make the measured white', () {
    final model = fitDisplay(PatchSet.full.patches, readings)!;
    final full = model.predict([1, 1, 1]);
    expect(full.y, closeTo(white.y, white.y * 0.005));
    expect(full.cx, closeTo(white.cx, 0.002));
    expect(full.cy, closeTo(white.cy, 0.002));
  });

  test('a ramp-only model misses the greys badly, which is why the curves come from the greys', () {
    Map<double, Xyz> ramp(String prefix) => {for (var l = 10; l <= 90; l += 10) l / 100: readings['$prefix$l']!};
    final rampModel = DisplayModel.fit(
      black: black,
      red: readings['red']!,
      green: readings['green']!,
      blue: readings['blue']!,
      redRamp: ramp('redRamp'),
      greenRamp: ramp('greenRamp'),
      blueRamp: ramp('blueRamp'),
    )!;
    expect(greyError(rampModel, 50), greaterThan(5));
  });

  test('the correction asks for greys close to neutral signals', () {
    final model = fitDisplay(PatchSet.full.patches, readings)!;
    const target = CalibrationTarget();
    final white = model.maxD65White;
    for (final v in [0.2, 0.5, 0.8]) {
      final out = correctSignal(model, target, [v, v, v], white: white);
      for (final c in out) {
        expect((c - v).abs(), lessThan(0.12), reason: 'grey $v -> $out');
      }
    }
  });
}
