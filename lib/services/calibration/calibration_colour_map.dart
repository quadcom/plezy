/// The colour-map correction (auto-calibration.md Amendment 12).
///
/// Some screens don't mix their three colours simply. The Sony XW5000ES in its
/// BT.2020 colour space maps colours itself: on 2026-12-26 a skin tone that
/// should sit at x 0.421 showed at 0.393 uncorrected, and the 3x3 correction
/// (built from full red, green and blue) drove it to 0.452. So this measures a
/// grid of colours and builds the correction from what the screen really
/// shows for each: for every colour mpv sends, the signal that makes the screen
/// show it, found by searching the measured grid. Colours the screen can't
/// show are brought in smoothly towards grey at the same lightness and hue,
/// instead of being clipped by the screen.
///
/// At the edge of the signal cube the map hands over to the screen's own
/// colours (Amendment 16): the first projector run pulled full green and red
/// well inside what the projector can show, because the reach search stops
/// short of the real limit. So each node is blended by how saturated its
/// signal is, s = (max - min) / max: below 0.75 it is the colour map alone,
/// at 1 (one channel at 0: primaries, secondaries, any full-strength colour)
/// it is the greys-only correction alone, which keeps the grey scale and white
/// point right and leaves the screen's native colour at full strength, and in
/// between a smoothstep blend of the two. Greys (s = 0) are never touched.
library;

import 'dart:math' as math;

import 'calibration_math.dart';
import 'calibration_patches.dart';

class ColourMap {
  ColourMap._(this.n, this._axes, this._grid, this.model);

  /// Grid points per channel.
  final int n;

  /// Per channel: each grid point's signal (0..1) and its linear share by the
  /// model's grey curves, so cells are interpolated in light, not in code.
  final List<({List<double> signal, List<double> light})> _axes;

  /// Measured XYZ, index r + n * (g + n * b).
  final List<Xyz> _grid;

  final DisplayModel model;

  /// From readings keyed by patch id, looked up by codes (grid points that are
  /// also Full patches, such as black or red, were measured once under their
  /// Full id). Null when any grid point is missing.
  static ColourMap? fromReadings(DisplayModel model, List<CalibrationPatch> patches, Map<String, Xyz> readings, int n) {
    if (n < 2) return null;
    final byCodes = <String, Xyz>{
      for (final patch in patches)
        if (readings[patch.id] != null) patch.codes.join('/'): readings[patch.id]!,
    };
    final grid = <Xyz>[];
    for (var b = 0; b < n; b++) {
      for (var g = 0; g < n; g++) {
        for (var r = 0; r < n; r++) {
          final xyz = byCodes['${gridCode(r, n)}/${gridCode(g, n)}/${gridCode(b, n)}'];
          if (xyz == null) return null;
          grid.add(xyz);
        }
      }
    }
    final axes = [
      for (var c = 0; c < 3; c++)
        (
          signal: [for (var i = 0; i < n; i++) gridCode(i, n) / 255],
          light: [for (var i = 0; i < n; i++) model.curves[c].forward(gridCode(i, n) / 255)],
        ),
    ];
    return ColourMap._(n, axes, List.unmodifiable(grid), model);
  }

  /// Cell index and weight along one channel for signal [v].
  (int, double) _locate(int c, double v) {
    final axis = _axes[c];
    final x = v.clamp(0.0, 1.0);
    var i = 0;
    while (i < n - 2 && x > axis.signal[i + 1]) {
      i++;
    }
    final u = model.curves[c].forward(x);
    final u0 = axis.light[i];
    final u1 = axis.light[i + 1];
    final t = u1 - u0 <= 1e-9 ? (x - axis.signal[i]) / (axis.signal[i + 1] - axis.signal[i]) : (u - u0) / (u1 - u0);
    return (i, t.clamp(0.0, 1.0));
  }

  /// What the screen shows for signal [rgb], interpolated from the grid.
  Xyz predict(List<double> rgb) {
    final (ri, rt) = _locate(0, rgb[0]);
    final (gi, gt) = _locate(1, rgb[1]);
    final (bi, bt) = _locate(2, rgb[2]);
    var x = 0.0, y = 0.0, z = 0.0;
    for (var db = 0; db < 2; db++) {
      final wb = db == 0 ? 1 - bt : bt;
      for (var dg = 0; dg < 2; dg++) {
        final wg = dg == 0 ? 1 - gt : gt;
        for (var dr = 0; dr < 2; dr++) {
          final w = (dr == 0 ? 1 - rt : rt) * wg * wb;
          if (w == 0) continue;
          final p = _grid[(ri + dr) + n * ((gi + dg) + n * (bi + db))];
          x += p.x * w;
          y += p.y * w;
          z += p.z * w;
        }
      }
    }
    return Xyz(x, y, z);
  }

  /// The signal (0..1 per channel) whose predicted light is closest to [want],
  /// starting from [start]; with how far off it still is, in ΔE2000 against
  /// [white].
  ({List<double> rgb, double error}) solve(Xyz want, List<double> start, {required Xyz white}) {
    var c = [for (final v in start) v.clamp(0.0, 1.0)];
    final target = Lab.fromXyz(want, white);
    var best = c;
    var bestError = double.infinity;
    for (var iter = 0; iter < 12; iter++) {
      final f = predict(c);
      final err = deltaE2000(Lab.fromXyz(f, white), target);
      if (err < bestError) {
        bestError = err;
        best = c;
      }
      if (err < 0.05) break;
      // Jacobian of XYZ against the signal, by small steps.
      const h = 1e-3;
      final cols = <List<double>>[];
      for (var k = 0; k < 3; k++) {
        final up = [...c];
        final down = [...c];
        up[k] = (up[k] + h).clamp(0.0, 1.0);
        down[k] = (down[k] - h).clamp(0.0, 1.0);
        final span = up[k] - down[k];
        final a = predict(up);
        final b = predict(down);
        cols.add(span <= 0 ? [0, 0, 0] : [(a.x - b.x) / span, (a.y - b.y) / span, (a.z - b.z) / span]);
      }
      final inv = Mat3.columns(cols[0], cols[1], cols[2]).inverse();
      if (inv == null) break;
      final step = inv.apply([want.x - f.x, want.y - f.y, want.z - f.z]);
      // Damped, so a far start can't jump across the cube.
      final size = math.sqrt(step[0] * step[0] + step[1] * step[1] + step[2] * step[2]);
      final k = size > 0.25 ? 0.25 / size : 1.0;
      c = [for (var i = 0; i < 3; i++) (c[i] + step[i] * k).clamp(0.0, 1.0)];
    }
    return (rgb: best, error: bestError);
  }
}

/// Builds the colour-map correction as a .cube LUT. Every node: the colour the
/// target asks for; if the screen can show it, the signal that shows it; if
/// not, the same lightness and hue with its colourfulness compressed into what
/// the screen can show (a soft knee from 85% of the screen's limit). Near the
/// cube's edge this hands over to the screen's native colours; see
/// [edgeBlendedSignal].
String buildColourMapLut(ColourMap map, CalibrationTarget target, {int size = 33, String title = 'Plezy calibration'}) {
  final model = map.model;
  final whiteY = model.maxD65White;
  final white = Xyz.fromxyY(d65x, d65y, whiteY);
  final out = StringBuffer()
    ..writeln('TITLE "$title"')
    ..writeln('# ${target.label}, colour map ${map.n}^3, white ${whiteY.toStringAsFixed(1)} cd/m2')
    ..writeln('LUT_3D_SIZE $size')
    ..writeln('DOMAIN_MIN 0.0 0.0 0.0')
    ..writeln('DOMAIN_MAX 1.0 1.0 1.0');
  final last = size - 1;
  for (var b = 0; b < size; b++) {
    for (var g = 0; g < size; g++) {
      for (var r = 0; r < size; r++) {
        final rgb = [r / last, g / last, b / last];
        final v = edgeBlendedSignal(map, target, rgb, white: white);
        out.writeln('${v[0].toStringAsFixed(6)} ${v[1].toStringAsFixed(6)} ${v[2].toStringAsFixed(6)}');
      }
    }
  }
  return out.toString();
}

/// How much of the screen's native colour a LUT node gets (Amendment 16):
/// smoothstep(0.75, 1.0, s) of the signal's saturation s = (max - min) / max,
/// 0 for black and greys.
double edgeWeight(List<double> rgb) {
  final hi = rgb.reduce(math.max);
  if (hi <= 0) return 0;
  final s = (hi - rgb.reduce(math.min)) / hi;
  final t = ((s - 0.75) / 0.25).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// The LUT node for one colour [rgb] (in the target): the colour map
/// ([colourMapSignal]) blended by [edgeWeight] towards the greys-only
/// correction ([correctSignalGreysOnly]), so full-strength colours keep the
/// screen's whole native saturation. Values 0..1.
List<double> edgeBlendedSignal(ColourMap map, CalibrationTarget target, List<double> rgb, {required Xyz white}) {
  final w = edgeWeight(rgb);
  if (w <= 0) return colourMapSignal(map, target, rgb, white: white);
  final native = correctSignalGreysOnly(map.model, target, rgb, white: white.y);
  if (w >= 1) return [for (final v in native) v.clamp(0.0, 1.0)];
  final mapped = colourMapSignal(map, target, rgb, white: white);
  return [for (var c = 0; c < 3; c++) ((1 - w) * mapped[c] + w * native[c]).clamp(0.0, 1.0)];
}

/// The corrected signal for one colour [rgb] (in the target); see
/// [buildColourMapLut].
List<double> colourMapSignal(ColourMap map, CalibrationTarget target, List<double> rgb, {required Xyz white}) {
  final model = map.model;
  final want = target.expected(rgb, black: model.black, white: white.y);
  final start = correctSignal(model, target, rgb, white: white.y);
  final direct = map.solve(want, start, white: white);
  final lab = Lab.fromXyz(want, white);
  final chroma = math.sqrt(lab.a * lab.a + lab.b * lab.b);
  if (chroma < 1) return direct.rgb;

  // How far out along this hue and lightness the screen reaches, as a share
  // of this colour's chroma (searched up to 3x).
  bool reachable(double s, List<double> from) => map.solve(_scaled(lab, s, white), from, white: white).error < 1.0;
  var lo = 0.0;
  var hi = 3.0;
  final reachesFar = reachable(hi, direct.rgb);
  if (!reachesFar) {
    for (var i = 0; i < 12; i++) {
      final mid = (lo + hi) / 2;
      if (reachable(mid, direct.rgb)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
  } else {
    lo = hi;
  }
  final limit = chroma * lo; // the screen's chroma limit here
  const knee = 0.85;
  if (limit <= 0) return map.solve(_scaled(lab, 0, white), direct.rgb, white: white).rgb;
  if (chroma <= knee * limit) return direct.rgb;
  final over = chroma - knee * limit;
  final room = (1 - knee) * limit;
  final mapped = knee * limit + room * _tanh(over / room);
  return map.solve(_scaled(lab, mapped / chroma, white), direct.rgb, white: white).rgb;
}

double _tanh(double x) {
  final e = math.exp(2 * x);
  return (e - 1) / (e + 1);
}

/// [lab] with its chroma scaled by [s], back as XYZ against [white].
Xyz _scaled(Lab lab, double s, Xyz white) => Lab(lab.l, lab.a * s, lab.b * s).toXyz(white);
