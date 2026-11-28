import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Fades a row on the item page into the page colour where it slides under the
/// big poster in the top-right corner (local/plans/cast-row-cutoff.md).
///
/// The cover is only drawn while the poster really hangs over the row: at
/// least [minCover] of the row's height. Where the poster ends higher up (show
/// pages, TVs, tablets) the row runs to the window edge like any other row.
/// The check is made at paint time against the poster's own box, so it follows
/// layout changes (an expanded Overview, rows that load late) by itself.
///
/// [onTrailingInsetChanged] reports how much of the row's right side the cover
/// hides (0 when there is none), so the row can keep its highlighted card
/// left of it.
class PosterCover extends SingleChildRenderObjectWidget {
  const PosterCover({
    super.key,
    required this.posterKey,
    required this.posterLeft,
    required this.windowRight,
    required this.fadeWidth,
    required this.color,
    this.minCover = 0.5,
    this.onTrailingInsetChanged,
    required Widget super.child,
  });

  /// Key on the poster's box.
  final GlobalKey posterKey;

  /// The poster's left edge and the window's right edge, in window coordinates.
  final double posterLeft;
  final double windowRight;

  /// Width of the fade before the poster's left edge.
  final double fadeWidth;

  /// The page colour the row fades into.
  final Color color;

  /// Share of the row's height the poster must cover before the fade is drawn.
  final double minCover;

  final ValueChanged<double>? onTrailingInsetChanged;

  @override
  RenderPosterCover createRenderObject(BuildContext context) => RenderPosterCover(
    posterKey: posterKey,
    posterLeft: posterLeft,
    windowRight: windowRight,
    fadeWidth: fadeWidth,
    color: color,
    minCover: minCover,
    onTrailingInsetChanged: onTrailingInsetChanged,
  );

  @override
  void updateRenderObject(BuildContext context, RenderPosterCover renderObject) {
    renderObject
      ..posterKey = posterKey
      ..posterLeft = posterLeft
      ..windowRight = windowRight
      ..fadeWidth = fadeWidth
      ..color = color
      ..minCover = minCover
      ..onTrailingInsetChanged = onTrailingInsetChanged;
  }
}

class RenderPosterCover extends RenderProxyBox {
  RenderPosterCover({
    required GlobalKey posterKey,
    required double posterLeft,
    required double windowRight,
    required double fadeWidth,
    required Color color,
    required double minCover,
    this.onTrailingInsetChanged,
  }) {
    _posterKey = posterKey;
    _posterLeft = posterLeft;
    _windowRight = windowRight;
    _fadeWidth = fadeWidth;
    _color = color;
    _minCover = minCover;
  }

  late GlobalKey _posterKey;
  set posterKey(GlobalKey value) {
    if (value == _posterKey) return;
    _posterKey = value;
    markNeedsPaint();
  }

  late double _posterLeft;
  set posterLeft(double value) {
    if (value == _posterLeft) return;
    _posterLeft = value;
    markNeedsPaint();
  }

  late double _windowRight;
  set windowRight(double value) {
    if (value == _windowRight) return;
    _windowRight = value;
    markNeedsPaint();
  }

  late double _fadeWidth;
  set fadeWidth(double value) {
    if (value == _fadeWidth) return;
    _fadeWidth = value;
    markNeedsPaint();
  }

  late Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  late double _minCover;
  set minCover(double value) {
    if (value == _minCover) return;
    _minCover = value;
    markNeedsPaint();
  }

  ValueChanged<double>? onTrailingInsetChanged;

  /// The inset last reported, so a change is reported once.
  double _reportedInset = 0;

  /// Whether the poster covers enough of this row to draw the fade.
  @visibleForTesting
  bool get covered => _trailingInset() > 0;

  /// How much of the row's width (from its right edge) the cover hides; 0 when
  /// the poster does not hang over the row.
  double _trailingInset() {
    if (!hasSize || size.height <= 0 || !attached) return 0;
    final poster = _posterKey.currentContext?.findRenderObject();
    if (poster is! RenderBox || !poster.attached || !poster.hasSize) return 0;
    final posterBottom = poster.localToGlobal(Offset(0, poster.size.height)).dy;
    final origin = localToGlobal(Offset.zero);
    final share = (posterBottom - origin.dy) / size.height;
    if (share < _minCover) return 0;
    final fadeLeft = _posterLeft - _fadeWidth - origin.dx;
    if (fadeLeft >= size.width) return 0;
    return size.width - fadeLeft.clamp(0.0, size.width);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final inset = _trailingInset();
    if (inset > 0) {
      final origin = localToGlobal(Offset.zero);
      final fadeLeft = _posterLeft - _fadeWidth - origin.dx;
      final right = _windowRight - origin.dx;
      if (right > fadeLeft) {
        final rect = Rect.fromLTRB(offset.dx + fadeLeft, offset.dy, offset.dx + right, offset.dy + size.height);
        final solidFrom = (_fadeWidth / rect.width).clamp(0.0, 1.0);
        final paint = Paint()
          ..shader = LinearGradient(
            colors: [_color.withValues(alpha: 0), _color],
            stops: [0, solidFrom],
          ).createShader(rect);
        context.canvas.drawRect(rect, paint);
      }
    }
    if (inset != _reportedInset) {
      _reportedInset = inset;
      final report = onTrailingInsetChanged;
      if (report != null) {
        SchedulerBinding.instance.addPostFrameCallback((_) => report(inset));
      }
    }
  }
}
