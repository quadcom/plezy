import 'dart:async';

import 'package:flutter/material.dart';

import '../../i18n/strings.g.dart';
import '../../media/media_item.dart';
import '../../media/media_kind.dart';
import '../../screens/old_school/old_school_overlays.dart' show oldSchoolRunLength;
import '../../utils/formatters.dart';
import '../corner_band.dart' show cornerAmber, cornerTextBase;
import 'screensaver_frames.dart';

/// Text whose characters roll like an odometer when they change (a NumberFlow
/// look rebuilt in Flutter, PLAN_SHA_102): each character slides in from above
/// while the old one slides out. Characters are keyed by their place from the
/// right, so "9:59" -> "10:00" rolls only what changed.
class ScreensaverRollingText extends StatelessWidget {
  const ScreensaverRollingText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final chars = text.split('');
    final s = (style ?? DefaultTextStyle.of(context).style).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < chars.length; i++)
          ClipRect(
            key: ValueKey('c${chars.length - i}'),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final incoming = child.key == ValueKey(chars[i]);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: incoming ? const Offset(0, -0.6) : const Offset(0, 0.6),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(chars[i], key: ValueKey(chars[i]), style: s),
            ),
          ),
      ],
    );
  }
}

/// Text shadow for screensaver text over a picture (layout A, PLAN_SHA_106):
/// a soft wide shadow plus a tight one, so it reads on bright frames too.
List<Shadow> screensaverTextShadows(double s) => [
  Shadow(color: const Color(0xD9000000), blurRadius: 6 * s, offset: Offset(0, 1 * s)),
  const Shadow(color: Color(0xE6000000), blurRadius: 2),
];

/// The screensaver's details, layout A (Adrian 2026-12-24, PLAN_SHA_106 /
/// paused-screensaver.md Amendment 1): no box and no poster, so the picture
/// shows; right-aligned text for the bottom-right corner, over a
/// [ScreensaverCornerFade]. Title (a show's name with "S2 · E5 · Name" under it
/// for an episode), "year · rating · run length", then either the paused
/// [progress] (a thin line with Played, Left and Ends at) or the idle [note]
/// ("45 min left") and [hint] ("OK: open this film").
///
/// Sized from the screen width (a 960-wide design: 44 px title at 1080p), so
/// it reads the same on a TV, a projector and a desktop window.
class ScreensaverInfoCard extends StatefulWidget {
  const ScreensaverInfoCard({
    super.key,
    required this.item,
    this.progress,
    this.clock = DateTime.now,
    this.note,
    this.hint,
  });

  final MediaItem item;
  final ScreensaverProgress? progress;
  final String? note;
  final String? hint;

  /// Seam for tests; the "Ends at" time is worked out from it.
  final DateTime Function() clock;

  @override
  State<ScreensaverInfoCard> createState() => _ScreensaverInfoCardState();
}

class _ScreensaverInfoCardState extends State<ScreensaverInfoCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // "Ends at" moves forward while paused; a check every 15 s keeps it right
    // to the minute without rebuilding every frame.
    if (widget.progress != null) {
      _tick = Timer.periodic(const Duration(seconds: 15), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final width = MediaQuery.sizeOf(context).width;
    final s = (width / 960).clamp(0.5, 3.0);
    final shadows = screensaverTextShadows(s);
    final episode = item.kind == MediaKind.episode;
    final headline = episode ? (item.grandparentTitle ?? item.title ?? '') : (item.title ?? '');
    final episodeLine = episode ? screensaverEpisodeLine(item) : null;
    final details = [
      if (!episode && item.year != null) '${item.year}',
      if ((item.durationMs ?? 0) >= 60000) oldSchoolRunLength(Duration(milliseconds: item.durationMs!)),
      if (item.contentRating?.isNotEmpty ?? false) item.contentRating!,
    ].join(' · ');
    final progress = widget.progress;

    return cornerTextBase(
      context,
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 380 * s),
        child: Column(
          key: const ValueKey('screensaver_details'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              headline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22 * s,
                fontWeight: FontWeight.w600,
                height: 1.1,
                shadows: shadows,
              ),
            ),
            if (episodeLine != null)
              Padding(
                padding: EdgeInsets.only(top: 3 * s),
                child: Text(
                  episodeLine,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13 * s,
                    fontWeight: FontWeight.w600,
                    shadows: shadows,
                  ),
                ),
              ),
            if (details.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4 * s),
                child: Text(
                  details,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11 * s,
                    letterSpacing: 0.15 * s,
                    shadows: shadows,
                  ),
                ),
              ),
            if (widget.note != null)
              Padding(
                padding: EdgeInsets.only(top: 6 * s),
                child: Text(
                  widget.note!,
                  style: TextStyle(color: cornerAmber, fontSize: 11 * s, fontWeight: FontWeight.w700, shadows: shadows),
                ),
              ),
            if (widget.hint != null)
              Padding(
                padding: EdgeInsets.only(top: 5 * s),
                child: Text(
                  widget.hint!,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11 * s, shadows: shadows),
                ),
              ),
            if (progress != null && progress.hasDuration) ...[
              SizedBox(height: 7 * s),
              SizedBox(
                width: 230 * s,
                child: _ProgressBar(fraction: progress.fraction, scale: s),
              ),
              SizedBox(height: 5 * s),
              _Times(progress: progress, now: widget.clock(), scale: s, shadows: shadows),
            ],
          ],
        ),
      ),
    );
  }
}

/// "S2 · E5 · The Name", or as much of it as the episode has.
String? screensaverEpisodeLine(MediaItem item) {
  final parts = [
    if (item.parentIndex != null) 'S${item.parentIndex}',
    if (item.index != null) 'E${item.index}',
    if (item.title?.isNotEmpty ?? false) item.title!,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// The soft dark fade behind the bottom-right text (layout A): darkest in the
/// corner ([strength], 0-1), half as dark 45% of the way out, clear by 75%,
/// on an ellipse 60% of the screen wide and 55% high. Nothing else is dimmed,
/// so the rest of the picture shows as it is. Static: it never animates.
class ScreensaverCornerFade extends StatelessWidget {
  const ScreensaverCornerFade({super.key, this.strength = 0.7});

  final double strength;

  @override
  Widget build(BuildContext context) {
    final a = strength.clamp(0.0, 1.0);
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) return const SizedBox.shrink();
          // A circle of radius 0.55 * height, stretched sideways to 0.6 * width.
          final stretch = (0.6 * w) / (0.55 * h);
          return Transform(
            alignment: Alignment.bottomRight,
            transform: Matrix4.diagonal3Values(stretch, 1, 1),
            child: DecoratedBox(
              key: const ValueKey('screensaver_corner_fade'),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.bottomRight,
                  radius: 0.55 * h / (w < h ? w : h),
                  colors: [
                    Colors.black.withValues(alpha: a),
                    Colors.black.withValues(alpha: a * 0.55),
                    Colors.black.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.45, 0.75],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction, required this.scale});

  final double fraction;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2 * scale,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0x38FFFFFF)),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: fraction.clamp(0.0, 1.0),
            child: const ColoredBox(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Times extends StatelessWidget {
  const _Times({required this.progress, required this.now, required this.scale, required this.shadows});

  final ScreensaverProgress progress;
  final DateTime now;
  final double scale;
  final List<Shadow> shadows;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final label = TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11 * s, shadows: shadows);
    final value = TextStyle(color: Colors.white, fontSize: 11 * s, fontWeight: FontWeight.w700, shadows: shadows);
    Widget cell(String name, String v) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$name ', style: label),
        ScreensaverRollingText(v, style: value),
      ],
    );
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 14 * s,
      runSpacing: 4 * s,
      children: [
        cell(t.screensaver.played, formatDurationTimestamp(progress.played)),
        cell(t.screensaver.left, formatDurationTimestamp(progress.left)),
        cell(t.screensaver.endsAt, formatClockTime(progress.endsAt(now), is24Hour: is24)),
      ],
    );
  }
}

/// The clock for the top-right corner (layout A: light weight, no box).
class ScreensaverCornerClock extends StatefulWidget {
  const ScreensaverCornerClock({super.key, this.clock = DateTime.now});

  final DateTime Function() clock;

  @override
  State<ScreensaverCornerClock> createState() => _ScreensaverCornerClockState();
}

class _ScreensaverCornerClockState extends State<ScreensaverCornerClock> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).width / 960).clamp(0.5, 3.0);
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    return cornerTextBase(
      context,
      ScreensaverRollingText(
        formatClockTime(widget.clock(), is24Hour: is24),
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.85),
          fontSize: 15 * s,
          fontWeight: FontWeight.w300,
          shadows: screensaverTextShadows(s),
        ),
      ),
    );
  }
}

/// The small letter-spaced "PAUSED" for the top-left corner (layout A).
class ScreensaverCornerLabel extends StatelessWidget {
  const ScreensaverCornerLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).width / 960).clamp(0.5, 3.0);
    return cornerTextBase(
      context,
      Text(
        text.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.75),
          fontSize: 9 * s,
          letterSpacing: 2 * s,
          shadows: screensaverTextShadows(s),
        ),
      ),
    );
  }
}
