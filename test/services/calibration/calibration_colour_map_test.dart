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

  group('mapping onto the measured limit (Amendment 17)', () {
    final map = ColourMap.fromReadings(model, patches, readings, 7)!;
    final white = colourMapWhite(model);

    test('colours well inside the limit get exactly the signal they got before', () {
      final limits = GamutLimits.of(map, target);
      var checked = 0;
      for (final codes in const [
        [194, 150, 130],
        [115, 82, 68],
        [98, 122, 157],
        [87, 108, 67],
        [160, 120, 100],
        [140, 140, 120],
        [100, 110, 130],
      ]) {
        final rgb = [for (final c in codes) c / 255];
        final m = mapToGamut(map, target, rgb, limits);
        // This screen pulls saturated colours in, so a few of these sit near
        // its limit; only those well inside must be untouched.
        if (m.reach >= 0.8) continue;
        checked++;
        final before = colourMapSignal(map, target, rgb, white: white);
        for (var c = 0; c < 3; c++) {
          expect(m.rgb[c], closeTo(before[c], 1e-9), reason: '$codes channel $c');
        }
      }
      expect(checked, greaterThanOrEqualTo(4));
      for (var i = 0; i <= 10; i++) {
        final grey = [i / 10, i / 10, i / 10];
        expect(gamutMappedSignal(map, target, grey, limits), colourMapSignal(map, target, grey, white: white));
      }
    });

    test('BT.2020 primaries on this BT.709 screen land on its limit, at full strength', () {
      const wide = CalibrationTarget(primaries: CalibrationPrimaries.bt2020, gamma: CalibrationGamma.gamma24);
      final limits = GamutLimits.of(map, wide);
      for (final codes in const [
        [255, 0, 0],
        [0, 255, 0],
        [0, 0, 255],
        [0, 255, 255],
        [255, 0, 255],
        [255, 255, 0],
      ]) {
        final rgb = [for (final c in codes) c / 255];
        final m = mapToGamut(map, wide, rgb, limits);
        expect(m.boundary, isNotNull, reason: '$codes');
        expect(m.reach, greaterThan(1), reason: '$codes is beyond a BT.709 screen');
        // On a face of the signal cube: some channel at 0 or full.
        expect(m.rgb.any((v) => v <= 1e-6 || v >= 1 - 1e-6), isTrue, reason: '$codes ${m.rgb}');
        final shown = Lab.fromXyz(map.predict(m.rgb), white);
        final chroma = math.sqrt(shown.a * shown.a + shown.b * shown.b);
        expect(chroma, greaterThanOrEqualTo(0.95 * m.boundary!.c), reason: '$codes');
      }
    });

    test('a ramp to full BT.2020 red follows the limit smoothly, without jumps', () {
      const wide = CalibrationTarget(primaries: CalibrationPrimaries.bt2020, gamma: CalibrationGamma.gamma24);
      final limits = GamutLimits.of(map, wide);
      GamutMapping? previous;
      for (var i = 0; i <= 40; i++) {
        final s = i / 40;
        final rgb = [0.6 + 0.4 * s, 0.6 * (1 - s), 0.6 * (1 - s)];
        final m = mapToGamut(map, wide, rgb, limits);
        for (final c in m.rgb) {
          expect(c, inInclusiveRange(0.0, 1.0));
        }
        final shown = Lab.fromXyz(map.predict(m.rgb), white);
        final chroma = math.sqrt(shown.a * shown.a + shown.b * shown.b);
        final boundary = m.boundary;
        if (boundary == null) continue; // the grey at the start
        // Beyond the knee the colour sits at the limit (the ramp is far out).
        if (m.reach > 1.2) expect(chroma, greaterThan(0.9 * boundary.c), reason: 'step $i');
        if (previous != null) {
          // The limit itself moves only a little from step to step, and so
          // does the signal.
          expect((boundary.c - previous.boundary!.c).abs(), lessThan(3), reason: 'step $i');
          expect((boundary.l - previous.boundary!.l).abs(), lessThan(2), reason: 'step $i');
          for (var c = 0; c < 3; c++) {
            expect((m.rgb[c] - previous.rgb[c]).abs(), lessThan(0.1), reason: 'step $i channel $c');
          }
        }
        previous = m;
      }
    });

    // The largest step of both sits at the cube's bright yellow edge
    // (r and g full, b small), which this screen can't show; on the real
    // projector's readings the new LUT is the smoother one (offline proof).
    test('the LUT stays smooth: no step bigger than the first colour map\'s largest + 0.05', () {
      const size = 17;
      const last = size - 1;
      final text = buildColourMapLut(map, target, size: size);
      expect(text, contains('colour map 7x7x7'));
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
      expect(newStep, lessThanOrEqualTo(oldStep + 0.05), reason: 'old $oldStep, new $newStep');
    });
  });

  test('a grid with uneven levels per channel predicts the screen at its own points (Amendment 18)', () {
    const levels = [
      [0, 43, 85, 128, 213, 255],
      [0, 85, 100, 170, 255],
      [0, 43, 128, 213, 255],
    ];
    final grid = gridPatchesAt(levels);
    final uneven = {
      for (final p in [...patches, ...grid]) p.id: screen(p.rgb),
    };
    final map = ColourMap.fromReadingsAt(model, [...patches, ...grid], uneven, levels)!;
    expect(map.label, '6x5x5');
    for (final codes in const [
      [213, 170, 43],
      [43, 255, 213],
      [128, 85, 0],
    ]) {
      final rgb = [for (final c in codes) c / 255];
      final want = screen(rgb);
      final got = map.predict(rgb);
      expect((got.y - want.y).abs(), lessThan(1e-9), reason: '$codes');
      expect((got.x - want.x).abs(), lessThan(1e-9), reason: '$codes');
    }
    // A level missing from the readings: no map.
    expect(ColourMap.fromReadingsAt(model, patches, readings, levels), isNull);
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
