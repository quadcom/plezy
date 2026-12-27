/// The screen's colour limit, from its measured colours
/// (auto-calibration.md Amendment 17).
///
/// The outer surface of the signal cube (its six faces: one channel at 0 or at
/// full) is where a screen shows its most colourful light. Sampling each face
/// and turning what the screen shows there into Lab gives the screen's real
/// limit. For one hue, cutting that surface gives the boundary in lightness
/// and chroma: from black, out to the cusp (the most colourful point) and back
/// to white. Every boundary point carries the signal that shows it, read
/// straight off the face, so a colour mapped onto the boundary gets a signal
/// with a channel at 0 or full: the screen's full strength, with no solver
/// stopping short.
library;

import 'dart:math' as math;

import 'calibration_math.dart';

/// One point of a hue's boundary: lightness, chroma and the signal (0..1 per
/// channel) that shows it.
class BoundaryPoint {
  final double l;
  final double c;
  final List<double> rgb;

  const BoundaryPoint(this.l, this.c, this.rgb);

  /// The point [s] (0..1) of the way from this one to [o].
  BoundaryPoint lerp(BoundaryPoint o, double s) => BoundaryPoint(l + (o.l - l) * s, c + (o.c - c) * s, [
    for (var k = 0; k < 3; k++) rgb[k] + (o.rgb[k] - rgb[k]) * s,
  ]);
}

/// Where a ray met the boundary: [t] along the ray's direction vector (1 =
/// the direction's own length) and the point there.
typedef BoundaryHit = ({double t, BoundaryPoint point});

/// The boundary at one hue, as short straight pieces in (lightness, chroma).
class HueSlice {
  final List<(BoundaryPoint, BoundaryPoint)> segments;

  const HueSlice(this.segments);

  /// The most colourful point, or null for an empty slice.
  BoundaryPoint? get cusp {
    BoundaryPoint? best;
    for (final (p, q) in segments) {
      for (final point in [p, q]) {
        if (best == null || point.c > best.c) best = point;
      }
    }
    return best;
  }

  /// The farthest place the ray from (lightness [l0], chroma 0) along
  /// ([dl], [dc]) leaves the boundary, or null when it never meets it. The
  /// farthest, so a fold in the measured surface inside the gamut can't cut a
  /// colour short.
  BoundaryHit? farthestHit(double l0, double dl, double dc) {
    BoundaryHit? best;
    for (final (p, q) in segments) {
      final el = q.l - p.l;
      final ec = q.c - p.c;
      final denom = dl * ec - dc * el;
      if (denom.abs() < 1e-12) continue;
      final wl = p.l - l0;
      final wc = p.c;
      final t = (wl * ec - wc * el) / denom;
      final s = (wl * dc - wc * dl) / denom;
      if (t <= 1e-9 || s < -1e-9 || s > 1 + 1e-9) continue;
      if (best == null || t > best.t) best = (t: t, point: p.lerp(q, s.clamp(0.0, 1.0)));
    }
    return best;
  }
}

class _FacePoint {
  final double l;
  final double a;
  final double b;
  final double c;
  final double hue;
  final List<double> rgb;

  _FacePoint(this.l, this.a, this.b, this.rgb) : c = math.sqrt(a * a + b * b), hue = math.atan2(b, a);
}

/// The outer surface of what a screen (or a target) shows, ready to be cut
/// at any hue.
class GamutBoundary {
  GamutBoundary._(this._points, this._triangles, this._buckets, this._always);

  final List<_FacePoint> _points;
  final List<List<int>> _triangles;

  /// Triangles by the whole degrees of hue they cover, so a slice only cuts
  /// the few that can cross it.
  final List<List<int>> _buckets;

  /// Triangles around the grey axis (black and white corners), cut at every hue.
  final List<int> _always;

  static const int _bucketCount = 360;

  /// From [show] (the light for a signal), with each face sampled on a
  /// [steps] x [steps] grid of cells, in Lab against [white].
  factory GamutBoundary.of(Xyz Function(List<double> rgb) show, Xyz white, {int steps = 32}) {
    final points = <_FacePoint>[];
    final triangles = <List<int>>[];
    for (var fixed = 0; fixed < 3; fixed++) {
      final i = (fixed + 1) % 3;
      final j = (fixed + 2) % 3;
      for (final v in const [0.0, 1.0]) {
        final base = points.length;
        for (var y = 0; y <= steps; y++) {
          for (var x = 0; x <= steps; x++) {
            final rgb = List<double>.filled(3, 0);
            rgb[fixed] = v;
            rgb[i] = x / steps;
            rgb[j] = y / steps;
            final lab = Lab.fromXyz(show(rgb), white);
            points.add(_FacePoint(lab.l, lab.a, lab.b, rgb));
          }
        }
        int at(int x, int y) => base + x + (steps + 1) * y;
        for (var y = 0; y < steps; y++) {
          for (var x = 0; x < steps; x++) {
            triangles
              ..add([at(x, y), at(x + 1, y), at(x + 1, y + 1)])
              ..add([at(x, y), at(x + 1, y + 1), at(x, y + 1)]);
          }
        }
      }
    }
    final buckets = List.generate(_bucketCount, (_) => <int>[]);
    final always = <int>[];
    for (var k = 0; k < triangles.length; k++) {
      final range = _hueRange([for (final p in triangles[k]) points[p]]);
      if (range == null) {
        always.add(k);
        continue;
      }
      final first = (range.$1 * _bucketCount / (2 * math.pi)).floor();
      final last = (range.$2 * _bucketCount / (2 * math.pi)).floor();
      for (var bucket = first; bucket <= last; bucket++) {
        buckets[bucket % _bucketCount].add(k);
      }
    }
    return GamutBoundary._(points, triangles, buckets, always);
  }

  /// The hue range (radians, start in 0..2π, end >= start) a triangle covers;
  /// null when it touches the grey axis or spans too much to say.
  static (double, double)? _hueRange(List<_FacePoint> corners) {
    if (corners.any((p) => p.c < 0.5)) return null;
    final h0 = corners[0].hue;
    var lo = 0.0;
    var hi = 0.0;
    for (final p in corners.skip(1)) {
      final d = _wrap(p.hue - h0);
      lo = math.min(lo, d);
      hi = math.max(hi, d);
    }
    if (hi - lo > math.pi / 3) return null;
    var start = h0 + lo;
    while (start < 0) {
      start += 2 * math.pi;
    }
    return (start, start + hi - lo);
  }

  /// The boundary at [hue] (radians, as atan2(b, a)).
  HueSlice slice(double hue) {
    final cosH = math.cos(hue);
    final sinH = math.sin(hue);
    var bucket = (_wrapPositive(hue) * _bucketCount / (2 * math.pi)).floor();
    if (bucket >= _bucketCount) bucket = 0;
    final segments = <(BoundaryPoint, BoundaryPoint)>[];
    for (final k in [..._buckets[bucket], ..._always]) {
      final segment = _cut(_triangles[k], cosH, sinH);
      if (segment != null) segments.add(segment);
    }
    return HueSlice(segments);
  }

  /// Where triangle [tri] crosses the half-plane of hue (cos, sin), clipped to
  /// chroma >= 0; null when it doesn't.
  (BoundaryPoint, BoundaryPoint)? _cut(List<int> tri, double cosH, double sinH) {
    // Signed distance from the hue's plane; exactly 0 counts as just above,
    // so a corner on the plane is met once.
    double side(_FacePoint p) {
      final d = -p.a * sinH + p.b * cosH;
      return d == 0 ? 1e-12 : d;
    }

    final corners = [for (final i in tri) _points[i]];
    final d = [for (final p in corners) side(p)];
    final crossings = <({double l, double p, List<double> rgb})>[];
    for (var e = 0; e < 3; e++) {
      final i = e;
      final j = (e + 1) % 3;
      if ((d[i] > 0) == (d[j] > 0)) continue;
      final s = d[i] / (d[i] - d[j]);
      final a = corners[i];
      final b = corners[j];
      double mix(double u, double v) => u + (v - u) * s;
      crossings.add((
        l: mix(a.l, b.l),
        p: mix(a.a * cosH + a.b * sinH, b.a * cosH + b.b * sinH),
        rgb: [for (var k = 0; k < 3; k++) mix(a.rgb[k], b.rgb[k])],
      ));
    }
    if (crossings.length != 2) return null;
    var (u, v) = (crossings[0], crossings[1]);
    if (u.p < 0 && v.p < 0) return null;
    BoundaryPoint point(({double l, double p, List<double> rgb}) x) => BoundaryPoint(x.l, math.max(0, x.p), x.rgb);
    if (u.p < 0 || v.p < 0) {
      // Clip at the grey axis.
      if (u.p < 0) (u, v) = (v, u);
      final s = u.p / (u.p - v.p);
      return (point(u), point(u).lerp(point(v), s));
    }
    return (point(u), point(v));
  }
}

double _wrap(double a) {
  var x = a;
  while (x > math.pi) {
    x -= 2 * math.pi;
  }
  while (x <= -math.pi) {
    x += 2 * math.pi;
  }
  return x;
}

double _wrapPositive(double a) {
  var x = a;
  while (x < 0) {
    x += 2 * math.pi;
  }
  while (x >= 2 * math.pi) {
    x -= 2 * math.pi;
  }
  return x;
}

/// The soft knee (Amendment 17): a colour [x] of the way to the screen's limit
/// (1 = on it), where the target's own limit on the same line is [limit].
/// Up to [knee] nothing changes; beyond it, distances are compressed so that
/// the target's limit lands exactly on the screen's (the parametric curve
/// used for gamut compression in ACES), with no kink at the knee. When the
/// target's limit is inside the screen's, nothing changes.
///
/// Power 3, not ACES' 1.2: on the 2026-12-26 Sony readings 1.2 pulled colours
/// inside the limit in by 0.04 ΔE on average (verify colours; 0.17 over 300
/// colours across the cube), 3 by 0.02 (0.10), still with a smooth knee.
double gamutKnee(double x, double limit, {double knee = 0.85, double power = 3}) {
  if (x <= knee || limit <= 1 + 1e-6) return x;
  final span = limit - knee;
  final scale = span / math.pow(math.pow(span / (1 - knee), power) - 1, 1 / power);
  final over = x - knee;
  return knee + over / math.pow(1 + math.pow(over / scale, power), 1 / power);
}
