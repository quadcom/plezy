import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_colour_map.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_patches.dart';
import 'package:plezy/services/calibration/calibration_run.dart';

/// The offline proof (auto-calibration.md Amendments 17 and 18), on the real
/// readings of the first finished colour-map run: the Sony XW5000ES in its
/// BT.2020 colour space, Bright Cinema, 2026-12-26 18:41, every "before"
/// reading of the 7x7x7 run. The measured grid stands in for the projector
/// (ColourMap.predict is the truth), so each correction can be scored without
/// a meter.
void main() {
  const target = CalibrationTarget(primaries: CalibrationPrimaries.bt2020, gamma: CalibrationGamma.gamma24);
  final rows = File(
    'test/services/calibration/fixtures/xw5000_bt2020_202612261830.csv',
  ).readAsLinesSync().skip(1).where((l) => l.trim().isNotEmpty).map((l) => l.split(',')).toList();
  final readings = <String, Xyz>{
    for (final r in rows) r[0]: Xyz(double.parse(r[4]), double.parse(r[5]), double.parse(r[6])),
  };
  final patches = PatchSet.map7.patches;
  final model = fitDisplay(patches, readings)!;
  final truth = ColourMap.fromReadings(model, patches, readings, 7)!;
  final white = colourMapWhite(model);

  test('the fixture is the whole 7x7x7 run', () {
    expect(readings, hasLength(403));
    for (final patch in patches) {
      expect(readings[patch.id], isNotNull, reason: patch.id);
    }
  });

  test('Amendment 17 against the first colour map and Amendment 16, on the verify colours', () {
    final limits = GamutLimits.of(truth, target);

    // Amendment 16 as it was built (ca7dbb589), for the comparison only.
    List<double> edgeBlended(List<double> rgb) {
      final hi = rgb.reduce(math.max);
      var w = 0.0;
      if (hi > 0) {
        final t = (((hi - rgb.reduce(math.min)) / hi - 0.75) / 0.25).clamp(0.0, 1.0);
        w = t * t * (3 - 2 * t);
      }
      if (w <= 0) return colourMapSignal(truth, target, rgb, white: white);
      final native = correctSignalGreysOnly(model, target, rgb, white: white.y);
      if (w >= 1) return [for (final v in native) v.clamp(0.0, 1.0)];
      final mapped = colourMapSignal(truth, target, rgb, white: white);
      return [for (var c = 0; c < 3; c++) ((1 - w) * mapped[c] + w * native[c]).clamp(0.0, 1.0)];
    }

    double errorOf(List<double> signal, List<double> rgb) => deltaE2000(
      Lab.fromXyz(truth.predict(signal), white),
      Lab.fromXyz(target.expected(rgb, black: model.black, white: white.y), white),
    );

    final lines = <String>['patch        reach   none     (a)     (b)     (c)'];
    final inside = <List<double>>[];
    final outside = <List<double>>[];
    final edges = <String, double>{};
    for (final patch in PatchSet.verify.patches) {
      final rgb = patch.rgb;
      final m = mapToGamut(truth, target, rgb, limits);
      final e = [
        errorOf(rgb, rgb),
        errorOf(colourMapSignal(truth, target, rgb, white: white), rgb),
        errorOf(edgeBlended(rgb), rgb),
        errorOf(m.rgb, rgb),
      ];
      (m.reach <= 1 ? inside : outside).add(e);
      lines.add(
        '${patch.id.padRight(12)} ${m.reach.toStringAsFixed(2).padLeft(5)} '
        '${e.map((v) => v.toStringAsFixed(2).padLeft(7)).join(' ')}',
      );
      if (patch.kind != PatchKind.colour && patch.isColour) {
        final shown = Lab.fromXyz(truth.predict(m.rgb), white);
        edges[patch.id] = math.sqrt(shown.a * shown.a + shown.b * shown.b) / m.boundary!.c;
      }
    }
    double avg(List<List<double>> rows, int k) =>
        rows.isEmpty ? 0 : rows.map((r) => r[k]).reduce((a, b) => a + b) / rows.length;
    double worst(List<List<double>> rows, int k) => rows.isEmpty ? 0 : rows.map((r) => r[k]).reduce(math.max);
    final all = [...inside, ...outside];
    String summary(String name, List<List<double>> rows) =>
        '$name (${rows.length}): avg ${[for (var k = 0; k < 4; k++) avg(rows, k).toStringAsFixed(2)].join(' / ')}'
        '  max ${[for (var k = 0; k < 4; k++) worst(rows, k).toStringAsFixed(2)].join(' / ')}';
    lines
      ..add('columns: none / (a) colour map / (b) Amendment 16 / (c) Amendment 17')
      ..add(summary('in gamut', inside))
      ..add(summary('out of gamut', outside))
      ..add(summary('all', all))
      ..add(
        'full colours, chroma shown / limit: ${edges.entries.map((e) => '${e.key} ${e.value.toStringAsFixed(3)}').join(', ')}',
      );

    // And 300 colours spread through the whole cube.
    final spreadIn = <List<double>>[];
    final spreadOut = <List<double>>[];
    for (var i = 0; i < 300; i++) {
      final rgb = [((i * 37) % 101) / 100, ((i * 61) % 103) / 102, ((i * 83) % 107) / 106];
      final m = mapToGamut(truth, target, rgb, limits);
      final e = [
        errorOf(rgb, rgb),
        errorOf(colourMapSignal(truth, target, rgb, white: white), rgb),
        errorOf(edgeBlended(rgb), rgb),
        errorOf(m.rgb, rgb),
      ];
      (m.reach <= 1 ? spreadIn : spreadOut).add(e);
    }
    lines
      ..add(summary('spread, in gamut', spreadIn))
      ..add(summary('spread, out of gamut', spreadOut));
    debugPrint(lines.join('\n'));

    expect(inside, isNotEmpty);
    expect(avg(inside, 3), lessThanOrEqualTo(avg(inside, 1) + 0.1));
    for (final id in const ['red', 'green', 'blue']) {
      expect(edges[id], greaterThanOrEqualTo(0.95), reason: id);
    }
  });

  test('the Amendment 17 LUT is no less smooth than the first colour map\'s', () {
    const size = 17;
    const last = size - 1;
    final limits = GamutLimits.of(truth, target);
    List<List<double>> lut(List<double> Function(List<double> rgb) node) => [
      for (var b = 0; b < size; b++)
        for (var g = 0; g < size; g++)
          for (var r = 0; r < size; r++) node([r / last, g / last, b / last]),
    ];
    ({double largest, double mean}) steps(List<List<double>> lut) {
      var largest = 0.0;
      var total = 0.0;
      var count = 0;
      for (var b = 0; b < size; b++) {
        for (var g = 0; g < size; g++) {
          for (var r = 0; r < size; r++) {
            final i = r + size * (g + size * b);
            for (final j in [if (r < last) i + 1, if (g < last) i + size, if (b < last) i + size * size]) {
              for (var c = 0; c < 3; c++) {
                final d = (lut[i][c] - lut[j][c]).abs();
                largest = math.max(largest, d);
                total += d;
                count++;
              }
            }
          }
        }
      }
      return (largest: largest, mean: total / count);
    }

    final first = steps(lut((rgb) => colourMapSignal(truth, target, rgb, white: white)));
    final mapped = steps(lut((rgb) => gamutMappedSignal(truth, target, rgb, limits)));
    debugPrint(
      'LUT 17^3 neighbour steps: first colour map largest ${first.largest.toStringAsFixed(3)} '
      'mean ${first.mean.toStringAsFixed(4)}; Amendment 17 largest ${mapped.largest.toStringAsFixed(3)} '
      'mean ${mapped.mean.toStringAsFixed(4)}',
    );
    expect(mapped.largest, lessThanOrEqualTo(first.largest + 0.02));
  });

  group('fewer grid patches (Amendment 18)', () {
    final measuredWhite = readings['grey100']!;
    final grid7 = {
      for (final b in sevenLevels)
        for (final g in sevenLevels)
          for (final r in sevenLevels) [r, g, b]: _byCodes(patches, readings, [r, g, b]),
    };

    ({double avg, double p95, double max, int count}) heldOut(List<List<int>> levels) {
      final map = ColourMap.fromReadingsAt(model, patches, readings, levels)!;
      final errors = <double>[];
      grid7.forEach((codes, measured) {
        if ([for (var c = 0; c < 3; c++) levels[c].contains(codes[c])].every((x) => x)) return;
        final predicted = map.predict([for (final c in codes) c / 255]);
        errors.add(deltaE2000(Lab.fromXyz(predicted, measuredWhite), Lab.fromXyz(measured, measuredWhite)));
      });
      errors.sort();
      return (
        avg: errors.reduce((a, b) => a + b) / errors.length,
        p95: errors[(0.95 * (errors.length - 1)).round()],
        max: errors.last,
        count: errors.length,
      );
    }

    String show(String name, ({double avg, double p95, double max, int count}) r) =>
        '$name: held-out ${r.count}  avg ${r.avg.toStringAsFixed(2)}  95% ${r.p95.toStringAsFixed(2)}  '
        'max ${r.max.toStringAsFixed(2)}';

    test('the 6-level grid predicts the other measured colours closely', () {
      final r = heldOut(const [defaultFineLevels, defaultFineLevels, defaultFineLevels]);
      final five = heldOut(const [
        [0, 85, 128, 213, 255],
        [0, 85, 128, 213, 255],
        [0, 85, 128, 213, 255],
      ]);
      final dropping213 = heldOut(const [
        [0, 43, 85, 128, 170, 255],
        [0, 43, 85, 128, 170, 255],
        [0, 43, 85, 128, 170, 255],
      ]);
      debugPrint(
        [
          show('6^3 0 43 85 128 213 255', r),
          show('5^3 0 85 128 213 255', five),
          show('6^3 0 43 85 128 170 255', dropping213),
        ].join('\n'),
      );
      expect(r.avg, lessThan(0.5));
      expect(r.max, lessThan(2.0));
    });

    test('the level choice on this projector keeps red 213', () {
      final choice = chooseGridLevels(model, patches, readings);
      const names = ['red', 'green', 'blue'];
      debugPrint(
        [
          for (var c = 0; c < 3; c++)
            '${names[c]}: ${choice[c].levels.join(' ')}  (drop costs ${choice[c].costs.entries.map((e) => '${e.key} ${e.value.toStringAsFixed(2)}').join(', ')})',
        ].join('\n'),
      );
      expect(choice[0].levels, contains(213));
      final chosen = heldOut([for (final c in choice) c.levels]);
      debugPrint(show('chosen levels', chosen));
      expect(chosen.avg, lessThan(0.6));
      expect(chosen.max, lessThan(2.5));
    });
  });
}

Xyz _byCodes(List<CalibrationPatch> patches, Map<String, Xyz> readings, List<int> codes) {
  final key = codes.join('/');
  return readings[patches.firstWhere((p) => p.codes.join('/') == key).id]!;
}
