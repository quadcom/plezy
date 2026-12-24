import 'package:flutter/material.dart';

import '../../media/ids.dart';
import '../../media/media_item.dart';
import '../../services/scrub_preview_source.dart';
import '../../services/settings_service.dart' show EpisodePosterMode;
import '../../utils/media_image_helper.dart';
import '../../utils/provider_extensions.dart';
import '../optimized_media_image.dart';
import 'screensaver_slideshow.dart';

/// Where a screensaver's pictures come from (PLAN_SHA_106). The screensavers
/// take the first source that has pictures, in order:
///
/// 1. PlezyFin's sharp 1080p screensaver stills (plan 106 step 2, not built
///    yet: a `ScreensaverPictures` for them slots in first),
/// 2. the film's trick-play frames ([TrickplayScreensaverPictures]),
/// 3. its backdrops, else its poster ([artScreensaverPictures]).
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
