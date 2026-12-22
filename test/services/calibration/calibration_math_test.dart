import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_meter.dart';

void main() {
  group('colour maths', () {
    test('BT.709 primaries add up to D65 white with Y = 1', () {
      final white = CalibrationPrimaries.bt709.toXyz.apply([1, 1, 1]);
      expect(white[1], closeTo(1, 1e-9));
      final xyz = Xyz(white[0], white[1], white[2]);
      expect(xyz.cx, closeTo(d65x, 1e-6));
      expect(xyz.cy, closeTo(d65y, 1e-6));
    });

    test('a matrix times its inverse is the identity', () {
      final m = CalibrationPrimaries.bt2020.toXyz;
      final v = m.inverse()!.apply(m.apply([0.2, 0.5, 0.9]));
      expect(v[0], closeTo(0.2, 1e-9));
      expect(v[1], closeTo(0.5, 1e-9));
      expect(v[2], closeTo(0.9, 1e-9));
      expect(const Mat3([1, 2, 3, 2, 4, 6, 0, 0, 1]).inverse(), isNull);
    });

    test('Lab of the reference white is 100, 0, 0', () {
      const white = Xyz(95.047, 100, 108.883);
      final lab = Lab.fromXyz(white, white);
      expect(lab.l, closeTo(100, 1e-9));
      expect(lab.a, closeTo(0, 1e-9));
      expect(lab.b, closeTo(0, 1e-9));
    });

    test('Delta E 2000 matches the published test pairs (Sharma 2005)', () {
      expect(deltaE2000(const Lab(50, 2.6772, -79.7751), const Lab(50, 0, -82.7485)), closeTo(2.0425, 1e-4));
      expect(deltaE2000(const Lab(50, 3.1571, -77.2803), const Lab(50, 0, -82.7485)), closeTo(2.8615, 1e-4));
      expect(deltaE2000(const Lab(50, 2.5, 0), const Lab(73, 25, -18)), closeTo(27.1492, 1e-4));
      expect(deltaE2000(const Lab(60, 10, 10), const Lab(60, 10, 10)), 0);
    });

    test('gamma targets run from 0 to 1, and BT.1886 lifts the shadows', () {
      for (final g in CalibrationGamma.values) {
        expect(g.relative(0, white: 100, black: 0.05), closeTo(0, 1e-9));
        expect(g.relative(1, white: 100, black: 0.05), closeTo(1, 1e-9));
      }
      expect(CalibrationGamma.gamma24.relative(0.5, white: 100, black: 0), closeTo(math.pow(0.5, 2.4), 1e-9));
      expect(
        CalibrationGamma.bt1886.relative(0.1, white: 100, black: 0.1),
        greaterThan(CalibrationGamma.gamma24.relative(0.1, white: 100, black: 0.1)),
      );
    });

    test('a channel curve inverts what it maps and never falls', () {
      final curve = ChannelCurve.fromPoints({0.25: 0.05, 0.5: 0.2, 0.6: 0.19, 0.75: 0.5});
      expect(curve.forward(0.6), greaterThanOrEqualTo(curve.forward(0.5)));
      for (final v in [0.1, 0.3, 0.5, 0.8, 0.95]) {
        expect(curve.forward(curve.inverse(curve.forward(v))), closeTo(curve.forward(v), 1e-9));
      }
      expect(curve.inverse(0), 0);
      expect(curve.inverse(1), 1);
    });
  });

  group('correction', () {
    final screen = SimulatedMeter.screen;
    const target = CalibrationTarget();

    test('the corrected signal makes the screen show the target', () {
      final white = screen.maxD65White;
      final refWhite = Xyz.fromxyY(d65x, d65y, white);
      for (final rgb in [
        [1.0, 1.0, 1.0],
        [0.5, 0.5, 0.5],
        [0.2, 0.2, 0.2],
        [0.8, 0.3, 0.3],
        [0.3, 0.6, 0.4],
      ]) {
        final shown = screen.predict(correctSignal(screen, target, rgb, white: white));
        final want = target.expected(rgb, black: screen.black, white: white);
        expect(
          deltaE2000(Lab.fromXyz(want, refWhite), Lab.fromXyz(shown, refWhite)),
          lessThan(1.0),
          reason: 'signal $rgb',
        );
      }
    });

    test('the brightest D65 white is below the native white but close to it', () {
      final native = screen.predict([1, 1, 1]).y;
      expect(screen.maxD65White, lessThanOrEqualTo(native + 1e-6));
      expect(screen.maxD65White, greaterThan(native * 0.8));
    });

    test('the cube file has the header and size^3 rows in 0..1', () {
      final cube = buildCubeLut(screen, target, size: 5);
      final lines = cube.trim().split('\n');
      expect(lines, contains('LUT_3D_SIZE 5'));
      final rows = lines.where((l) => RegExp(r'^[0-9.]+ [0-9.]+ [0-9.]+$').hasMatch(l)).toList();
      expect(rows, hasLength(125));
      for (final row in rows) {
        for (final v in row.split(' ').map(double.parse)) {
          expect(v, inInclusiveRange(0, 1));
        }
      }
      // Black in gives black out.
      expect(rows.first, '0.000000 0.000000 0.000000');
    });

    test('a screen with no colour difference between primaries cannot be fitted', () {
      const same = Xyz(10, 10, 10);
      expect(DisplayModel.fit(black: Xyz.zero, red: same, green: same, blue: same), isNull);
    });

    test('point gamma reads back the exponent of a pure power curve', () {
      final y = 0.05 + 99.95 * math.pow(0.5, 2.2);
      expect(pointGamma(0.5, y, white: 100, black: 0.05), closeTo(2.2, 1e-9));
      expect(pointGamma(0, 0.05, white: 100, black: 0.05), isNull);
    });
  });
}
