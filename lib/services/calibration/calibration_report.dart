/// The calibration report (plan 95 Amendments 4 and 7): how wide a range of
/// colours the screen shows (its gamut against BT.709, DCI-P3 and BT.2020),
/// its white point, the checks that decide whether "Use this calibration" is
/// safe, and the saved HTML report.
///
/// Pure Dart (no Flutter), so all of it is unit tested.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'calibration_math.dart';
import 'calibration_patches.dart';
import 'calibration_run.dart';

/// A chromaticity point in CIE 1931 xy.
typedef Xy = ({double x, double y});

/// The CIE 1931 2° spectral locus (380-700 nm), the edge of the colours people
/// can see. The straight "line of purples" closes it from 700 nm back to 380 nm.
const List<Xy> spectralLocus = [
  (x: 0.1741, y: 0.0050),
  (x: 0.1738, y: 0.0049),
  (x: 0.1733, y: 0.0048),
  (x: 0.1726, y: 0.0048),
  (x: 0.1714, y: 0.0051),
  (x: 0.1689, y: 0.0069),
  (x: 0.1644, y: 0.0109),
  (x: 0.1566, y: 0.0177),
  (x: 0.1440, y: 0.0297),
  (x: 0.1241, y: 0.0578),
  (x: 0.1096, y: 0.0868),
  (x: 0.0913, y: 0.1327),
  (x: 0.0687, y: 0.2007),
  (x: 0.0454, y: 0.2950),
  (x: 0.0235, y: 0.4127),
  (x: 0.0082, y: 0.5384),
  (x: 0.0039, y: 0.6548),
  (x: 0.0139, y: 0.7502),
  (x: 0.0389, y: 0.8120),
  (x: 0.0743, y: 0.8338),
  (x: 0.1142, y: 0.8262),
  (x: 0.1547, y: 0.8059),
  (x: 0.2296, y: 0.7543),
  (x: 0.3016, y: 0.6923),
  (x: 0.3731, y: 0.6245),
  (x: 0.4441, y: 0.5547),
  (x: 0.5125, y: 0.4866),
  (x: 0.5752, y: 0.4242),
  (x: 0.6270, y: 0.3725),
  (x: 0.6658, y: 0.3340),
  (x: 0.6915, y: 0.3083),
  (x: 0.7079, y: 0.2920),
  (x: 0.7190, y: 0.2809),
  (x: 0.7260, y: 0.2740),
  (x: 0.7300, y: 0.2700),
  (x: 0.7334, y: 0.2666),
  (x: 0.7347, y: 0.2653),
];

/// The standard colour ranges the report compares against (red, green, blue).
enum GamutStandard {
  bt709('BT.709', [(x: 0.640, y: 0.330), (x: 0.300, y: 0.600), (x: 0.150, y: 0.060)]),
  dciP3('DCI-P3', [(x: 0.680, y: 0.320), (x: 0.265, y: 0.690), (x: 0.150, y: 0.060)]),
  bt2020('BT.2020', [(x: 0.708, y: 0.292), (x: 0.170, y: 0.797), (x: 0.131, y: 0.046)]);

  final String label;
  final List<Xy> primaries;

  const GamutStandard(this.label, this.primaries);
}

/// Area of a polygon (shoelace formula), always positive.
double polygonArea(List<Xy> points) {
  if (points.length < 3) return 0;
  var sum = 0.0;
  for (var i = 0; i < points.length; i++) {
    final a = points[i];
    final b = points[(i + 1) % points.length];
    sum += a.x * b.y - b.x * a.y;
  }
  return sum.abs() / 2;
}

/// Counter-clockwise copy of a triangle/polygon (clipping needs one winding).
List<Xy> _ccw(List<Xy> points) {
  var signed = 0.0;
  for (var i = 0; i < points.length; i++) {
    final a = points[i];
    final b = points[(i + 1) % points.length];
    signed += a.x * b.y - b.x * a.y;
  }
  return signed >= 0 ? points : points.reversed.toList();
}

/// The part of [subject] inside the convex polygon [clip] (Sutherland-Hodgman).
List<Xy> clipConvex(List<Xy> subject, List<Xy> clip) {
  var output = _ccw(subject);
  final edges = _ccw(clip);
  for (var i = 0; i < edges.length && output.isNotEmpty; i++) {
    final a = edges[i];
    final b = edges[(i + 1) % edges.length];
    double side(Xy p) => (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x);
    Xy cross(Xy p, Xy q) {
      final sp = side(p);
      final sq = side(q);
      final t = sp / (sp - sq);
      return (x: p.x + (q.x - p.x) * t, y: p.y + (q.y - p.y) * t);
    }

    final input = output;
    output = [];
    for (var j = 0; j < input.length; j++) {
      final current = input[j];
      final previous = input[(j + input.length - 1) % input.length];
      final inCurrent = side(current) >= 0;
      final inPrevious = side(previous) >= 0;
      if (inCurrent) {
        if (!inPrevious) output.add(cross(previous, current));
        output.add(current);
      } else if (inPrevious) {
        output.add(cross(previous, current));
      }
    }
  }
  return output;
}

/// How much of [standard] the measured triangle [measured] covers, 0-100%
/// (area of the overlap in CIE 1931 xy / area of the standard).
double gamutCoverage(List<Xy> measured, GamutStandard standard) {
  final reference = polygonArea(standard.primaries);
  if (measured.length != 3 || reference <= 0) return 0;
  return (polygonArea(clipConvex(measured, standard.primaries)) / reference * 100).clamp(0.0, 100.0);
}

/// Whether [p] lies inside the visible colours (the spectral locus closed by
/// the line of purples). Points within [tolerance] of the edge count as inside:
/// BT.2020's primaries sit on the locus itself, and the table is coarse.
bool insideSpectralLocus(Xy p, {double tolerance = 0.01}) {
  if (_distanceToLocus(p) <= tolerance) return true;
  var inside = false;
  for (var i = 0, j = spectralLocus.length - 1; i < spectralLocus.length; j = i++) {
    final a = spectralLocus[i];
    final b = spectralLocus[j];
    if ((a.y > p.y) != (b.y > p.y) && p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) {
      inside = !inside;
    }
  }
  return inside;
}

double _distanceToLocus(Xy p) {
  var best = double.infinity;
  for (var i = 0; i < spectralLocus.length; i++) {
    final a = spectralLocus[i];
    final b = spectralLocus[(i + 1) % spectralLocus.length];
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final len = dx * dx + dy * dy;
    final t = len <= 0 ? 0.0 : (((p.x - a.x) * dx + (p.y - a.y) * dy) / len).clamp(0.0, 1.0);
    final cx = a.x + dx * t - p.x;
    final cy = a.y + dy * t - p.y;
    best = math.min(best, math.sqrt(cx * cx + cy * cy));
  }
  return best;
}

/// Correlated colour temperature in kelvin (McCamy's formula, good to a few
/// kelvin near the daylight whites a screen uses).
double colourTemperature(Xy p) {
  final n = (p.x - 0.3320) / (0.1858 - p.y);
  return 449 * n * n * n + 3525 * n * n + 6823.3 * n + 5520.33;
}

/// CIE 1976 u'v' of an xy point.
({double u, double v}) uvPrime(Xy p) {
  final d = -2 * p.x + 12 * p.y + 3;
  return (u: 4 * p.x / d, v: 9 * p.y / d);
}

/// How far [p] is from D65 in u'v' (0.004 is about where a white looks tinted
/// next to a true D65 white).
double distanceFromD65(Xy p) {
  final a = uvPrime(p);
  final b = uvPrime((x: d65x, y: d65y));
  return math.sqrt(math.pow(a.u - b.u, 2) + math.pow(a.v - b.v, 2));
}

Xy xyOf(Xyz xyz) => (x: xyz.cx, y: xyz.cy);

/// The screen's measured triangle (red, green, blue at full), black taken off
/// so a bright black doesn't pull the corners towards white.
List<Xy>? measuredGamut(Map<String, Xyz> readings) {
  final black = readings['grey0'] ?? Xyz.zero;
  final red = readings['red'];
  final green = readings['green'];
  final blue = readings['blue'];
  if (red == null || green == null || blue == null) return null;
  Xy corner(Xyz full) => xyOf(full - black);
  return [corner(red), corner(green), corner(blue)];
}

/// One reason not to trust a calibration, worst first.
enum CalibrationWarning {
  /// The correction made the greys worse than without it.
  afterWorse(severe: true),

  /// Even with the correction the greys are well off.
  afterHigh(severe: true),

  /// Black reads too bright for the contrast to be right (room light, meter
  /// not flush, or the graphics card sending a limited range).
  blackHigh(severe: true),

  /// A grey read darker than the step below it (unsteady readings).
  greysNotRising(severe: true),

  /// A primary read as a colour nobody can see (the meter mis-read).
  primaryOutside(severe: true),

  /// The run wasn't checked with the correction on.
  notVerified(severe: true),

  /// Before correction the white was far from D65 (report only).
  whiteOff(severe: false),

  /// The correction made the colours worse than without it (Amendment 11).
  coloursWorse(severe: true);

  /// Severe ones make "Use this calibration" a secondary choice.
  final bool severe;

  const CalibrationWarning({required this.severe});
}

/// Limits for the checks (plan 95 Amendment 4).
abstract final class CalibrationLimits {
  /// Average grey ΔE after correction above this is "well off".
  static const afterHigh = 3.0;

  /// After worse than before by more than this is "made it worse".
  static const afterWorseBy = 0.5;

  /// Black brighter than this (cd/m²), or contrast below [minContrast].
  static const maxBlack = 0.5;
  static const minContrast = 300.0;

  /// White further than this from D65 in u'v' before correction.
  static const whiteOff = 0.02;
}

/// The checks before "Use this calibration" is offered as the main choice.
List<CalibrationWarning> checkCalibration({
  required CalibrationReport before,
  required CalibrationReport? after,
  required Map<String, Xyz> readings,
}) {
  final out = <CalibrationWarning>[];
  if (after != null) {
    if (after.averageGreyError > before.averageGreyError + CalibrationLimits.afterWorseBy) {
      out.add(CalibrationWarning.afterWorse);
    }
    if (after.averageGreyError > CalibrationLimits.afterHigh) out.add(CalibrationWarning.afterHigh);
    if (after.averageColourError > before.averageColourError + CalibrationLimits.afterWorseBy) {
      out.add(CalibrationWarning.coloursWorse);
    }
  }
  if (before.black > CalibrationLimits.maxBlack || before.contrast < CalibrationLimits.minContrast) {
    out.add(CalibrationWarning.blackHigh);
  }
  final greys = [...before.greys]..sort((a, b) => a.percent.compareTo(b.percent));
  for (var i = 1; i < greys.length; i++) {
    if (greys[i].luminance < greys[i - 1].luminance) {
      out.add(CalibrationWarning.greysNotRising);
      break;
    }
  }
  final gamut = measuredGamut(readings);
  if (gamut != null && gamut.any((p) => !insideSpectralLocus(p))) out.add(CalibrationWarning.primaryOutside);
  if (after == null) out.add(CalibrationWarning.notVerified);
  final white = readings['grey100'];
  if (white != null && distanceFromD65(xyOf(white)) > CalibrationLimits.whiteOff) {
    out.add(CalibrationWarning.whiteOff);
  }
  return out;
}

/// Everything the saved report needs; labels come from the app's strings so
/// the file is in the user's language.
class CalibrationReportData {
  final DateTime date;
  final String meter;
  final String target;
  final CalibrationReport before;
  final CalibrationReport? after;
  final List<Xy>? gamut;
  final Xy? white;
  final List<String> warnings;
  final Map<String, String> labels;

  /// Plain lines under the date (PLAN_SHA_105: the picture mode, and how long
  /// the projector took to settle after switching to it).
  final List<String> notes;

  /// Every kept reading of the run, and of the verify pass (plan 95 Amendment 8).
  final Map<String, Xyz> readings;
  final Map<String, Xyz> afterReadings;

  const CalibrationReportData({
    required this.date,
    required this.meter,
    required this.target,
    required this.before,
    required this.after,
    required this.gamut,
    required this.white,
    required this.warnings,
    required this.labels,
    this.readings = const {},
    this.afterReadings = const {},
    this.notes = const [],
  });

  String label(String key) => labels[key] ?? key;
}

String _esc(String s) => const HtmlEscape().convert(s);

String _num(double v, [int digits = 1]) => v.isFinite ? v.toStringAsFixed(digits) : '∞';

/// The CIE 1931 chart as SVG: the visible colours, the three standards and the
/// measured triangle.
String gamutSvg(List<Xy>? measured, {Xy? white, int size = 420}) {
  const pad = 28.0;
  final plot = size - pad * 2;
  String pt(Xy p) =>
      '${(pad + p.x / 0.8 * plot).toStringAsFixed(1)},${(pad + (0.9 - p.y) / 0.9 * plot).toStringAsFixed(1)}';
  String poly(List<Xy> points, String stroke, {String fill = 'none', double width = 1.5}) =>
      '<polygon points="${points.map(pt).join(' ')}" fill="$fill" stroke="$stroke" stroke-width="$width"/>';
  final out = StringBuffer()
    ..write('<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" viewBox="0 0 $size $size">')
    ..write('<rect width="$size" height="$size" fill="#15171c"/>')
    ..write(poly(spectralLocus, '#8a8f99', fill: '#22252c'));
  const colours = {GamutStandard.bt709: '#e6e6e6', GamutStandard.dciP3: '#f0b44c', GamutStandard.bt2020: '#6aa8ff'};
  for (final entry in colours.entries) {
    out.write(poly(entry.key.primaries, entry.value, width: 1.2));
  }
  if (measured != null) out.write(poly(measured, '#5fd38a', fill: 'rgba(95,211,138,0.18)', width: 2.5));
  final d65 = pt((x: d65x, y: d65y)).split(',');
  out.write('<circle cx="${d65[0]}" cy="${d65[1]}" r="3" fill="#ffffff"/>');
  if (white != null) {
    final w = pt(white).split(',');
    out.write('<circle cx="${w[0]}" cy="${w[1]}" r="4" fill="none" stroke="#5fd38a" stroke-width="2"/>');
  }
  out.write('</svg>');
  return out.toString();
}

/// A small self-contained HTML page with the chart and the numbers.
String buildCalibrationReportHtml(CalibrationReportData data) {
  final b = data.before;
  final a = data.after;
  String row(String label, String before, [String? after]) =>
      '<tr><td>${_esc(label)}</td><td>${_esc(before)}</td><td>${_esc(after ?? '')}</td></tr>';
  final coverage = StringBuffer();
  final gamut = data.gamut;
  if (gamut != null) {
    for (final s in GamutStandard.values) {
      coverage.write('<li>${_esc(s.label)}: ${_num(gamutCoverage(gamut, s))}%</li>');
    }
  }
  final white = data.white;
  final html = StringBuffer()
    ..writeln('<!DOCTYPE html><html><head><meta charset="utf-8">')
    ..writeln('<title>${_esc(data.label('title'))}</title>')
    ..writeln(
      '<style>body{background:#0e0f12;color:#e6e6e6;font-family:Segoe UI,Arial,sans-serif;margin:32px}'
      'td,th{padding:4px 14px;text-align:left}th{color:#8a8f99}h2{margin-top:28px}'
      '.warn{color:#f0b44c}</style></head><body>',
    )
    ..writeln('<h1>${_esc(data.label('title'))}</h1>')
    ..writeln(
      '<p>${_esc(data.date.toLocal().toString().substring(0, 16))} · ${_esc(data.meter)} · ${_esc(data.target)}</p>',
    );
  for (final note in data.notes) {
    html.writeln('<p>${_esc(note)}</p>');
  }
  if (data.warnings.isNotEmpty) {
    html.writeln('<ul class="warn">${data.warnings.map((w) => '<li>${_esc(w)}</li>').join()}</ul>');
  }
  html
    ..writeln('<h2>${_esc(data.label('gamut'))}</h2>')
    ..writeln(gamutSvg(gamut, white: white))
    ..writeln('<ul>$coverage</ul>')
    ..writeln('<h2>${_esc(data.label('numbers'))}</h2><table>')
    ..writeln(
      '<tr><th></th><th>${_esc(data.label('before'))}</th><th>${_esc(a == null ? '' : data.label('after'))}</th></tr>',
    )
    ..writeln(row(data.label('white'), '${_num(b.white)} cd/m²'))
    ..writeln(row(data.label('black'), '${_num(b.black, 3)} cd/m²'))
    ..writeln(row(data.label('contrast'), '${_num(b.contrast, 0)} : 1'));
  if (white != null) {
    html
      ..writeln(row(data.label('whitePoint'), '${colourTemperature(white).round()} K'))
      ..writeln(row(data.label('offD65'), _num(distanceFromD65(white), 4)));
  }
  html
    ..writeln(row(data.label('avgGreys'), _num(b.averageGreyError), a == null ? null : _num(a.averageGreyError)))
    ..writeln(row(data.label('avgColours'), _num(b.averageColourError), a == null ? null : _num(a.averageColourError)))
    ..writeln(row(data.label('maxError'), _num(b.maxError), a == null ? null : _num(a.maxError)))
    ..writeln('</table>')
    ..writeln('<h2>${_esc(data.label('greys'))}</h2><table>')
    ..writeln('<tr><th>%</th><th>cd/m²</th><th>gamma</th><th>ΔE</th><th>ΔE ${_esc(data.label('after'))}</th></tr>');
  for (final g in b.greys) {
    final after = a?.greys.where((x) => x.percent == g.percent).firstOrNull;
    html.writeln(
      '<tr><td>${g.percent}</td><td>${_num(g.luminance, 2)}</td><td>${g.gamma == null ? '' : _num(g.gamma!, 2)}</td>'
      '<td>${_num(g.deltaE)}</td><td>${after == null ? '' : _num(after.deltaE)}</td></tr>',
    );
  }
  html
    ..writeln('</table>')
    ..writeln('<p>${_esc(data.label('legend'))}</p>');
  final rows = calibrationReadingRows(data);
  if (rows.isNotEmpty) {
    html
      ..writeln('<h2>${_esc(data.label('readings'))}</h2><table>')
      ..writeln('<tr><th></th><th></th><th>R/G/B</th><th>X</th><th>Y</th><th>Z</th><th>x</th><th>y</th></tr>');
    for (final r in rows) {
      html.writeln('<tr>${r.map((c) => '<td>${_esc(c)}</td>').join()}</tr>');
    }
    html.writeln('</table>');
  }
  html.writeln('</body></html>');
  return html.toString();
}

/// One row per kept reading: set (the run's label for before/after), patch id,
/// codes, X, Y, Z, x, y.
List<List<String>> calibrationReadingRows(CalibrationReportData data) {
  final codes = {
    for (final set in PatchSet.values)
      for (final patch in set.patches) patch.id: patch.codes.join('/'),
  };
  List<String> row(String set, String id, Xyz v) => [
    set,
    id,
    codes[id] ?? gridIdCodes(id)?.join('/') ?? '',
    v.x.toStringAsFixed(4),
    v.y.toStringAsFixed(4),
    v.z.toStringAsFixed(4),
    v.cx.toStringAsFixed(4),
    v.cy.toStringAsFixed(4),
  ];
  return [
    for (final e in data.readings.entries) row(data.label('before'), e.key, e.value),
    for (final e in data.afterReadings.entries) row(data.label('after'), e.key, e.value),
  ];
}

/// The same readings as a CSV file, for a spreadsheet.
String buildCalibrationReadingsCsv(CalibrationReportData data) {
  String cell(String s) => s.contains(',') || s.contains('"') ? '"${s.replaceAll('"', '""')}"' : s;
  final out = StringBuffer('set,patch,codes,X,Y,Z,x,y\n');
  for (final r in calibrationReadingRows(data)) {
    out.writeln(r.map(cell).join(','));
  }
  return out.toString();
}
