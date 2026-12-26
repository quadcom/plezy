/// Colour maths for projector calibration (local/plans/auto-calibration.md,
/// PLAN_SHA_95): XYZ and Lab, Delta E 2000, the target's tone curve, and the
/// "quick mode" correction the plan describes - a 3x3 matrix plus one curve per
/// channel, baked into a 3D LUT (.cube) that mpv applies with `target-lut`.
///
/// Pure Dart with no Flutter imports, so all of it is unit tested.
library;

import 'dart:math' as math;

/// A CIE XYZ colour in cd/m² (Y is the luminance).
class Xyz {
  final double x;
  final double y;
  final double z;

  const Xyz(this.x, this.y, this.z);

  static const zero = Xyz(0, 0, 0);

  /// From chromaticity x, y and luminance [luminance].
  factory Xyz.fromxyY(double cx, double cy, double luminance) {
    if (cy <= 0) return Xyz.zero;
    return Xyz(cx * luminance / cy, luminance, (1 - cx - cy) * luminance / cy);
  }

  double get sum => x + y + z;

  /// Chromaticity x (0 when there is no light).
  double get cx => sum <= 0 ? 0 : x / sum;

  /// Chromaticity y (0 when there is no light).
  double get cy => sum <= 0 ? 0 : y / sum;

  Xyz operator +(Xyz o) => Xyz(x + o.x, y + o.y, z + o.z);
  Xyz operator -(Xyz o) => Xyz(x - o.x, y - o.y, z - o.z);
  Xyz scale(double k) => Xyz(x * k, y * k, z * k);

  List<double> toList() => [x, y, z];

  @override
  String toString() => 'Xyz(${x.toStringAsFixed(4)}, ${y.toStringAsFixed(4)}, ${z.toStringAsFixed(4)})';
}

/// A 3x3 matrix, row major.
class Mat3 {
  final List<double> m;

  const Mat3(this.m);

  factory Mat3.columns(List<double> c0, List<double> c1, List<double> c2) =>
      Mat3([c0[0], c1[0], c2[0], c0[1], c1[1], c2[1], c0[2], c1[2], c2[2]]);

  List<double> apply(List<double> v) => [
    m[0] * v[0] + m[1] * v[1] + m[2] * v[2],
    m[3] * v[0] + m[4] * v[1] + m[5] * v[2],
    m[6] * v[0] + m[7] * v[1] + m[8] * v[2],
  ];

  double get determinant =>
      m[0] * (m[4] * m[8] - m[5] * m[7]) - m[1] * (m[3] * m[8] - m[5] * m[6]) + m[2] * (m[3] * m[7] - m[4] * m[6]);

  /// The inverse, or null when the matrix can't be inverted (for example a
  /// meter that read the same colour for every primary).
  Mat3? inverse() {
    final det = determinant;
    if (det.abs() < 1e-12 || det.isNaN) return null;
    final inv = 1 / det;
    return Mat3([
      (m[4] * m[8] - m[5] * m[7]) * inv,
      (m[2] * m[7] - m[1] * m[8]) * inv,
      (m[1] * m[5] - m[2] * m[4]) * inv,
      (m[5] * m[6] - m[3] * m[8]) * inv,
      (m[0] * m[8] - m[2] * m[6]) * inv,
      (m[2] * m[3] - m[0] * m[5]) * inv,
      (m[3] * m[7] - m[4] * m[6]) * inv,
      (m[1] * m[6] - m[0] * m[7]) * inv,
      (m[0] * m[4] - m[1] * m[3]) * inv,
    ]);
  }
}

/// The D65 white point's chromaticity.
const double d65x = 0.3127;
const double d65y = 0.3290;

/// Target colour space (mpv `target-prim`).
enum CalibrationPrimaries {
  bt709('bt.709', [0.640, 0.330, 0.300, 0.600, 0.150, 0.060]),
  bt2020('bt.2020', [0.708, 0.292, 0.170, 0.797, 0.131, 0.046]);

  /// The value for mpv's `target-prim` and the `format` filter's `primaries`.
  final String mpvName;

  /// x, y of red, green and blue.
  final List<double> chromaticities;

  const CalibrationPrimaries(this.mpvName, this.chromaticities);

  /// Linear RGB (white = 1, 1, 1) to XYZ with white Y = 1 at D65.
  Mat3 get toXyz => rgbToXyzMatrix(chromaticities, d65x, d65y);

  static CalibrationPrimaries? tryParse(String? name) {
    for (final value in values) {
      if (value.name == name || value.mpvName == name) return value;
    }
    return null;
  }
}

/// Target tone curve (mpv `target-trc`).
enum CalibrationGamma {
  gamma24('gamma2.4'),
  bt1886('bt.1886'),
  gamma22('gamma2.2');

  /// The value for mpv's `target-trc` and the `format` filter's `gamma`.
  final String mpvName;

  const CalibrationGamma(this.mpvName);

  /// The share of the light above black that signal [v] (0..1) should give on a
  /// screen with white [white] and black [black] cd/m². Gamma 2.2/2.4 put the
  /// black level under the whole curve ("output offset"), BT.1886 uses its own
  /// formula; both reach exactly 0 at v = 0 and 1 at v = 1.
  double relative(double v, {required double white, required double black}) {
    final s = v.clamp(0.0, 1.0);
    switch (this) {
      case CalibrationGamma.gamma24:
        return math.pow(s, 2.4).toDouble();
      case CalibrationGamma.gamma22:
        return math.pow(s, 2.2).toDouble();
      case CalibrationGamma.bt1886:
        final lw = math.max(white, 1e-6);
        final lb = black.clamp(0.0, lw * 0.5);
        final wr = math.pow(lw, 1 / 2.4).toDouble();
        final br = math.pow(lb, 1 / 2.4).toDouble();
        if (wr - br <= 0) return math.pow(s, 2.4).toDouble();
        final a = math.pow(wr - br, 2.4).toDouble();
        final b = br / (wr - br);
        final l = a * math.pow(math.max(s + b, 0), 2.4).toDouble();
        return ((l - lb) / (lw - lb)).clamp(0.0, 1.0);
    }
  }

  /// The nominal exponent, for charts.
  double get nominal => this == CalibrationGamma.gamma22 ? 2.2 : 2.4;

  static CalibrationGamma? tryParse(String? name) {
    for (final value in values) {
      if (value.name == name || value.mpvName == name) return value;
    }
    return null;
  }
}

/// The target a calibration aims at.
class CalibrationTarget {
  final CalibrationPrimaries primaries;
  final CalibrationGamma gamma;

  const CalibrationTarget({this.primaries = CalibrationPrimaries.bt709, this.gamma = CalibrationGamma.gamma24});

  /// The XYZ the screen should show for signal [rgb], given its measured black
  /// and the white it can reach ([white], D65 chromaticity).
  Xyz expected(List<double> rgb, {required Xyz black, required double white}) {
    final above = math.max(white - black.y, 1e-9);
    final lin = [for (final c in rgb) gamma.relative(c, white: white, black: black.y)];
    final xyz = primaries.toXyz.apply(lin);
    return black + Xyz(xyz[0], xyz[1], xyz[2]).scale(above);
  }

  String get label => '${primaries.mpvName.toUpperCase()} · ${gamma.mpvName}';
}

/// RGB to XYZ for primaries [chroma] (x, y of R, G, B) and white (wx, wy), with
/// the white's Y = 1.
Mat3 rgbToXyzMatrix(List<double> chroma, double wx, double wy) {
  List<double> col(double x, double y) => [x / y, 1, (1 - x - y) / y];
  final p = Mat3.columns(col(chroma[0], chroma[1]), col(chroma[2], chroma[3]), col(chroma[4], chroma[5]));
  final w = col(wx, wy);
  final s = p.inverse()!.apply(w);
  final m = p.m;
  return Mat3([
    m[0] * s[0],
    m[1] * s[1],
    m[2] * s[2],
    m[3] * s[0],
    m[4] * s[1],
    m[5] * s[2],
    m[6] * s[0],
    m[7] * s[1],
    m[8] * s[2],
  ]);
}

/// CIE L*a*b*.
class Lab {
  final double l;
  final double a;
  final double b;

  const Lab(this.l, this.a, this.b);

  /// [xyz] relative to the reference white [white] (absolute XYZ).
  factory Lab.fromXyz(Xyz xyz, Xyz white) {
    double f(double t) => t > 216 / 24389 ? math.pow(t, 1 / 3).toDouble() : (24389 / 27 * t + 16) / 116;
    final fx = f(white.x <= 0 ? 0 : xyz.x / white.x);
    final fy = f(white.y <= 0 ? 0 : xyz.y / white.y);
    final fz = f(white.z <= 0 ? 0 : xyz.z / white.z);
    return Lab(116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
  }

  /// Back to absolute XYZ against the reference white [white].
  Xyz toXyz(Xyz white) {
    double inv(double t) => t * t * t > 216 / 24389 ? t * t * t : (116 * t - 16) / (24389 / 27);
    final fy = (l + 16) / 116;
    final fx = fy + a / 500;
    final fz = fy - b / 200;
    return Xyz(inv(fx) * white.x, inv(fy) * white.y, inv(fz) * white.z);
  }
}

/// CIEDE2000 colour difference.
double deltaE2000(Lab c1, Lab c2) {
  const kL = 1.0, kC = 1.0, kH = 1.0;
  double deg(double r) => r * 180 / math.pi;
  double rad(double d) => d * math.pi / 180;

  final c1ab = math.sqrt(c1.a * c1.a + c1.b * c1.b);
  final c2ab = math.sqrt(c2.a * c2.a + c2.b * c2.b);
  final cBar = (c1ab + c2ab) / 2;
  final cBar7 = math.pow(cBar, 7).toDouble();
  final g = 0.5 * (1 - math.sqrt(cBar7 / (cBar7 + math.pow(25, 7))));
  final a1p = (1 + g) * c1.a;
  final a2p = (1 + g) * c2.a;
  final c1p = math.sqrt(a1p * a1p + c1.b * c1.b);
  final c2p = math.sqrt(a2p * a2p + c2.b * c2.b);
  double hue(double b, double ap) {
    if (b == 0 && ap == 0) return 0;
    final h = deg(math.atan2(b, ap));
    return h < 0 ? h + 360 : h;
  }

  final h1p = hue(c1.b, a1p);
  final h2p = hue(c2.b, a2p);
  final dLp = c2.l - c1.l;
  final dCp = c2p - c1p;
  double dhp;
  if (c1p * c2p == 0) {
    dhp = 0;
  } else if ((h2p - h1p).abs() <= 180) {
    dhp = h2p - h1p;
  } else if (h2p - h1p > 180) {
    dhp = h2p - h1p - 360;
  } else {
    dhp = h2p - h1p + 360;
  }
  final dHp = 2 * math.sqrt(c1p * c2p) * math.sin(rad(dhp / 2));
  final lBarP = (c1.l + c2.l) / 2;
  final cBarP = (c1p + c2p) / 2;
  double hBarP;
  if (c1p * c2p == 0) {
    hBarP = h1p + h2p;
  } else if ((h1p - h2p).abs() <= 180) {
    hBarP = (h1p + h2p) / 2;
  } else if (h1p + h2p < 360) {
    hBarP = (h1p + h2p + 360) / 2;
  } else {
    hBarP = (h1p + h2p - 360) / 2;
  }
  final t =
      1 -
      0.17 * math.cos(rad(hBarP - 30)) +
      0.24 * math.cos(rad(2 * hBarP)) +
      0.32 * math.cos(rad(3 * hBarP + 6)) -
      0.20 * math.cos(rad(4 * hBarP - 63));
  final dTheta = 30 * math.exp(-math.pow((hBarP - 275) / 25, 2));
  final cBarP7 = math.pow(cBarP, 7).toDouble();
  final rc = 2 * math.sqrt(cBarP7 / (cBarP7 + math.pow(25, 7)));
  final lb50 = (lBarP - 50) * (lBarP - 50);
  final sl = 1 + 0.015 * lb50 / math.sqrt(20 + lb50);
  final sc = 1 + 0.045 * cBarP;
  final sh = 1 + 0.015 * cBarP * t;
  final rt = -math.sin(rad(2 * dTheta)) * rc;
  final x = dLp / (kL * sl);
  final y = dCp / (kC * sc);
  final z = dHp / (kH * sh);
  return math.sqrt(x * x + y * y + z * z + rt * y * z);
}

/// One curve per channel: signal 0..1 -> the share of that channel's full light
/// (0..1), from measured points. Always rising, so it can be turned round.
class ChannelCurve {
  final List<double> inputs;
  final List<double> outputs;

  ChannelCurve._(this.inputs, this.outputs);

  /// From (signal, relative light) points; (0, 0) and (1, 1) are added, the
  /// points are sorted and forced to rise, so noise in dark readings can't make
  /// the inverse jump around.
  factory ChannelCurve.fromPoints(Map<double, double> points) {
    final sorted = <double, double>{0: 0, ...points, 1: 1}.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    final xs = <double>[];
    final ys = <double>[];
    var floor = 0.0;
    for (final entry in sorted) {
      final x = entry.key.clamp(0.0, 1.0);
      if (xs.isNotEmpty && x <= xs.last) continue;
      var y = entry.value.isFinite ? entry.value.clamp(0.0, 1.0) : floor;
      if (x == 1.0) y = 1.0;
      if (y < floor) y = floor;
      floor = y;
      xs.add(x);
      ys.add(y);
    }
    return ChannelCurve._(List.unmodifiable(xs), List.unmodifiable(ys));
  }

  /// A plain power curve (for tests and the simulated meter).
  factory ChannelCurve.power(double gamma, {int steps = 32}) =>
      ChannelCurve.fromPoints({for (var i = 1; i < steps; i++) i / steps: math.pow(i / steps, gamma).toDouble()});

  double forward(double v) {
    final x = v.clamp(0.0, 1.0);
    for (var i = 1; i < inputs.length; i++) {
      if (x <= inputs[i]) {
        final span = inputs[i] - inputs[i - 1];
        final t = span <= 0 ? 0.0 : (x - inputs[i - 1]) / span;
        return outputs[i - 1] + (outputs[i] - outputs[i - 1]) * t;
      }
    }
    return outputs.last;
  }

  /// The signal that gives relative light [y]; flat stretches take their lowest
  /// signal.
  double inverse(double y) {
    final target = y.clamp(0.0, 1.0);
    if (target <= outputs.first) return inputs.first;
    for (var i = 1; i < outputs.length; i++) {
      if (target <= outputs[i]) {
        final span = outputs[i] - outputs[i - 1];
        if (span <= 1e-12) return inputs[i - 1];
        final t = (target - outputs[i - 1]) / span;
        return inputs[i - 1] + (inputs[i] - inputs[i - 1]) * t;
      }
    }
    return inputs.last;
  }
}

/// The screen as measured: black, the three primaries at full, and one curve per
/// channel.
///
/// Real panels don't quite add up: on Adrian's desk LCD (plan 95, 2026-12-23)
/// red + green + blue came to 95.5% of the measured white and greener than it,
/// with or without a surround, at every window size. A model built on that
/// assumption puts greys off the neutral axis, worst where all three channels
/// are high. So:
/// - the matrix keeps the primaries' measured colours but is scaled so the three
///   channels at full make exactly the measured [white];
/// - the curves come from the greys, split into the three channels' shares,
///   whenever there are at least three greys, so the grey axis is the one the
///   correction gets right. The per-channel ramps are only a fallback (and a
///   report item); building curves from them was what made the Full run's
///   correction worse than none (greys 4.5 -> 13.5, worst at 60-80%).
class DisplayModel {
  final Xyz black;
  final Mat3 toXyz;
  final Mat3 fromXyz;
  final List<ChannelCurve> curves;

  DisplayModel._(this.black, this.toXyz, this.fromXyz, this.curves);

  /// Null when the readings can't describe a screen (no light, or the three
  /// primaries read as the same colour).
  static DisplayModel? fit({
    required Xyz black,
    required Xyz red,
    required Xyz green,
    required Xyz blue,
    Xyz? white,
    Map<double, Xyz> greys = const {},
    Map<double, Xyz> redRamp = const {},
    Map<double, Xyz> greenRamp = const {},
    Map<double, Xyz> blueRamp = const {},
  }) {
    var toXyz = Mat3.columns((red - black).toList(), (green - black).toList(), (blue - black).toList());
    var fromXyz = toXyz.inverse();
    if (fromXyz == null) return null;
    if (white != null && white.y > black.y) {
      final shares = fromXyz.apply((white - black).toList());
      if (shares.every((s) => s.isFinite && s > 0.5 && s < 2)) {
        final m = toXyz.m;
        toXyz = Mat3([
          m[0] * shares[0],
          m[1] * shares[1],
          m[2] * shares[2],
          m[3] * shares[0],
          m[4] * shares[1],
          m[5] * shares[2],
          m[6] * shares[0],
          m[7] * shares[1],
          m[8] * shares[2],
        ]);
        fromXyz = toXyz.inverse();
        if (fromXyz == null) return null;
      }
    }
    final from = fromXyz;

    ChannelCurve fromRamp(Map<double, Xyz> ramp, Xyz full) {
      final top = full.y - black.y;
      return ChannelCurve.fromPoints({
        for (final entry in ramp.entries)
          if (top > 0) entry.key: (entry.value.y - black.y) / top,
      });
    }

    List<ChannelCurve> curves;
    if (greys.length >= 3) {
      // Split each grey into the three channels' shares.
      final points = [<double, double>{}, <double, double>{}, <double, double>{}];
      for (final entry in greys.entries) {
        final lin = from.apply((entry.value - black).toList());
        for (var c = 0; c < 3; c++) {
          points[c][entry.key] = lin[c];
        }
      }
      curves = [for (final p in points) ChannelCurve.fromPoints(p)];
    } else if (redRamp.length >= 3 && greenRamp.length >= 3 && blueRamp.length >= 3) {
      curves = [fromRamp(redRamp, red), fromRamp(greenRamp, green), fromRamp(blueRamp, blue)];
    } else {
      curves = [for (var c = 0; c < 3; c++) ChannelCurve.fromPoints(const {})];
    }
    return DisplayModel._(black, toXyz, from, List.unmodifiable(curves));
  }

  /// What the screen shows for signal [rgb], by this model.
  Xyz predict(List<double> rgb) {
    final lin = [for (var c = 0; c < 3; c++) curves[c].forward(rgb[c])];
    final xyz = toXyz.apply(lin);
    return black + Xyz(xyz[0], xyz[1], xyz[2]);
  }

  /// The brightest D65 white the screen can make (cd/m², above black + black).
  double get maxD65White {
    final w = fromXyz.apply(Xyz.fromxyY(d65x, d65y, 1).toList());
    final peak = w.reduce(math.max);
    if (peak <= 0) return black.y;
    return black.y + 1 / peak;
  }
}

/// The correction: for each signal mpv sends (in the target), the signal to
/// send instead so the screen shows the target. Values 0..1.
List<double> correctSignal(DisplayModel model, CalibrationTarget target, List<double> rgb, {required double white}) {
  final want = target.expected(rgb, black: model.black, white: white) - model.black;
  final lin = model.fromXyz.apply(want.toList());
  return [for (var c = 0; c < 3; c++) model.curves[c].inverse(lin[c].clamp(0.0, 1.0))];
}

/// Greys only (auto-calibration.md Amendment 11): each channel through the
/// curve and white balance that put the greys right, and no colour matrix, so
/// colours stay as the screen shows them. For screens whose colours can't be
/// fixed by mixing (the Sony in BT.2020 made skin tones redder with it).
List<double> correctSignalGreysOnly(
  DisplayModel model,
  CalibrationTarget target,
  List<double> rgb, {
  required double white,
}) => [
  for (var c = 0; c < 3; c++)
    model.curves[c].inverse(
      model.fromXyz
          .apply(
            (target.expected([rgb[c], rgb[c], rgb[c]], black: model.black, white: white) - model.black).toList(),
          )[c]
          .clamp(0.0, 1.0),
    ),
];

/// The 3D LUT in Adobe .cube format, [size] points per side (red changes
/// fastest, as the format requires). [greysOnly]: Amendment 11.
String buildCubeLut(
  DisplayModel model,
  CalibrationTarget target, {
  int size = 33,
  String title = 'Plezy calibration',
  bool greysOnly = false,
}) {
  final white = model.maxD65White;
  final out = StringBuffer()
    ..writeln('TITLE "$title"')
    ..writeln('# ${target.label}, white ${white.toStringAsFixed(1)} cd/m2')
    ..writeln('LUT_3D_SIZE $size')
    ..writeln('DOMAIN_MIN 0.0 0.0 0.0')
    ..writeln('DOMAIN_MAX 1.0 1.0 1.0');
  final n = size - 1;
  for (var b = 0; b < size; b++) {
    for (var g = 0; g < size; g++) {
      for (var r = 0; r < size; r++) {
        final rgb = [r / n, g / n, b / n];
        final v = greysOnly
            ? correctSignalGreysOnly(model, target, rgb, white: white)
            : correctSignal(model, target, rgb, white: white);
        out.writeln('${v[0].toStringAsFixed(6)} ${v[1].toStringAsFixed(6)} ${v[2].toStringAsFixed(6)}');
      }
    }
  }
  return out.toString();
}

/// The gamma a grey reading works out to: log(relative light) / log(signal).
double? pointGamma(double signal, double luminance, {required double white, required double black}) {
  if (signal <= 0.02 || signal >= 0.995) return null;
  final rel = (luminance - black) / (white - black);
  if (rel <= 0 || rel >= 1) return null;
  return math.log(rel) / math.log(signal);
}
