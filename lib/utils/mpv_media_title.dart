import '../media/media_item.dart';
import '../media/media_kind.dart';

/// Name mpv reports as `media-title` when nothing better is known.
const String mpvFallbackMediaTitle = 'Plezy';

/// The plain title mpv shows for [item] (`force-media-title`).
///
/// mpv hands `media-title` to the OS as the audio session / stream name
/// (Windows WASAPI, PulseAudio, PipeWire). Unset, it falls back to the file
/// name, which for a stream is the URL with its ApiKey, so every open sets
/// one of these instead. Never includes an address.
String mpvMediaTitle(MediaItem? item) {
  if (item == null) return mpvFallbackMediaTitle;
  final title = item.title?.trim() ?? '';
  if (item.kind == MediaKind.episode) {
    final show = item.grandparentTitle?.trim() ?? '';
    final season = item.parentIndex;
    final episode = item.index;
    final code = (season != null && episode != null)
        ? 'S${season.toString().padLeft(2, '0')}E${episode.toString().padLeft(2, '0')}'
        : '';
    final parts = [show, code, title].where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? mpvFallbackMediaTitle : parts.join(' - ');
  }
  if (title.isEmpty) return mpvFallbackMediaTitle;
  final year = item.year;
  if (item.kind == MediaKind.movie && year != null) return '$title ($year)';
  return title;
}
