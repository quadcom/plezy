import 'dart:async';

import 'package:flutter/material.dart';

import '../../i18n/strings.g.dart';
import '../../media/ids.dart';
import '../../media/media_item.dart';
import '../../media/media_kind.dart';
import '../../screens/old_school/old_school_overlays.dart' show oldSchoolRunLength;
import '../../services/settings_service.dart' show EpisodePosterMode;
import '../../utils/formatters.dart';
import '../../utils/provider_extensions.dart';
import '../corner_band.dart' show cornerAmber, cornerTextBase;
import '../optimized_media_image.dart';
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

/// The screensaver's info card (PLAN_SHA_102, reused by PLAN_SHA_103): the
/// item's poster on the left; on the right its title (a show's name with
/// "S2 · E5 · Name" under it for an episode), year, rating and run length, and
/// when [progress] is given a bar with Played, Left and Ends at. House overlay
/// style: square corners, app dark, amber title like the poster corner.
///
/// Sized from the screen width (a 960-wide design), so it reads the same on a
/// TV, a projector and a desktop window.
class ScreensaverInfoCard extends StatefulWidget {
  const ScreensaverInfoCard({
    super.key,
    required this.item,
    this.progress,
    this.clock = DateTime.now,
    this.showGenres = false,
    this.showPlot = false,
    this.note,
    this.hint,
  });

  final MediaItem item;
  final ScreensaverProgress? progress;

  /// The idle screensaver (PLAN_SHA_103) adds the genres line, a two-line plot,
  /// a short [note] ("45 min left") and a [hint] ("OK: open").
  final bool showGenres;
  final bool showPlot;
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
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && widget.progress != null) setState(() {});
    });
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
    final episode = item.kind == MediaKind.episode;
    final headline = episode ? (item.grandparentTitle ?? item.title ?? '') : (item.title ?? '');
    final episodeLine = episode ? screensaverEpisodeLine(item) : null;
    final details = [
      if (!episode && item.year != null) '${item.year}',
      if (item.contentRating?.isNotEmpty ?? false) item.contentRating!,
      if ((item.durationMs ?? 0) >= 60000) oldSchoolRunLength(Duration(milliseconds: item.durationMs!)),
    ].join(' · ');
    final posterPath = item.posterThumb(mode: EpisodePosterMode.seasonPoster);
    final fallbackPath = item.posterThumbFallback(mode: EpisodePosterMode.seasonPoster);
    final progress = widget.progress;

    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          headline,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: cornerAmber, fontSize: 30 * s, fontWeight: FontWeight.w800, height: 1.12),
        ),
        if (episodeLine != null)
          Padding(
            padding: EdgeInsets.only(top: 4 * s),
            child: Text(
              episodeLine,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white, fontSize: 22 * s, fontWeight: FontWeight.w700, height: 1.2),
            ),
          ),
        if (details.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 6 * s),
            child: Text(
              details,
              style: TextStyle(color: Colors.white70, fontSize: 16 * s),
            ),
          ),
        if (widget.showGenres && (item.genres?.isNotEmpty ?? false))
          Padding(
            padding: EdgeInsets.only(top: 4 * s),
            child: Text(
              item.genres!.take(3).join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white60, fontSize: 15 * s),
            ),
          ),
        if (widget.showPlot && (item.summary?.trim().isNotEmpty ?? false))
          Padding(
            padding: EdgeInsets.only(top: 10 * s),
            child: Text(
              item.summary!.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white, fontSize: 16 * s, height: 1.3),
            ),
          ),
        if (widget.note != null)
          Padding(
            padding: EdgeInsets.only(top: 10 * s),
            child: Text(
              widget.note!,
              style: TextStyle(color: cornerAmber, fontSize: 15 * s, fontWeight: FontWeight.w700),
            ),
          ),
        if (widget.hint != null)
          Padding(
            padding: EdgeInsets.only(top: 10 * s),
            child: Text(
              widget.hint!,
              style: TextStyle(color: Colors.white54, fontSize: 13 * s),
            ),
          ),
        if (progress != null && progress.hasDuration) ...[
          SizedBox(height: 18 * s),
          _ProgressBar(fraction: progress.fraction, scale: s),
          SizedBox(height: 12 * s),
          _Times(progress: progress, now: widget.clock(), scale: s),
        ],
      ],
    );

    return cornerTextBase(
      context,
      Container(
        constraints: BoxConstraints(maxWidth: 640 * s),
        padding: EdgeInsets.all(20 * s),
        color: const Color(0xE6101010),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (posterPath != null) ...[
              SizedBox(
                width: 140 * s,
                height: 210 * s,
                child: _Poster(item: item, path: posterPath, fallback: fallbackPath),
              ),
              SizedBox(width: 22 * s),
            ],
            Flexible(child: text),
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

class _Poster extends StatelessWidget {
  const _Poster({required this.item, required this.path, required this.fallback});

  final MediaItem item;
  final String path;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final client = context.tryGetMediaClientForServer(serverIdOrNull(item.serverId));
    Widget image(String p, {Widget Function(BuildContext, String, dynamic)? errorWidget}) => OptimizedMediaImage(
      client: client,
      imagePath: p,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, _) => const ColoredBox(color: Color(0xFF1C1C1C)),
      errorWidget: errorWidget ?? (_, _, _) => const ColoredBox(color: Color(0xFF1C1C1C)),
    );
    final f = fallback;
    return image(path, errorWidget: f == null ? null : (context, _, _) => image(f));
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction, required this.scale});

  final double fraction;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 5 * scale,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0x33FFFFFF)),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: fraction.clamp(0.0, 1.0),
            child: const ColoredBox(color: cornerAmber),
          ),
        ],
      ),
    );
  }
}

class _Times extends StatelessWidget {
  const _Times({required this.progress, required this.now, required this.scale});

  final ScreensaverProgress progress;
  final DateTime now;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final label = TextStyle(color: Colors.white60, fontSize: 13 * s, letterSpacing: 0.6 * s);
    final value = TextStyle(color: Colors.white, fontSize: 22 * s, fontWeight: FontWeight.w700, height: 1.15);
    Widget cell(String name, String v) => Padding(
      padding: EdgeInsets.only(right: 30 * s),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name.toUpperCase(), style: label),
          SizedBox(height: 2 * s),
          ScreensaverRollingText(v, style: value),
        ],
      ),
    );
    return Wrap(
      runSpacing: 8 * s,
      children: [
        cell(t.screensaver.played, formatDurationTimestamp(progress.played)),
        cell(t.screensaver.left, formatDurationTimestamp(progress.left)),
        cell(t.screensaver.endsAt, formatClockTime(progress.endsAt(now), is24Hour: is24)),
      ],
    );
  }
}

/// The top-right corner: a small label (e.g. "Paused") over the clock.
class ScreensaverCornerClock extends StatefulWidget {
  const ScreensaverCornerClock({super.key, this.label, this.clock = DateTime.now});

  final String? label;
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
    final label = widget.label;
    return cornerTextBase(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (label != null)
            Text(
              label.toUpperCase(),
              style: TextStyle(
                color: cornerAmber,
                fontSize: 14 * s,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2 * s,
              ),
            ),
          ScreensaverRollingText(
            formatClockTime(widget.clock(), is24Hour: is24),
            style: TextStyle(color: Colors.white, fontSize: 28 * s, fontWeight: FontWeight.w300),
          ),
        ],
      ),
    );
  }
}
