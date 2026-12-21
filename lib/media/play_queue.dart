import 'media_item.dart';

/// Client-only play queue used by Jellyfin and any backend without a
/// server-side queue concept.
class LocalPlayQueue {
  final List<MediaItem> items;
  final int? currentIndex;
  final bool shuffled;

  const LocalPlayQueue({required this.items, this.currentIndex, this.shuffled = false});
}
