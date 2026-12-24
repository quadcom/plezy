import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../services/scrub_preview_source.dart';
import '../video_controls/widgets/timeline_slider.dart' show ScrubFrameView;

/// A full-screen slideshow for screensavers (PLAN_SHA_102, reused by
/// PLAN_SHA_103): one slide every [interval], cross-fading over [fade], each
/// with a slow Ken Burns pan and zoom, softened by [blur] and dimmed by [dim]
/// so text on top stays readable and small trick-play tiles don't look harsh.
///
/// Slides come from [slideBuilder] (index 0 first): trick-play frames through
/// [trickplaySlide], or any image. With [slideCount] 0 it is plain black.
class ScreensaverSlideshow extends StatefulWidget {
  const ScreensaverSlideshow({
    super.key,
    required this.slideCount,
    required this.slideBuilder,
    this.interval = const Duration(seconds: 8),
    this.fade = const Duration(milliseconds: 1600),
    this.dim = 0.55,
    this.blur = 2.5,
    this.preloadLead = const Duration(seconds: 3),
  });

  final int slideCount;
  final Widget Function(BuildContext context, int index) slideBuilder;
  final Duration interval;
  final Duration fade;

  /// 0 = no dimming, 1 = black.
  final double dim;

  /// Gaussian blur sigma in logical pixels; 0 = sharp.
  final double blur;

  /// How long before a cross-fade the next slide is built off screen, so a
  /// picture that comes over the network (PlezyFin's stills, art) has loaded
  /// by the time it fades in. One slide ahead only.
  final Duration preloadLead;

  @override
  State<ScreensaverSlideshow> createState() => _ScreensaverSlideshowState();
}

class _ScreensaverSlideshowState extends State<ScreensaverSlideshow> {
  Timer? _timer;
  Timer? _preloadTimer;
  int _index = 0;
  bool _preloading = false;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void didUpdateWidget(ScreensaverSlideshow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interval != widget.interval || oldWidget.slideCount != widget.slideCount) {
      if (_index >= widget.slideCount) _index = 0;
      _restart();
    }
  }

  void _restart() {
    _timer?.cancel();
    _timer = null;
    _preloadTimer?.cancel();
    _preloadTimer = null;
    _preloading = false;
    if (widget.slideCount < 2) return;
    _schedulePreload();
    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted) return;
      setState(() {
        _index = (_index + 1) % widget.slideCount;
        _preloading = false;
      });
      _schedulePreload();
    });
  }

  void _schedulePreload() {
    _preloadTimer?.cancel();
    final wait = widget.interval - widget.preloadLead;
    _preloadTimer = Timer(wait.isNegative ? Duration.zero : wait, () {
      if (mounted) setState(() => _preloading = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _preloadTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    Widget slide = const SizedBox.expand();
    if (widget.slideCount > 0) {
      slide = KeyedSubtree(
        key: ValueKey<int>(_index),
        child: _KenBurns(
          index: _index,
          duration: widget.interval + widget.fade,
          still: reduce,
          child: widget.slideBuilder(context, _index),
        ),
      );
    }
    Widget layer = AnimatedSwitcher(
      duration: reduce ? Duration.zero : widget.fade,
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: slide,
    );
    if (widget.blur > 0) {
      layer = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: widget.blur, sigmaY: widget.blur, tileMode: TileMode.clamp),
        child: layer,
      );
    }
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The next slide, built off screen and never painted, so its
          // picture is already loaded when it fades in.
          if (_preloading && widget.slideCount > 1)
            Offstage(
              child: TickerMode(
                enabled: false,
                child: KeyedSubtree(
                  key: ValueKey<String>('preload_${(_index + 1) % widget.slideCount}'),
                  child: widget.slideBuilder(context, (_index + 1) % widget.slideCount),
                ),
              ),
            ),
          ClipRect(child: layer),
          if (widget.dim > 0) ColoredBox(color: Colors.black.withValues(alpha: widget.dim.clamp(0.0, 1.0))),
        ],
      ),
    );
  }
}

/// One slide's slow zoom (1.04 -> 1.14) and drift, a different direction per
/// [index] so consecutive slides don't all move the same way.
class _KenBurns extends StatefulWidget {
  const _KenBurns({required this.index, required this.duration, required this.still, required this.child});

  final int index;
  final Duration duration;
  final bool still;
  final Widget child;

  @override
  State<_KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<_KenBurns> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  static const _paths = <(Alignment, Alignment)>[
    (Alignment(-0.6, -0.4), Alignment(0.6, 0.3)),
    (Alignment(0.6, 0.4), Alignment(-0.5, -0.3)),
    (Alignment(0.5, -0.5), Alignment(-0.4, 0.5)),
    (Alignment(-0.5, 0.5), Alignment(0.5, -0.4)),
  ];

  @override
  void initState() {
    super.initState();
    if (!widget.still) unawaited(_c.forward());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.still) return widget.child;
    final (from, to) = _paths[widget.index % _paths.length];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return Transform.scale(scale: 1.04 + 0.10 * t, alignment: Alignment.lerp(from, to, t)!, child: child);
      },
      child: widget.child,
    );
  }
}

/// A trick-play frame filling its box (cover), for [ScreensaverSlideshow].
/// Laid out at the tile's own pixel width, so the sheet is decoded at full
/// size and only scaled up once, by the cover fit.
Widget trickplaySlide(ScrubFrame frame) {
  final aspect = frame.aspectRatio <= 0 ? 16 / 9 : frame.aspectRatio;
  final width = switch (frame) {
    SheetScrubFrame(:final sourceTileSize) when sourceTileSize.width > 0 => sourceTileSize.width,
    _ => 320.0,
  };
  return ClipRect(
    child: FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: width,
        height: width / aspect,
        child: ScrubFrameView(frame: frame),
      ),
    ),
  );
}
