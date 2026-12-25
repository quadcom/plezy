import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../media/ids.dart';
import '../../media/media_item.dart';
import '../../services/jellyfin_client.dart' show ScreensaverStill;
import '../../services/scrub_preview_source.dart';
import '../../services/settings_service.dart' show EpisodePosterMode;
import '../../utils/media_image_helper.dart';
import '../../utils/provider_extensions.dart';
import '../optimized_media_image.dart';
import 'screensaver_slideshow.dart';

/// Where a screensaver's pictures come from (PLAN_SHA_106). The screensavers
/// take the first source that has pictures. The paused screensaver:
///
/// 1. PlezyFin's sharp 1080p screensaver stills ([stillsScreensaverPictures],
///    plan 106 step 2), mixed with trick-play frames when only a few are
///    allowed,
/// 2. the film's trick-play frames ([TrickplayScreensaverPictures]),
/// 3. its backdrops, else its poster ([artScreensaverPictures]).
///
/// The idle screensaver (step 3, Adrian 2026-12-24) starts with the film's
/// fan art - every backdrop it has ([backdropScreensaverPictures]) - then the
/// stills, then trick-play frames, then the poster.
///
/// Each source also says how much softening suits it, so small trick-play
/// tiles get a light blur and full-size art stays sharp.
abstract class ScreensaverPictures {
  const ScreensaverPictures();

  /// How many pictures there are; 0 = this source has none.
  int get count;

  /// Gaussian blur for the slideshow, in logical pixels.
  double get blur;

  /// Picture [index] (0 first), filling its box.
  Widget build(BuildContext context, int index);
}

/// No pictures: the slideshow shows plain black.
class NoScreensaverPictures extends ScreensaverPictures {
  const NoScreensaverPictures();

  @override
  int get count => 0;

  @override
  double get blur => 0;

  @override
  Widget build(BuildContext context, int index) => const SizedBox.expand();
}

/// Trick-play frames at [times] (already spoiler-safe: the caller picks them).
class TrickplayScreensaverPictures extends ScreensaverPictures {
  const TrickplayScreensaverPictures(this.frames, this.times);

  final ScrubPreviewSource frames;
  final List<Duration> times;

  @override
  int get count => frames.isAvailable ? times.length : 0;

  /// Trick-play tiles are small (often 320 px wide) and shown full screen.
  @override
  double get blur => 1.5;

  @override
  Widget build(BuildContext context, int index) {
    final frame = frames.getFrame(times[index % times.length]);
    return frame == null ? const SizedBox.expand() : trickplaySlide(frame);
  }
}

/// The item's own art: [paths] shown full screen (cover).
class ArtScreensaverPictures extends ScreensaverPictures {
  const ArtScreensaverPictures(this.item, this.paths, {this.blur = 0});

  final MediaItem item;
  final List<String> paths;

  @override
  final double blur;

  @override
  int get count => paths.length;

  @override
  Widget build(BuildContext context, int index) => ScreensaverArtSlide(item: item, path: paths[index % paths.length]);
}

/// Backdrops (sharp) when the item has them, else its poster (softened, since
/// a portrait poster is cropped hard to fill the screen), else nothing.
ScreensaverPictures artScreensaverPictures(MediaItem item) {
  final backdrops = item.heroBackdropPaths;
  if (backdrops.isNotEmpty) return ArtScreensaverPictures(item, backdrops);
  final poster = item.posterThumb(mode: EpisodePosterMode.seasonPoster);
  if (poster != null) return ArtScreensaverPictures(item, [poster], blur: 6);
  return const NoScreensaverPictures();
}

/// Every backdrop (fan art) the item has, sharp; null when it has none (so the
/// next source is used). Paths come with the item's details: no extra calls.
ScreensaverPictures? backdropScreensaverPictures(MediaItem item) {
  final backdrops = item.heroBackdropPaths;
  return backdrops.isEmpty ? null : ArtScreensaverPictures(item, backdrops);
}

/// The first of [sources] that has pictures (nulls skipped), else none.
ScreensaverPictures firstScreensaverPictures(Iterable<ScreensaverPictures?> sources) {
  for (final s in sources) {
    if (s != null && s.count > 0) return s;
  }
  return const NoScreensaverPictures();
}

/// One piece of art filling the screen, through the image cache.
class ScreensaverArtSlide extends StatelessWidget {
  const ScreensaverArtSlide({super.key, required this.item, required this.path});

  final MediaItem item;
  final String path;

  @override
  Widget build(BuildContext context) {
    final client = context.tryGetMediaClientForServer(serverIdOrNull(item.serverId));
    return OptimizedMediaImage(
      client: client,
      imagePath: path,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      imageType: ImageType.art,
      placeholder: (_, _) => const SizedBox.expand(),
      errorWidget: (_, _, _) => const SizedBox.expand(),
    );
  }
}

/// Fewer allowed stills than this and trick-play frames are mixed in
/// (PLAN_SHA_106 step 2).
const int screensaverMinStills = 3;

/// One slide of a [MixedScreensaverPictures]: where it sits in the film, how
/// to draw it and how much to soften it.
class ScreensaverSlide {
  const ScreensaverSlide({required this.at, required this.builder, this.blur = 0});

  final Duration at;
  final WidgetBuilder builder;
  final double blur;
}

/// Slides that each carry their own softening (sharp stills next to soft
/// trick-play tiles), so the slideshow itself adds none.
class MixedScreensaverPictures extends ScreensaverPictures {
  const MixedScreensaverPictures(this.slides);

  final List<ScreensaverSlide> slides;

  @override
  int get count => slides.length;

  @override
  double get blur => 0;

  @override
  Widget build(BuildContext context, int index) {
    final slide = slides[index % slides.length];
    final child = slide.builder(context);
    if (slide.blur <= 0) return child;
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: slide.blur, sigmaY: slide.blur, tileMode: TileMode.clamp),
      child: child,
    );
  }
}

/// PlezyFin's stills for [item], spoiler-safe: only those before [before]
/// (the pause point, or the end of the idle screensaver's first quarter).
///
/// With [paused] the still nearest the pause point comes first, then the rest
/// in film order; otherwise film order. When fewer than
/// [screensaverMinStills] are allowed, the trick-play [frames] at [frameTimes]
/// (already inside the allowed window) are mixed in by time, skipping any
/// within 30 s of a still. No allowed stills at all -> null (use the next
/// source).
ScreensaverPictures? stillsScreensaverPictures({
  required MediaItem item,
  required List<ScreensaverStill> stills,
  required String Function(ScreensaverStill still) pathFor,
  required Duration before,
  bool paused = false,
  ScrubPreviewSource? frames,
  List<Duration> frameTimes = const [],
}) {
  final allowed = [
    for (final s in stills)
      if (s.position < before) s,
  ]..sort((a, b) => a.position.compareTo(b.position));
  if (allowed.isEmpty) return null;
  final slides = [
    for (final s in allowed)
      ScreensaverSlide(
        at: s.position,
        builder: (_) => ScreensaverArtSlide(item: item, path: pathFor(s)),
      ),
  ];
  if (allowed.length < screensaverMinStills && frames != null && frames.isAvailable) {
    const gap = Duration(seconds: 30);
    for (final t in frameTimes) {
      if (t >= before) continue;
      if (allowed.any((s) => (s.position - t).abs() < gap)) continue;
      slides.add(
        ScreensaverSlide(
          at: t,
          blur: 1.5,
          builder: (_) {
            final frame = frames.getFrame(t);
            return frame == null ? const SizedBox.expand() : trickplaySlide(frame);
          },
        ),
      );
    }
    slides.sort((a, b) => a.at.compareTo(b.at));
  }
  if (paused && slides.length > 1) {
    // The picture nearest the pause point first, then the rest in order.
    final last = slides.removeLast();
    slides.insert(0, last);
  }
  return MixedScreensaverPictures(List.unmodifiable(slides));
}
