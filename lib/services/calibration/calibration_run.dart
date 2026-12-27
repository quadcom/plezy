/// Runs a calibration (PLAN_SHA_95): the aim check, the patch readings, and the
/// numbers for the report. The screen shows each patch through [PatchDisplay]
/// (mpv in the app; a fake in tests) and the meter reads it.
library;

import 'dart:async';
import 'dart:math' as math;

import 'calibration_math.dart';
import 'calibration_meter.dart';
import 'calibration_patches.dart';

/// Shows a patch on the screen and completes once it's really there.
abstract class PatchDisplay {
  Future<void> show(CalibrationPatch patch, double windowPercent);
}

/// How long the projector took to settle after a picture-mode change.
class SettleResult {
  const SettleResult({required this.elapsed, required this.settled, required this.luminance});

  final Duration elapsed;

  /// False when it was still changing at the time limit (measured anyway).
  final bool settled;
  final double luminance;
}

class CalibrationCancelled implements Exception {
  const CalibrationCancelled();
}

class AimResult {
  final int windowPercent;
  final double whiteLuminance;
  final bool steady;
  final bool tooDim;

  const AimResult({
    required this.windowPercent,
    required this.whiteLuminance,
    required this.steady,
    required this.tooDim,
  });

  bool get passed => steady && !tooDim;
}

class CalibrationProgress {
  final int index;
  final int count;
  final CalibrationPatch patch;
  final Xyz? lastReading;
  final Duration? timeLeft;

  const CalibrationProgress({
    required this.index,
    required this.count,
    required this.patch,
    this.lastReading,
    this.timeLeft,
  });
}

/// Picks the window: the smallest size whose white reads within 3% of the
/// largest reading, so the patch fills the meter's view.
int pickWindow(Map<int, double> whiteBySize) {
  if (whiteBySize.isEmpty) return 25;
  final top = whiteBySize.values.reduce(math.max);
  final sizes = whiteBySize.keys.toList()..sort();
  for (final size in sizes) {
    if (whiteBySize[size]! >= top * 0.97) return size;
  }
  return sizes.last;
}

/// True when the readings agree within [tolerance] of their mean.
bool readingsSteady(List<double> values, {double tolerance = 0.03}) {
  if (values.length < 2) return true;
  final mean = values.reduce((a, b) => a + b) / values.length;
  if (mean <= 0) return false;
  final spread = values.reduce(math.max) - values.reduce(math.min);
  return spread / mean <= tolerance;
}

/// Whether two readings of the same patch agree (plan 95 Amendment 5): Y within
/// 2% (or 0.05 cd/m² on dark patches), and on patches brighter than 1 cd/m²
/// the chromaticity within 0.003 in x and y.
bool readingsAgree(Xyz a, Xyz b) {
  final mean = (a.y + b.y) / 2;
  if ((a.y - b.y).abs() > math.max(mean * 0.02, 0.05)) return false;
  if (mean < 1) return true;
  return (a.cx - b.cx).abs() <= 0.003 && (a.cy - b.cy).abs() <= 0.003;
}

/// The reading to keep from [reads]: the mean of the last two when they agree,
/// otherwise the median by luminance.
Xyz settledReading(List<Xyz> reads) {
  if (reads.length == 1) return reads.single;
  final last = reads[reads.length - 1];
  final previous = reads[reads.length - 2];
  if (readingsAgree(previous, last)) return (previous + last).scale(0.5);
  final sorted = [...reads]..sort((a, b) => a.y.compareTo(b.y));
  return sorted[sorted.length ~/ 2];
}

class CalibrationRunner {
  CalibrationRunner({
    required this.meter,
    required this.display,
    this.settle = const Duration(milliseconds: 1200),
    this.maxReads = 3,
    this.singleReadGrid = false,
    this.log,
  });

  /// The wait before reading a new patch: [settle] by default; projectors with
  /// dimming off show a new picture quickly (Amendment 13), and the agree check
  /// re-reads a patch that wasn't steady. 1 s, not 0.5 s (Amendment 14): grid
  /// patches are read once, so nothing would catch a reading that started
  /// while the projector was still changing.
  static const projectorSettle = Duration(seconds: 1);

  /// Colour-map grid patches are read once (Amendment 13): their two readings
  /// agreed to ~0.1% on the theater run and the map smooths across neighbours;
  /// greys, primaries, checker colours and the verify pass keep two.
  final bool singleReadGrid;

  final CalibrationMeter meter;
  final PatchDisplay display;
  final Duration settle;

  /// Each patch is read until two readings agree, at most this many times.
  final int maxReads;

  /// Every single reading, for the log (patch id, codes, the reading).
  final void Function(String message)? log;

  bool _cancelled = false;

  /// The correction the screen is using, for the simulated meter (a real
  /// screen gets it from mpv's target-lut).
  List<double> Function(List<double> signal)? appliedCorrection;

  void cancel() => _cancelled = true;

  bool get cancelled => _cancelled;

  void _check() {
    if (_cancelled) throw const CalibrationCancelled();
  }

  Future<Xyz> _measure(CalibrationPatch patch, double window) async {
    _check();
    await display.show(patch, window);
    final signal = appliedCorrection?.call(patch.rgb) ?? patch.rgb;
    meter.onPatch(signal, window);
    await Future<void>.delayed(settle);
    final reads = <Xyz>[];
    final limit = singleReadGrid && patch.kind == PatchKind.grid ? 1 : maxReads;
    for (var i = 0; i < limit; i++) {
      _check();
      final xyz = await meter.read();
      reads.add(xyz);
      log?.call(
        'Calibration read ${patch.id} ${patch.codes.join('/')} window ${window.round()}% #${i + 1}: '
        'Y ${xyz.y.toStringAsFixed(4)} x ${xyz.cx.toStringAsFixed(4)} y ${xyz.cy.toStringAsFixed(4)}',
      );
      if (reads.length >= 2 && readingsAgree(reads[reads.length - 2], xyz)) break;
    }
    _check();
    final kept = settledReading(reads);
    if (reads.length >= 2 && !readingsAgree(reads[reads.length - 2], reads.last)) {
      log?.call('Calibration read ${patch.id}: readings never agreed, kept the median');
    }
    return kept;
  }

  /// After a projector picture-mode change (PLAN_SHA_105): shows a white
  /// patch and reads it every [interval] until [steadyReads] readings in a row
  /// sit within [tolerance] of their mean, or [maxWait] passes. The projector
  /// can't say when it has settled, so the meter decides.
  Future<SettleResult> waitUntilSteady(
    double window, {
    Duration interval = const Duration(seconds: 3),
    int steadyReads = 3,
    double tolerance = 0.01,
    Duration maxWait = const Duration(seconds: 120),
    DateTime Function() clock = DateTime.now,
  }) async {
    final white = PatchSet.quick.patches.first;
    _check();
    await display.show(white, window);
    meter.onPatch(white.rgb, window);
    final started = clock();
    final ys = <double>[];
    while (true) {
      _check();
      final xyz = await meter.read();
      ys.add(xyz.y);
      final elapsed = clock().difference(started);
      log?.call('Calibration settle read #${ys.length} after ${elapsed.inSeconds} s: Y ${xyz.y.toStringAsFixed(3)}');
      if (ys.length >= steadyReads) {
        final last = ys.sublist(ys.length - steadyReads);
        final mean = last.reduce((a, b) => a + b) / last.length;
        if (mean > 0 && last.every((y) => (y - mean).abs() <= mean * tolerance)) {
          return SettleResult(elapsed: elapsed, settled: true, luminance: mean);
        }
      }
      if (elapsed >= maxWait) return SettleResult(elapsed: elapsed, settled: false, luminance: xyz.y);
      await Future<void>.delayed(interval);
    }
  }

  Future<AimResult> aimCheck({void Function(int windowPercent, double luminance)? onReading}) async {
    final white = PatchSet.quick.patches.first;
    final bySize = <int, double>{};
    for (final size in aimWindowSizes) {
      final xyz = await _measure(white, size.toDouble());
      bySize[size] = xyz.y;
      onReading?.call(size, xyz.y);
    }
    final chosen = pickWindow(bySize);
    final repeats = <double>[];
    for (var i = 0; i < 3; i++) {
      final xyz = await _measure(white, chosen.toDouble());
      repeats.add(xyz.y);
      onReading?.call(chosen, xyz.y);
    }
    final mean = repeats.reduce((a, b) => a + b) / repeats.length;
    return AimResult(windowPercent: chosen, whiteLuminance: mean, steady: readingsSteady(repeats), tooDim: mean < 1);
  }

  /// Reads every patch in turn, keyed by patch id.
  ///
  /// A run read in parts (the fine colour map reads its grid after choosing
  /// the levels) passes [done], the patches already read, and [total], the
  /// whole run's count, so the progress counts through the whole run.
  Future<Map<String, Xyz>> measure(
    List<CalibrationPatch> patches,
    double window, {
    void Function(CalibrationProgress progress)? onProgress,
    int done = 0,
    int? total,
  }) async {
    final out = <String, Xyz>{};
    final started = DateTime.now();
    final count = math.max(total ?? 0, done + patches.length);
    Xyz? last;
    for (var i = 0; i < patches.length; i++) {
      Duration? left;
      if (i > 0) {
        final perPatch = DateTime.now().difference(started) ~/ i;
        left = perPatch * (count - done - i);
      }
      onProgress?.call(
        CalibrationProgress(index: done + i, count: count, patch: patches[i], lastReading: last, timeLeft: left),
      );
      last = await _measure(patches[i], window);
      out[patches[i].id] = last;
    }
    return out;
  }
}

/// One grey step in the report.
class GreyResult {
  final int percent;
  final double deltaE;
  final double? gamma;
  final double luminance;

  const GreyResult({required this.percent, required this.deltaE, required this.gamma, required this.luminance});
}

/// The numbers the result screen shows for one run.
class CalibrationReport {
  final double white;
  final double black;
  final List<GreyResult> greys;
  final List<double> colourErrors;

  const CalibrationReport({required this.white, required this.black, required this.greys, required this.colourErrors});

  double get contrast => black <= 0 ? double.infinity : white / black;

  double get averageGreyError => _mean([for (final g in greys) g.deltaE]);

  double get averageColourError => _mean(colourErrors);

  double get maxError => [...greys.map((g) => g.deltaE), ...colourErrors, 0.0].reduce(math.max);

  /// The ΔE of the grey at [percent], if measured.
  double? greyAt(int percent) {
    for (final g in greys) {
      if (g.percent == percent) return g.deltaE;
    }
    return null;
  }

  static double _mean(List<double> values) => values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;

  /// ΔE against the target, with this run's own white and black, as a
  /// calibration report usually does.
  static CalibrationReport? evaluate(
    List<CalibrationPatch> patches,
    Map<String, Xyz> readings,
    CalibrationTarget target,
  ) {
    final white = readings['grey100'];
    final black = readings['grey0'];
    if (white == null || black == null || white.y <= black.y) return null;
    final refWhite = Xyz.fromxyY(d65x, d65y, white.y);
    double error(CalibrationPatch patch, Xyz measured) {
      final want = target.expected(patch.rgb, black: black, white: white.y);
      return deltaE2000(Lab.fromXyz(want, refWhite), Lab.fromXyz(measured, refWhite));
    }

    final greys = <GreyResult>[];
    final colours = <double>[];
    for (final patch in patches) {
      final measured = readings[patch.id];
      if (measured == null) continue;
      if (patch.kind == PatchKind.grey) {
        greys.add(
          GreyResult(
            percent: patch.level,
            deltaE: error(patch, measured),
            gamma: pointGamma(patch.rgb[0], measured.y, white: white.y, black: black.y),
            luminance: measured.y,
          ),
        );
      } else if (patch.isColour) {
        colours.add(error(patch, measured));
      }
    }
    greys.sort((a, b) => a.percent.compareTo(b.percent));
    return CalibrationReport(white: white.y, black: black.y, greys: greys, colourErrors: colours);
  }
}

/// Builds the screen model from a run's readings (quick or full set).
DisplayModel? fitDisplay(List<CalibrationPatch> patches, Map<String, Xyz> readings) {
  final black = readings['grey0'];
  final red = readings['red'];
  final green = readings['green'];
  final blue = readings['blue'];
  if (black == null || red == null || green == null || blue == null) return null;
  Map<double, Xyz> pick(PatchKind kind) => {
    for (final patch in patches)
      if (patch.kind == kind && readings[patch.id] != null) patch.rgb.reduce(math.max): readings[patch.id]!,
  };
  return DisplayModel.fit(
    black: black,
    red: red,
    green: green,
    blue: blue,
    white: readings['grey100'],
    greys: pick(PatchKind.grey),
    redRamp: pick(PatchKind.redRamp),
    greenRamp: pick(PatchKind.greenRamp),
    blueRamp: pick(PatchKind.blueRamp),
  );
}
