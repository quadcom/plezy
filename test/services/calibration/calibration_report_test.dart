import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_report.dart';
import 'package:plezy/services/calibration/calibration_run.dart';

GreyResult _grey(int percent, double luminance, {double deltaE = 0.5}) =>
    GreyResult(percent: percent, deltaE: deltaE, gamma: 2.4, luminance: luminance);

CalibrationReport _report({double white = 120, double black = 0.05, double greyError = 0.5}) => CalibrationReport(
  white: white,
  black: black,
  greys: [for (var p = 10; p <= 90; p += 10) _grey(p, white * (p / 100) * (p / 100), deltaE: greyError)],
  colourErrors: const [1.0, 1.2],
);

/// Readings of a screen with exactly [standard]'s primaries and a D65 white.
Map<String, Xyz> _readings(GamutStandard standard, {double black = 0.05, double whiteX = d65x, double whiteY = d65y}) {
  final p = standard.primaries;
  return {
    'grey0': Xyz.fromxyY(d65x, d65y, black),
    'grey100': Xyz.fromxyY(whiteX, whiteY, 120),
    'red': Xyz.fromxyY(p[0].x, p[0].y, 25) + Xyz.fromxyY(d65x, d65y, black),
    'green': Xyz.fromxyY(p[1].x, p[1].y, 85) + Xyz.fromxyY(d65x, d65y, black),
    'blue': Xyz.fromxyY(p[2].x, p[2].y, 9) + Xyz.fromxyY(d65x, d65y, black),
  };
}

void main() {
  group('gamut coverage', () {
    test('a standard covers itself 100%', () {
      for (final s in GamutStandard.values) {
        expect(gamutCoverage(s.primaries, s), closeTo(100, 1e-9));
      }
    });

    test('a P3 screen covers all of BT.709; a BT.709 screen covers about 74% of P3 and 53% of BT.2020', () {
      expect(gamutCoverage(GamutStandard.dciP3.primaries, GamutStandard.bt709), closeTo(100, 0.01));
      final p3 = polygonArea(GamutStandard.dciP3.primaries);
      final b709 = polygonArea(GamutStandard.bt709.primaries);
      final b2020 = polygonArea(GamutStandard.bt2020.primaries);
      // BT.709 lies inside both, so the overlap is BT.709 itself.
      expect(gamutCoverage(GamutStandard.bt709.primaries, GamutStandard.dciP3), closeTo(b709 / p3 * 100, 0.01));
      expect(gamutCoverage(GamutStandard.bt709.primaries, GamutStandard.dciP3), closeTo(73.7, 0.5));
      expect(gamutCoverage(GamutStandard.bt709.primaries, GamutStandard.bt2020), closeTo(b709 / b2020 * 100, 0.01));
      expect(gamutCoverage(GamutStandard.bt709.primaries, GamutStandard.bt2020), closeTo(52.9, 0.5));
    });

    test('winding order does not matter, and a partly outside triangle is clipped', () {
      final reversed = GamutStandard.bt709.primaries.reversed.toList();
      expect(gamutCoverage(reversed, GamutStandard.bt709), closeTo(100, 1e-9));
      // BT.2020 against BT.709: 709 is inside 2020, so 2020 covers 709 fully.
      expect(gamutCoverage(GamutStandard.bt2020.primaries, GamutStandard.bt709), closeTo(100, 0.01));
    });

    test('the measured triangle takes black off each corner', () {
      final gamut = measuredGamut(_readings(GamutStandard.bt709, black: 2));
      expect(gamut, isNotNull);
      expect(gamut![0].x, closeTo(0.64, 1e-6));
      expect(gamut[1].y, closeTo(0.60, 1e-6));
    });
  });

  group('white point', () {
    test('D65 is about 6504 K and 0 from D65', () {
      expect(colourTemperature((x: d65x, y: d65y)), closeTo(6504, 10));
      expect(distanceFromD65((x: d65x, y: d65y)), closeTo(0, 1e-12));
    });

    test('a warm white reads lower', () {
      expect(colourTemperature((x: 0.409, y: 0.427)), lessThan(4500));
      expect(distanceFromD65((x: 0.409, y: 0.427)), greaterThan(0.02));
    });

    test('visible colours: D65 inside, an impossible point outside', () {
      expect(insideSpectralLocus((x: d65x, y: d65y)), isTrue);
      expect(insideSpectralLocus((x: 0.8, y: 0.8)), isFalse);
      for (final s in GamutStandard.values) {
        for (final p in s.primaries) {
          expect(insideSpectralLocus(p), isTrue, reason: '${s.label} $p');
        }
      }
    });
  });

  group('checks before Use (Amendment 4)', () {
    test('a good, verified run passes', () {
      final w = checkCalibration(
        before: _report(greyError: 2),
        after: _report(),
        readings: _readings(GamutStandard.bt709),
      );
      expect(w, isEmpty);
    });

    test('worse after than before, and still high', () {
      final w = checkCalibration(
        before: _report(greyError: 2),
        after: _report(greyError: 11),
        readings: _readings(GamutStandard.bt709),
      );
      expect(w, containsAll([CalibrationWarning.afterWorse, CalibrationWarning.afterHigh]));
      expect(w.first.severe, isTrue);
    });

    test('a bright black or low contrast (the 0.92 cd/m², 153:1 run)', () {
      final w = checkCalibration(
        before: _report(white: 141, black: 0.92),
        after: _report(),
        readings: _readings(GamutStandard.bt709),
      );
      expect(w, contains(CalibrationWarning.blackHigh));
      expect(
        checkCalibration(
          before: _report(white: 40, black: 0.2),
          after: _report(),
          readings: _readings(GamutStandard.bt709),
        ),
        contains(CalibrationWarning.blackHigh),
      );
    });

    test('greys out of order', () {
      final before = CalibrationReport(
        white: 120,
        black: 0.05,
        greys: [_grey(10, 1.0), _grey(20, 0.8), _grey(30, 5)],
        colourErrors: const [],
      );
      expect(
        checkCalibration(before: before, after: _report(), readings: _readings(GamutStandard.bt709)),
        contains(CalibrationWarning.greysNotRising),
      );
    });

    test('a primary outside the visible colours', () {
      final readings = _readings(GamutStandard.bt709)..['green'] = Xyz.fromxyY(0.05, 0.95, 80);
      expect(
        checkCalibration(before: _report(), after: _report(), readings: readings),
        contains(CalibrationWarning.primaryOutside),
      );
    });

    test('not verified, and a warm white (report only)', () {
      final w = checkCalibration(
        before: _report(),
        after: null,
        readings: _readings(GamutStandard.bt709, whiteX: 0.409, whiteY: 0.427),
      );
      expect(w, containsAll([CalibrationWarning.notVerified, CalibrationWarning.whiteOff]));
      expect(CalibrationWarning.whiteOff.severe, isFalse);
    });
  });

  test('the saved report holds the chart, coverage and both runs', () {
    final readings = _readings(GamutStandard.dciP3);
    final html = buildCalibrationReportHtml(
      CalibrationReportData(
        date: DateTime(2026, 12, 22, 23, 5),
        meter: 'i1 Display',
        target: 'BT.709 · gamma2.4',
        before: _report(greyError: 3),
        after: _report(greyError: 0.8),
        gamut: measuredGamut(readings),
        white: xyOf(readings['grey100']!),
        warnings: const ['<careful>'],
        labels: const {'title': 'Calibration report', 'before': 'before', 'after': 'after'},
      ),
    );
    expect(html, startsWith('<!DOCTYPE html>'));
    expect(html, contains('<svg'));
    expect(html, contains('BT.709: 100.0%'));
    expect(html, contains('DCI-P3: 100.0%'));
    expect(html, contains('&lt;careful&gt;'));
    expect(html, contains('${colourTemperature((x: d65x, y: d65y)).round()} K'));
    expect(html, contains('3.0'));
    expect(html, contains('0.8'));
  });
}
