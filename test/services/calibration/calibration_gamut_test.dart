import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_colour_map.dart';
import 'package:plezy/services/calibration/calibration_gamut.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_patches.dart';

/// Amendment 17: the screen's limit from the outer faces of what it shows,
/// and the soft knee that maps onto it. Amendment 18: the per-run level choice.
void main() {
  // A screen whose limit is known: BT.709 primaries, gamma 2.2, colours add.
  const peak = 60.0;
  final white = Xyz.fromxyY(d65x, d65y, peak);
  final toXyz = CalibrationPrimaries.bt709.toXyz;
  Xyz screen(List<double> rgb) {
    final xyz = toXyz.apply([for (final c in rgb) math.pow(c.clamp(0.0, 1.0), 2.2).toDouble()]);
    return Xyz(xyz[0], xyz[1], xyz[2]).scale(peak);
  }

  final boundary = GamutBoundary.of(screen, white);

  group('gamut boundary', () {
    test('each primary and secondary is the cusp of its own hue', () {
      for (final rgb in const [
        [1.0, 0.0, 0.0],
        [0.0, 1.0, 0.0],
        [0.0, 0.0, 1.0],
        [0.0, 1.0, 1.0],
        [1.0, 0.0, 1.0],
        [1.0, 1.0, 0.0],
      ]) {
        final lab = Lab.fromXyz(screen(rgb), white);
        final chroma = math.sqrt(lab.a * lab.a + lab.b * lab.b);
        final cusp = boundary.slice(math.atan2(lab.b, lab.a)).cusp!;
        expect(cusp.c, closeTo(chroma, 0.01 * chroma), reason: '$rgb');
        expect(cusp.l, closeTo(lab.l, 0.5), reason: '$rgb');
        for (var c = 0; c < 3; c++) {
          expect(cusp.rgb[c], closeTo(rgb[c], 0.02), reason: '$rgb channel $c');
        }
      }
    });

    test('a colour inside is short of the limit, its full-strength version is on it', () {
      final lab = Lab.fromXyz(screen(const [0.8, 0.3, 0.2]), white);
      final chroma = math.sqrt(lab.a * lab.a + lab.b * lab.b);
      final slice = boundary.slice(math.atan2(lab.b, lab.a));
      final cusp = slice.cusp!;
      final hit = slice.farthestHit(cusp.l, lab.l - cusp.l, chroma)!;
      expect(hit.t, greaterThan(1.1), reason: 'inside: the limit is further out than the colour');
      // The point the line meets sits on a face of the signal cube.
      expect(hit.point.rgb.any((v) => v <= 1e-9 || v >= 1 - 1e-9), isTrue);
      // And the screen really shows about that colour for that signal.
      final shown = Lab.fromXyz(screen(hit.point.rgb), white);
      final want = Lab(
        hit.point.l,
        hit.point.c * math.cos(math.atan2(lab.b, lab.a)),
        hit.point.c * math.sin(math.atan2(lab.b, lab.a)),
      );
      expect(deltaE2000(shown, want), lessThan(1.0));
    });

    test('the slice is closed from black to white', () {
      for (var h = 0; h < 360; h += 15) {
        final slice = boundary.slice(h * math.pi / 180);
        expect(slice.segments, isNotEmpty, reason: 'hue $h');
        final ls = [
          for (final (p, q) in slice.segments) ...[p.l, q.l],
        ];
        expect(ls.reduce(math.min), lessThan(2), reason: 'hue $h reaches black');
        expect(ls.reduce(math.max), greaterThan(98), reason: 'hue $h reaches white');
      }
    });
  });

  group('soft knee', () {
    test('nothing changes up to 85%, or when the target is inside the screen', () {
      expect(gamutKnee(0.5, 1.4), 0.5);
      expect(gamutKnee(0.85, 1.4), 0.85);
      expect(gamutKnee(0.95, 1.0), 0.95);
      expect(gamutKnee(0.95, 0.9), 0.95);
    });

    test('the target\'s limit lands exactly on the screen\'s', () {
      for (final limit in [1.01, 1.2, 1.5, 3.0]) {
        expect(gamutKnee(limit, limit), closeTo(1.0, 1e-9), reason: 'limit $limit');
      }
    });

    test('rises without a kink and never passes the limit', () {
      const limit = 1.5;
      var previous = gamutKnee(0.85, limit);
      for (var i = 1; i <= 100; i++) {
        final x = 0.85 + (limit - 0.85) * i / 100;
        final y = gamutKnee(x, limit);
        expect(y, greaterThan(previous));
        expect(y, lessThanOrEqualTo(1 + 1e-9));
        previous = y;
      }
      // Slope 1 at the knee.
      const h = 1e-6;
      expect((gamutKnee(0.85 + h, limit) - 0.85) / h, closeTo(1.0, 1e-3));
    });
  });

  group('per-run level choice (Amendment 18 item 2)', () {
    final curve = ChannelCurve.power(2.2, steps: 64);
    final red = Xyz.fromxyY(0.64, 0.33, 0.2126 * peak);
    List<Xyz> rampOf(double Function(int code) light) => [for (final code in sevenLevels) red.scale(light(code))];

    test('an ordinary ramp keeps the default levels', () {
      final choice = chooseChannelLevels(sevenLevels, rampOf((c) => curve.forward(c / 255)), curve, white);
      expect(choice.levels, defaultFineLevels);
      expect(choice.dropped, 170);
      expect(choice.costs.keys, [43, 85, 128, 170, 213]);
    });

    test('a ramp with a bend at 170 keeps 170 and drops another', () {
      final choice = chooseChannelLevels(
        sevenLevels,
        rampOf((c) => curve.forward(c / 255) * (c == 170 ? 1.35 : 1)),
        curve,
        white,
      );
      expect(choice.levels, contains(170));
      expect(choice.levels, hasLength(6));
      expect(choice.dropped, isNot(170));
    });

    test('a ramp that stops rising at 213 keeps 213', () {
      final choice = chooseChannelLevels(
        sevenLevels,
        rampOf((c) => c == 255 ? curve.forward(213 / 255) * 1.02 : curve.forward(c / 255)),
        curve,
        white,
      );
      expect(choice.levels, contains(213));
    });

    test('the fine set reads each primary at seven codes before the grid', () {
      final first = PatchSet.map6.firstPatches;
      final codes = {for (final p in first) p.codes.join('/')};
      expect(
        codes,
        containsAll({
          for (final code in sevenLevels) ...['$code/0/0', '0/$code/0', '0/0/$code'],
        }),
      );
      expect(first.length, PatchSet.full.patches.length + 12);
      final grid = PatchSet.map6.patches.where((p) => p.kind == PatchKind.grid).length;
      // 216 grid colours less those already read (black, white, six full
      // colours, the 12 extra ramp points, the 50% ramps and 50% grey).
      expect(grid, lessThan(216));
      expect(grid, greaterThan(180));
      expect(PatchSet.map6.patches.length, lessThan(PatchSet.map7.patches.length * 0.75));
      expect(PatchSet.offered, [PatchSet.quick, PatchSet.full, PatchSet.map5, PatchSet.map6, PatchSet.map7]);
    });
  });
}
