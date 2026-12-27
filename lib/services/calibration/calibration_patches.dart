/// Test patches for projector calibration (PLAN_SHA_95) and the PNG files mpv
/// shows them from.
library;

import 'dart:io' show ZLibCodec;
import 'dart:math' as math;
import 'dart:typed_data';

enum PatchKind {
  white,
  black,
  grey,
  red,
  green,
  blue,
  cyan,
  magenta,
  yellow,
  redRamp,
  greenRamp,
  blueRamp,
  colour,
  grid,
}

/// One patch: what to show (signal 0..1 per channel, already on 8-bit steps so
/// the number we compute with is exactly what reaches the screen).
class CalibrationPatch {
  final String id;
  final PatchKind kind;

  /// 0..100 for greys and ramps; the ColorChecker number for colours.
  final int level;
  final List<int> codes;

  const CalibrationPatch(this.id, this.kind, this.level, this.codes);

  List<double> get rgb => [for (final c in codes) c / 255];

  bool get isGrey => kind == PatchKind.grey || kind == PatchKind.white || kind == PatchKind.black;

  bool get isColour =>
      kind == PatchKind.colour ||
      kind == PatchKind.red ||
      kind == PatchKind.green ||
      kind == PatchKind.blue ||
      kind == PatchKind.cyan ||
      kind == PatchKind.magenta ||
      kind == PatchKind.yellow;
}

int _code(double v) => (v.clamp(0.0, 1.0) * 255).round();

CalibrationPatch _grey(int percent) {
  final c = _code(percent / 100);
  final kind = percent >= 100
      ? PatchKind.white
      : percent <= 0
      ? PatchKind.black
      : PatchKind.grey;
  return CalibrationPatch('grey$percent', kind, percent, [c, c, c]);
}

CalibrationPatch _ramp(PatchKind kind, int percent) {
  final c = _code(percent / 100);
  final codes = switch (kind) {
    PatchKind.redRamp => [c, 0, 0],
    PatchKind.greenRamp => [0, c, 0],
    _ => [0, 0, c],
  };
  return CalibrationPatch('${kind.name}$percent', kind, percent, codes);
}

const List<CalibrationPatch> _fullColours = [
  CalibrationPatch('red', PatchKind.red, 100, [255, 0, 0]),
  CalibrationPatch('green', PatchKind.green, 100, [0, 255, 0]),
  CalibrationPatch('blue', PatchKind.blue, 100, [0, 0, 255]),
  CalibrationPatch('cyan', PatchKind.cyan, 100, [0, 255, 255]),
  CalibrationPatch('magenta', PatchKind.magenta, 100, [255, 0, 255]),
  CalibrationPatch('yellow', PatchKind.yellow, 100, [255, 255, 0]),
];

/// The first 18 ColorChecker colours as 8-bit video values (approximate; used
/// to report colour errors, not to build the correction).
const List<List<int>> _checker = [
  [115, 82, 68],
  [194, 150, 130],
  [98, 122, 157],
  [87, 108, 67],
  [133, 128, 177],
  [103, 189, 170],
  [214, 126, 44],
  [80, 91, 166],
  [193, 90, 99],
  [94, 60, 108],
  [157, 188, 64],
  [224, 163, 46],
  [56, 61, 150],
  [70, 148, 73],
  [175, 54, 60],
  [231, 199, 31],
  [187, 86, 149],
  [8, 133, 161],
];

List<CalibrationPatch> get _checkerPatches => [
  for (var i = 0; i < _checker.length; i++) CalibrationPatch('checker${i + 1}', PatchKind.colour, i + 1, _checker[i]),
];

enum PatchSet {
  /// Greys and primaries: about 3 minutes.
  quick,

  /// Greys every 5%, a ramp per channel and the colour checker.
  full,

  /// Run with the correction on, to show the "after" numbers.
  verify,

  /// Full, plus a 5x5x5 grid of colours: the correction is built from what the
  /// screen really shows for each (auto-calibration.md Amendment 12), for
  /// screens that map colours themselves, like the Sony in BT.2020.
  map5,

  /// The fine colour map (auto-calibration.md Amendment 18): six levels per
  /// channel, 216 grid colours. The run first reads each primary at the seven
  /// map7 codes and drops, per channel, the middle level the screen least
  /// needs (chooseChannelLevels); 0, 43, 85, 128, 213, 255 when the ramps
  /// look ordinary. On the 2026-12-26 Sony run this predicted the other 7x7x7
  /// colours within 0.36 ΔE on average (max 1.7) with 37% fewer grid patches.
  map6,

  /// The same with a 7x7x7 grid: the finest, about 50 minutes.
  map7;

  /// The grid levels (8-bit codes, the same on every channel) of a colour map
  /// set before any per-run choice; empty for the others.
  List<int> get gridLevels => switch (this) {
    PatchSet.map5 => uniformGridLevels(5),
    PatchSet.map6 => defaultFineLevels,
    PatchSet.map7 => uniformGridLevels(7),
    _ => const [],
  };

  /// Grid points per channel for a colour map set; 0 for the others.
  int get gridSize => gridLevels.length;

  bool get isMap => gridSize > 0;

  /// True when the run reads the primaries' ramps first and picks the grid
  /// levels from them (Amendment 18 item 2).
  bool get choosesLevels => this == PatchSet.map6;

  /// The sets offered on set-up, in the order Left/Right cycles them.
  static const offered = [PatchSet.quick, PatchSet.full, PatchSet.map5, PatchSet.map6, PatchSet.map7];

  /// What a level-choosing set reads before the grid: the Full set plus each
  /// primary alone at the seven map7 codes. The others: all their patches.
  List<CalibrationPatch> get firstPatches {
    if (!choosesLevels) return patches;
    final first = PatchSet.full.patches;
    for (var c = 0; c < 3; c++) {
      first.addAll(gridPatchesNotIn(first, _axisOnly(c)));
    }
    return first;
  }

  List<CalibrationPatch> get patches {
    switch (this) {
      case PatchSet.quick:
        return [_grey(100), _grey(0), for (var p = 10; p <= 90; p += 10) _grey(p), ..._fullColours];
      case PatchSet.full:
        return [
          _grey(100),
          _grey(0),
          for (var p = 5; p <= 95; p += 5) _grey(p),
          for (final kind in const [PatchKind.redRamp, PatchKind.greenRamp, PatchKind.blueRamp])
            for (var p = 10; p <= 90; p += 10) _ramp(kind, p),
          ..._fullColours,
          ..._checkerPatches,
        ];
      case PatchSet.verify:
        return [_grey(100), _grey(0), for (var p = 10; p <= 90; p += 10) _grey(p), ..._fullColours, ..._checkerPatches];
      case PatchSet.map5:
      case PatchSet.map6:
      case PatchSet.map7:
        final first = choosesLevels ? firstPatches : PatchSet.full.patches;
        return [
          ...first,
          ...gridPatchesNotIn(first, [gridLevels, gridLevels, gridLevels]),
        ];
    }
  }

  /// Rough length, for the set-up screen: the meter is slower on dark patches,
  /// and each patch is read at least twice (Amendment 5).
  /// Grid patches are read once on a projector (Amendment 13). Times are from
  /// the theater's 7x7x7 run on 2026-12-26 plus the 1 s settle (Amendment 14):
  /// about 8.5 s a grid patch, 9 s for the rest.
  Duration get estimate {
    final all = patches;
    final grid = all.where((p) => p.kind == PatchKind.grid).length;
    return Duration(seconds: ((all.length - grid) * 9 + grid * 8.5).round() + 40);
  }
}

/// Grid point [i] of [n] as an 8-bit code (0 and 255 at the ends).
int gridCode(int i, int n) => _code(i / (n - 1));

/// The codes of an evenly spaced grid with [n] points per channel.
List<int> uniformGridLevels(int n) => [for (var i = 0; i < n; i++) gridCode(i, n)];

/// The seven codes the level choice starts from (the map7 levels).
final List<int> sevenLevels = uniformGridLevels(7);

/// The fine set's levels when the ramps look ordinary (Amendment 18): the
/// seven without 170, so the step up to full keeps 213, where the Sony in
/// BT.2020 stops getting brighter in red.
const List<int> defaultFineLevels = [0, 43, 85, 128, 213, 255];

/// The grid patch id for codes [r], [g], [b].
String gridId(int r, int g, int b) => 'grid-$r-$g-$b';

/// The codes in a grid patch id ([gridId]); null for other ids.
List<int>? gridIdCodes(String id) {
  final m = RegExp(r'^grid-(\d+)-(\d+)-(\d+)$').firstMatch(id);
  if (m == null) return null;
  return [for (var i = 1; i <= 3; i++) int.parse(m.group(i)!)];
}

/// Every point of an [n]x[n]x[n] grid, red changing fastest.
List<CalibrationPatch> gridPatches(int n) {
  final levels = uniformGridLevels(n);
  return gridPatchesAt([levels, levels, levels]);
}

/// Every point of the grid with [levels] codes per channel (red, green, blue),
/// red changing fastest.
List<CalibrationPatch> gridPatchesAt(List<List<int>> levels) => [
  for (final b in levels[2])
    for (final g in levels[1])
      for (final r in levels[0]) CalibrationPatch(gridId(r, g, b), PatchKind.grid, 0, [r, g, b]),
];

/// The grid points of [levels] that [have] doesn't already show (black, white
/// and the full colours are measured once, under their own ids).
List<CalibrationPatch> gridPatchesNotIn(List<CalibrationPatch> have, List<List<int>> levels) {
  final shown = {for (final patch in have) patch.codes.join('/')};
  return [
    for (final patch in gridPatchesAt(levels))
      if (!shown.contains(patch.codes.join('/'))) patch,
  ];
}

/// The levels that read channel [c] alone at the seven codes: [sevenLevels]
/// on [c], 0 on the others.
List<List<int>> _axisOnly(int c) => [
  for (var k = 0; k < 3; k++) k == c ? sevenLevels : const [0],
];

/// Window sizes the aim check tries, as a share of the screen's area.
const List<int> aimWindowSizes = [10, 18, 25, 50, 100];

/// Luminance weights (share of Y from linear R, G, B) for the two targets.
const List<double> rec709Luma = [0.2126, 0.7152, 0.0722];
const List<double> rec2020Luma = [0.2627, 0.6780, 0.0593];

/// The whole frame's average light, as a share of white, that every patch
/// keeps (Adrian 2026-12-22, plan 95 Amendment 2 option c). Film scenes sit
/// around this level; a constant average keeps screen-to-room-to-screen
/// reflections and any light-output tracking the same for every reading.
const double patchAverageLight = 0.20;

/// The grey code (0..255, same on all channels) for the surround of a patch
/// window, so the frame's average linear light stays [averageLight].
///
/// With window share w (0..1), the patch's linear light Lp and the surround's
/// Ls, the frame average is w*Lp + (1-w)*Ls. Solving for a constant average A:
///   Ls = (A - w*Lp) / (1 - w), clamped to 0..1.
/// Lp = weights . (code/255)^gamma (relative luminance for the target's
/// primaries); the surround code is round(255 * Ls^(1/gamma)). A patch brighter
/// than the average makes the surround darker, down to black (a large white
/// window can't be balanced, so the frame is a little above A then). A full
/// screen patch has no surround (0).
int constantLightSurround({
  required List<int> codes,
  required double windowPercent,
  required double gamma,
  List<double> lumaWeights = rec709Luma,
  double averageLight = patchAverageLight,
}) {
  final w = windowPercent.clamp(0, 100) / 100;
  if (w >= 1) return 0;
  var lp = 0.0;
  for (var i = 0; i < 3; i++) {
    lp += lumaWeights[i] * math.pow(codes[i].clamp(0, 255) / 255, gamma);
  }
  final ls = ((averageLight - w * lp) / (1 - w)).clamp(0.0, 1.0);
  return (255 * math.pow(ls, 1 / gamma)).round().clamp(0, 255);
}

/// A [width] x [height] PNG: the grey [surround] code (black by default), with
/// a centred window of [codes] covering [windowPercent] of the area.
Uint8List encodePatchPng({
  required List<int> codes,
  required double windowPercent,
  int surround = 0,
  int width = 1920,
  int height = 1080,
}) {
  final side = math.sqrt(windowPercent.clamp(1, 100) / 100);
  final ww = (width * side).round();
  final wh = (height * side).round();
  final x0 = (width - ww) ~/ 2;
  final y0 = (height - wh) ~/ 2;

  final stride = width * 3 + 1;
  final raw = Uint8List(stride * height);
  for (var y = 0; y < height; y++) {
    final row = y * stride;
    raw[row] = 0; // filter: none
    if (surround != 0) raw.fillRange(row + 1, row + stride, surround);
    if (y < y0 || y >= y0 + wh) continue;
    for (var x = x0; x < x0 + ww; x++) {
      final o = row + 1 + x * 3;
      raw[o] = codes[0];
      raw[o + 1] = codes[1];
      raw[o + 2] = codes[2];
    }
  }

  final out = BytesBuilder(copy: false)..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  final ihdr = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // bit depth
    ..setUint8(9, 2) // RGB
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);
  _chunk(out, 'IHDR', ihdr.buffer.asUint8List());
  _chunk(out, 'IDAT', Uint8List.fromList(ZLibCodec(level: 6).encode(raw)));
  _chunk(out, 'IEND', Uint8List(0));
  return out.toBytes();
}

void _chunk(BytesBuilder out, String type, Uint8List data) {
  final typeBytes = Uint8List.fromList(type.codeUnits);
  final len = ByteData(4)..setUint32(0, data.length);
  out
    ..add(len.buffer.asUint8List())
    ..add(typeBytes)
    ..add(data);
  var crc = _crcUpdate(0xFFFFFFFF, typeBytes);
  crc = _crcUpdate(crc, data) ^ 0xFFFFFFFF;
  final crcBytes = ByteData(4)..setUint32(0, crc);
  out.add(crcBytes.buffer.asUint8List());
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
  }
  return c;
});

int _crcUpdate(int crc, List<int> bytes) {
  var c = crc;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
  }
  return c;
}
