/// The colour-map correction (auto-calibration.md Amendment 12).
///
/// Some screens don't mix their three colours simply. The Sony XW5000ES in its
/// BT.2020 colour space maps colours itself: on 2026-12-26 a skin tone that
/// should sit at x 0.421 showed at 0.393 uncorrected, and the 3x3 correction
/// (built from full red, green and blue) drove it to 0.452. So this measures a
/// grid of colours and builds the correction from what the screen really
/// shows for each: for every colour mpv sends, the signal that makes the screen
/// show it, found by searching the measured grid.
///
/// Colours the screen can't show (Amendment 17): the measured grid's outer
/// faces give the screen's real limit ([GamutBoundary]). A colour beyond it
/// keeps its hue and moves along the line towards a grey anchor
/// ([colourAnchor]): for the most colourful colours, the grey on the line
/// through the target's and the screen's cusps (their most colourful points
/// at that hue), for the less colourful ones their own lightness. A soft knee
/// from 85% of the way to the limit lands the target's own limit exactly on
/// the screen's. Full-strength colours therefore reach the
/// screen's full strength, and the signal there is read straight off the face.
/// Colours inside the limit are solved exactly, as before.
///
/// The grid's levels need not be evenly spaced (Amendment 18): the fine set
/// keeps 213 and drops 170, where the Sony stops getting brighter in red.
library;

import 'dart:math' as math;

import 'calibration_gamut.dart';
import 'calibration_math.dart';
import 'calibration_patches.dart';

class ColourMap {
  ColourMap._(this.levels, this._axes, this._grid, this.model);

  /// The grid's 8-bit codes per channel (red, green, blue), rising, from 0
  /// to 255.
  final List<List<int>> levels;

  /// Per channel: each grid point's signal (0..1) and its linear share by the
  /// model's grey curves, so cells are interpolated in light, not in code.
  final List<({List<double> signal, List<double> light})> _axes;

  /// Measured XYZ, index r + nr * (g + ng * b).
  final List<Xyz> _grid;

  final DisplayModel model;

  /// The grid's size, such as "6x6x6".
  String get label => levels.map((l) => l.length).join('x');

  /// From readings keyed by patch id, for an evenly spaced grid of [n] points
  /// per channel.
  static ColourMap? fromReadings(DisplayModel model, List<CalibrationPatch> patches, Map<String, Xyz> readings, int n) {
    if (n < 2) return null;
    final codes = uniformGridLevels(n);
    return fromReadingsAt(model, patches, readings, [codes, codes, codes]);
  }

  /// From readings keyed by patch id, for the grid with [levels] codes per
  /// channel, looked up by codes (grid points that are also Full patches, such
  /// as black or red, were measured once under their Full id). Null when any
  /// grid point is missing.
  static ColourMap? fromReadingsAt(
    DisplayModel model,
    List<CalibrationPatch> patches,
    Map<String, Xyz> readings,
    List<List<int>> levels,
  ) {
    if (levels.length != 3 || levels.any((l) => l.length < 2 || l.first != 0 || l.last != 255)) return null;
    final byCodes = <String, Xyz>{
      for (final patch in patches)
        if (readings[patch.id] != null) patch.codes.join('/'): readings[patch.id]!,
    };
    final grid = <Xyz>[];
    for (final b in levels[2]) {
      for (final g in levels[1]) {
        for (final r in levels[0]) {
          final xyz = byCodes['$r/$g/$b'];
          if (xyz == null) return null;
          grid.add(xyz);
        }
      }
    }
    final axes = [
      for (var c = 0; c < 3; c++)
        (
          signal: [for (final code in levels[c]) code / 255],
          light: [for (final code in levels[c]) model.curves[c].forward(code / 255)],
        ),
    ];
    return ColourMap._(
      List.unmodifiable([for (final l in levels) List<int>.unmodifiable(l)]),
      axes,
      List.unmodifiable(grid),
      model,
    );
  }

  /// Cell index and weight along one channel for signal [v].
  (int, double) _locate(int c, double v) {
    final axis = _axes[c];
    final n = axis.signal.length;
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
    final nr = _axes[0].signal.length;
    final ng = _axes[1].signal.length;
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
          final p = _grid[(ri + dr) + nr * ((gi + dg) + ng * (bi + db))];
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

/// The white every colour-map LUT is built against: D65 at the brightest
/// level the screen can make it.
Xyz colourMapWhite(DisplayModel model) => Xyz.fromxyY(d65x, d65y, model.maxD65White);

/// The two limits a colour is mapped between (Amendment 17): what the screen
/// shows ([screen], from the measured grid) and what the target asks for
/// ([source], the target's own colour cube), both in Lab against [white].
class GamutLimits {
  final GamutBoundary screen;
  final GamutBoundary source;
  final Xyz white;

  GamutLimits._(this.screen, this.source, this.white);

  factory GamutLimits.of(ColourMap map, CalibrationTarget target, {Xyz? white}) {
    final w = white ?? colourMapWhite(map.model);
    return GamutLimits._(
      GamutBoundary.of(map.predict, w),
      GamutBoundary.of((rgb) => target.expected(rgb, black: map.model.black, white: w.y), w),
      w,
    );
  }
}

/// How one colour was mapped (Amendment 17): the signal, and for colours with
/// any colour, where the line through them met the screen's limit ([boundary])
/// and how far along it they were ([reach]: 1 = on the limit) before the knee.
typedef GamutMapping = ({List<double> rgb, BoundaryPoint? boundary, double reach});

/// Builds the colour-map correction as a .cube LUT: every node through
/// [gamutMappedSignal].
String buildColourMapLut(ColourMap map, CalibrationTarget target, {int size = 33, String title = 'Plezy calibration'}) {
  final limits = GamutLimits.of(map, target);
  final out = StringBuffer()
    ..writeln('TITLE "$title"')
    ..writeln('# ${target.label}, colour map ${map.label}, white ${limits.white.y.toStringAsFixed(1)} cd/m2')
    ..writeln('LUT_3D_SIZE $size')
    ..writeln('DOMAIN_MIN 0.0 0.0 0.0')
    ..writeln('DOMAIN_MAX 1.0 1.0 1.0');
  final last = size - 1;
  for (var b = 0; b < size; b++) {
    for (var g = 0; g < size; g++) {
      for (var r = 0; r < size; r++) {
        final v = gamutMappedSignal(map, target, [r / last, g / last, b / last], limits);
        out.writeln('${v[0].toStringAsFixed(6)} ${v[1].toStringAsFixed(6)} ${v[2].toStringAsFixed(6)}');
      }
    }
  }
  return out.toString();
}

/// The corrected signal for one colour [rgb] (in the target), values 0..1;
/// see [mapToGamut].
List<double> gamutMappedSignal(ColourMap map, CalibrationTarget target, List<double> rgb, GamutLimits limits) =>
    mapToGamut(map, target, rgb, limits).rgb;

/// One LUT node (Amendment 17). Inside the screen's limit: the signal that
/// shows the target colour exactly. Beyond 85% of the way to the limit, when
/// the target reaches further than the screen along that line: the same hue,
/// moved towards the grey anchor ([colourAnchor]) by [gamutKnee], so the
/// target's own limit ends on the screen's, where the signal comes straight
/// from the measured face.
GamutMapping mapToGamut(ColourMap map, CalibrationTarget target, List<double> rgb, GamutLimits limits) {
  final model = map.model;
  final white = limits.white;
  final want = target.expected(rgb, black: model.black, white: white.y);
  final start = correctSignal(model, target, rgb, white: white.y);
  final direct = map.solve(want, start, white: white);
  final lab = Lab.fromXyz(want, white);
  final chroma = math.sqrt(lab.a * lab.a + lab.b * lab.b);
  if (chroma < 1) return (rgb: direct.rgb, boundary: null, reach: 0);

  final hue = math.atan2(lab.b, lab.a);
  final slice = limits.screen.slice(hue);
  final cusp = slice.cusp;
  if (cusp == null) return (rgb: direct.rgb, boundary: null, reach: 0);
  final sourceSlice = limits.source.slice(hue);
  final anchor = colourAnchor(lab.l, chroma, cusp, sourceSlice.cusp);
  // The line from the anchor (a grey) through the colour, which sits at 1
  // along it.
  final dl = lab.l - anchor;
  final hit = slice.farthestHit(anchor, dl, chroma);
  if (hit == null) return (rgb: direct.rgb, boundary: null, reach: 0);
  final reach = 1 / hit.t;
  final sourceHit = sourceSlice.farthestHit(anchor, dl, chroma);
  // The target's own limit on the same line, in the same units as reach.
  final limit = math.max(reach, sourceHit == null ? reach : sourceHit.t / hit.t);
  final mapped = gamutKnee(reach, limit);
  if (mapped == reach) return (rgb: direct.rgb, boundary: hit.point, reach: reach);
  if (mapped >= 1 - 1e-9) {
    return (rgb: [for (final v in hit.point.rgb) v.clamp(0.0, 1.0)], boundary: hit.point, reach: reach);
  }
  final k = mapped / reach;
  final c = chroma * k;
  final goal = Lab(anchor + dl * k, c * math.cos(hue), c * math.sin(hue)).toXyz(white);
  return (rgb: map.solve(goal, hit.point.rgb, white: white).rgb, boundary: hit.point, reach: reach);
}

/// The grey one colour (lightness [l], chroma [chroma]) is moved towards:
/// for the target's most colourful colours the cusps' anchor
/// ([anchorLightness]), easing to the colour's own lightness for less
/// colourful ones, by (chroma / the target cusp's chroma)^4. ΔE2000 weighs a
/// change of lightness far more than a loss of chroma at high chroma, so
/// colours just beyond the limit keep their lightness; on the 2026-12-26 Sony
/// readings this cut the out-of-reach colours' average by about 0.8 ΔE.
double colourAnchor(double l, double chroma, BoundaryPoint screen, BoundaryPoint? source) {
  final cuspAnchor = anchorLightness(screen, source);
  final share = source == null || source.c <= 0 ? 1.0 : math.min(1.0, chroma / source.c);
  return l + (cuspAnchor - l) * math.pow(share, 4);
}

/// The grey a hue's colours are moved towards (Amendment 17): where the line
/// through the target's cusp ([source]) and the screen's ([screen]) meets the
/// grey axis, so the target's most colourful colour at that hue (a primary or
/// secondary at full) lands on the screen's most colourful one, at full
/// strength. Kept within 25 of the screen cusp's lightness, and eased back to
/// that lightness (the plain cusp anchor) as the target's cusp comes within
/// 10% of the screen's chroma.
///
/// The plain anchor alone failed the Sony's yellow: its limit above the cusp
/// is nearly flat, so a line from a grey at the cusp's lightness up through
/// BT.2020 yellow left the limit at chroma 36 of the cusp's 116 (ΔE 20.8),
/// where the line through both cusps meets it at the cusp.
double anchorLightness(BoundaryPoint screen, BoundaryPoint? source) {
  if (source == null || source.c <= screen.c) return screen.l;
  final through = screen.l - (source.l - screen.l) * screen.c / (source.c - screen.c);
  final kept = through.clamp(math.max(1.0, screen.l - 25), math.min(99.0, screen.l + 25));
  final t = ((source.c / screen.c - 1) / 0.1).clamp(0.0, 1.0);
  final w = t * t * (3 - 2 * t);
  return screen.l + (kept - screen.l) * w;
}

/// The first colour map's node (Amendment 12, as built for the 2026-12-26
/// run): out-of-reach colours keep the target's lightness and hue, and their
/// chroma is compressed from 85% of a searched reach. Kept as the reference
/// the offline proof compares [mapToGamut] against.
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

/// The six grid levels the run picked for one channel (Amendment 18 item 2),
/// the one it dropped, and the ΔE2000 each middle level's removal would cost.
typedef LevelChoice = ({List<int> levels, int dropped, Map<int, double> costs});

/// Picks six of the seven [codes] for one channel from that channel's ramp
/// ([ramp]: the reading at each code, black first, full last): for each middle
/// code, how far off it would be if interpolated in light ([curve], as the
/// colour map does) from its neighbours, in ΔE2000 against [white]. Drops
/// [preferred] (170) when that costs under 1 ΔE or within 0.5 of the cheapest,
/// so ordinary screens get the default levels; otherwise the cheapest. A
/// screen that stops getting brighter near the top, like the Sony at red 213,
/// keeps that level.
LevelChoice chooseChannelLevels(List<int> codes, List<Xyz> ramp, ChannelCurve curve, Xyz white, {int preferred = 170}) {
  final costs = <int, double>{};
  for (var k = 1; k < codes.length - 1; k++) {
    final u0 = curve.forward(codes[k - 1] / 255);
    final u1 = curve.forward(codes[k + 1] / 255);
    final u = curve.forward(codes[k] / 255);
    final t = u1 - u0 <= 1e-9 ? (codes[k] - codes[k - 1]) / (codes[k + 1] - codes[k - 1]) : (u - u0) / (u1 - u0);
    final guess = ramp[k - 1].scale(1 - t) + ramp[k + 1].scale(t);
    costs[codes[k]] = deltaE2000(Lab.fromXyz(guess, white), Lab.fromXyz(ramp[k], white));
  }
  final cheapest = costs.entries.reduce((a, b) => b.value < a.value ? b : a);
  final preferredCost = costs[preferred];
  final dropped = preferredCost != null && preferredCost <= math.max(1.0, cheapest.value + 0.5)
      ? preferred
      : cheapest.key;
  return (
    levels: [
      for (final c in codes)
        if (c != dropped) c,
    ],
    dropped: dropped,
    costs: costs,
  );
}

/// The fine set's grid levels per channel (red, green, blue) from a first
/// pass that read each primary alone at [sevenLevels] (Amendment 18 item 2).
/// A channel with a reading missing gets [defaultFineLevels].
List<LevelChoice> chooseGridLevels(DisplayModel model, List<CalibrationPatch> patches, Map<String, Xyz> readings) {
  final byCodes = <String, Xyz>{
    for (final patch in patches)
      if (readings[patch.id] != null) patch.codes.join('/'): readings[patch.id]!,
  };
  final white = byCodes['255/255/255'];
  return [
    for (var c = 0; c < 3; c++)
      () {
        String key(int code) => [for (var k = 0; k < 3; k++) k == c ? code : 0].join('/');
        final ramp = [for (final code in sevenLevels) byCodes[key(code)]];
        if (white == null || ramp.any((r) => r == null)) {
          return (levels: defaultFineLevels, dropped: 170, costs: const <int, double>{});
        }
        return chooseChannelLevels(sevenLevels, [for (final r in ramp) r!], model.curves[c], white);
      }(),
  ];
}
