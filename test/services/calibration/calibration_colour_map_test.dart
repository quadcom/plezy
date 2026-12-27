import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_colour_map.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_patches.dart';

/// Amendment 12: a screen that maps colours itself (desaturates mid colours by
/// how saturated they are, like the Sony in BT.2020) can't be fixed by a 3x3
/// mix; a correction built from a measured grid can.
void main() {
  const target = CalibrationTarget(primaries: CalibrationPrimaries.bt709, gamma: CalibrationGamma.gamma24);
  final toXyz = CalibrationPrimaries.bt709.toXyz;
  const peak = 60.0;
  const blackY = 0.01;
  final black = Xyz.fromxyY(d65x, d65y, blackY);

  /// The simulated screen: gamma 2.2, then each colour pulled towards its own
  /// luminance by up to 35% for the most saturated (not a linear mix).
  Xyz screen(List<double> rgb) {
    final lin = [for (final c in rgb) math.pow(c.clamp(0.0, 1.0), 2.2).toDouble()];
    final y = 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2];
    final hi = lin.reduce(math.max);
    final lo = lin.reduce(math.min);
    final sat = hi <= 0 ? 0.0 : (hi - lo) / hi;
    final keep = 1 - 0.35 * sat * sat;
    final mixed = [for (final c in lin) y + (c - y) * keep];
    final xyz = toXyz.apply(mixed);
    return black + Xyz(xyz[0], xyz[1], xyz[2]).scale(peak);
  }

  // What a Colour map (fine) run would read.
  final patches = PatchSet.map7.patches;
  final readings = {for (final p in patches) p.id: screen(p.rgb)};
  final model = DisplayModel.fit(
    black: readings['grey0']!,
    red: readings['red']!,
    green: readings['green']!,
    blue: readings['blue']!,
    white: readings['grey100'],
    greys: {
      for (final p in patches)
        if (p.kind == PatchKind.grey) p.rgb[0]: readings[p.id]!,
    },
  )!;

  test('the colour map grid is complete and predicts the screen at its own points', () {
    final map = ColourMap.fromReadings(model, patches, readings, 7)!;
    for (final codes in const [
      [0, 0, 0],
      [255, 255, 255],
      [128, 0, 255],
      [43, 213, 85],
    ]) {
      final rgb = [for (final c in codes) c / 255];
      final want = screen(rgb);
      final got = map.predict(rgb);
      expect((got.y - want.y).abs(), lessThan(0.02 * peak), reason: '$codes');
    }
    expect(PatchSet.map5.patches.where((p) => p.kind == PatchKind.grid), hasLength(111));
  });

  test('mid colours land on target with the map, where the 3x3 mix misses them', () {
    final map = ColourMap.fromReadings(model, patches, readings, 7)!;
    final whiteY = model.maxD65White;
    final white = Xyz.fromxyY(d65x, d65y, whiteY);
    double errorOf(List<double> signal, List<double> rgb) => deltaE2000(
      Lab.fromXyz(screen(signal), white),
      Lab.fromXyz(target.expected(rgb, black: model.black, white: whiteY), white),
    );
    var mapTotal = 0.0;
    var matrixTotal = 0.0;
    const skinAndFriends = [
      [194, 150, 130],
      [115, 82, 68],
      [98, 122, 157],
      [87, 108, 67],
      [133, 128, 177],
      [160, 120, 100],
    ];
    for (final codes in skinAndFriends) {
      final rgb = [for (final c in codes) c / 255];
      mapTotal += errorOf(colourMapSignal(map, target, rgb, white: white), rgb);
      matrixTotal += errorOf(correctSignal(model, target, rgb, white: whiteY), rgb);
    }
    final mapAverage = mapTotal / skinAndFriends.length;
    final matrixAverage = matrixTotal / skinAndFriends.length;
    expect(mapAverage, lessThan(1.5));
    expect(mapAverage, lessThan(matrixAverage));
  });

  test('a colour the screen cannot show comes in smoothly, never wrapping or jumping', () {
    final map = ColourMap.fromReadings(model, patches, readings, 7)!;
    final white = Xyz.fromxyY(d65x, d65y, model.maxD65White);
    List<double>? previous;
    // A ramp from grey to full red: the signal must keep rising in red.
    for (var i = 0; i <= 10; i++) {
      final s = i / 10;
      final rgb = [0.5 + 0.5 * s, 0.5 * (1 - s), 0.5 * (1 - s)];
      final v = colourMapSignal(map, target, rgb, white: white);
      for (final c in v) {
        expect(c, inInclusiveRange(0.0, 1.0));
      }
      if (previous != null) expect(v[0], greaterThanOrEqualTo(previous[0] - 0.02));
      previous = v;
    }
  });

  test('greys only keeps the greys right and leaves colour mixing alone', () {
    final whiteY = model.maxD65White;
    final grey = correctSignalGreysOnly(model, target, const [0.5, 0.5, 0.5], white: whiteY);
    final both = correctSignal(model, target, const [0.5, 0.5, 0.5], white: whiteY);
    for (var c = 0; c < 3; c++) {
      expect(grey[c], closeTo(both[c], 0.002));
    }
    // A pure channel stays a pure channel.
    final red = correctSignalGreysOnly(model, target, const [0.6, 0, 0], white: whiteY);
    expect(red[1], closeTo(0, 0.01));
    expect(red[2], closeTo(0, 0.01));
  });

  group('edge blend (Amendment 16)', () {
    final map = ColourMap.fromReadings(model, patches, readings, 7)!;
    final whiteY = model.maxD65White;
    final white = Xyz.fromxyY(d65x, d65y, whiteY);

    test('primaries and secondaries get the screen\'s full native strength', () {
      for (final codes in const [
        [255, 0, 0],
        [0, 255, 0],
        [0, 0, 255],
        [0, 255, 255],
        [255, 0, 255],
        [255, 255, 0],
      ]) {
        final rgb = [for (final c in codes) c / 255];
        expect(edgeWeight(rgb), 1.0, reason: '$codes');
        final v = edgeBlendedSignal(map, target, rgb, white: white);
        final native = correctSignalGreysOnly(model, target, rgb, white: whiteY);
        for (var c = 0; c < 3; c++) {
          expect(v[c], closeTo(native[c], 1e-9), reason: '$codes channel $c');
          if (codes[c] == 255) {
            expect(v[c], greaterThanOrEqualTo(0.97), reason: '$codes channel $c');
          } else {
            expect(v[c], lessThanOrEqualTo(0.03), reason: '$codes channel $c');
          }
        }
      }
    });

    test('a mid colour and the greys keep the colour map exactly', () {
      final skin = [194 / 255, 150 / 255, 130 / 255];
      expect(edgeWeight(skin), 0.0);
      expect(edgeBlendedSignal(map, target, skin, white: white), colourMapSignal(map, target, skin, white: white));
      for (var i = 0; i <= 10; i++) {
        final grey = [i / 10, i / 10, i / 10];
        expect(edgeWeight(grey), 0.0);
        expect(edgeBlendedSignal(map, target, grey, white: white), colourMapSignal(map, target, grey, white: white));
      }
    });

    test('the weight rises smoothly from s 0.75 to 1', () {
      expect(edgeWeight(const [1, 0.25, 0.25]), 0.0);
      expect(edgeWeight(const [1, 0.125, 0.125]), closeTo(0.5, 1e-12));
      expect(edgeWeight(const [0.5, 0, 0]), 1.0);
      var previous = 0.0;
      for (var i = 0; i <= 20; i++) {
        final w = edgeWeight([1, 0.25 * (1 - i / 20), 0]);
        expect(w, greaterThanOrEqualTo(previous));
        previous = w;
      }
    });

    test('the LUT stays smooth: no step bigger than the old map\'s largest + 0.02', () {
      const size = 17;
      const last = size - 1;
      final text = buildColourMapLut(map, target, size: size);
      final rows = text
          .split('\n')
          .where((l) => l.isNotEmpty && RegExp(r'^[0-9.]').hasMatch(l))
          .map((l) => l.split(' ').map(double.parse).toList())
          .toList();
      expect(rows, hasLength(size * size * size));
      final old = <List<double>>[
        for (var b = 0; b < size; b++)
          for (var g = 0; g < size; g++)
            for (var r = 0; r < size; r++) colourMapSignal(map, target, [r / last, g / last, b / last], white: white),
      ];
      double largestStep(List<List<double>> lut) {
        var largest = 0.0;
        for (var b = 0; b < size; b++) {
          for (var g = 0; g < size; g++) {
            for (var r = 0; r < size; r++) {
              final i = r + size * (g + size * b);
              for (final j in [if (r < last) i + 1, if (g < last) i + size, if (b < last) i + size * size]) {
                for (var c = 0; c < 3; c++) {
                  largest = math.max(largest, (lut[i][c] - lut[j][c]).abs());
                }
              }
            }
          }
        }
        return largest;
      }

      final oldStep = largestStep(old);
      final newStep = largestStep(rows);
      expect(newStep, lessThanOrEqualTo(oldStep + 0.02), reason: 'old $oldStep, new $newStep');
    });
  });

  test('Lab round-trips through XYZ', () {
    final white = Xyz.fromxyY(d65x, d65y, 100);
    for (final xyz in [const Xyz(20, 25, 30), const Xyz(0.5, 0.4, 0.3), const Xyz(80, 60, 10)]) {
      final back = Lab.fromXyz(xyz, white).toXyz(white);
      expect(back.x, closeTo(xyz.x, 1e-6));
      expect(back.y, closeTo(xyz.y, 1e-6));
      expect(back.z, closeTo(xyz.z, 1e-6));
    }
  });
}
