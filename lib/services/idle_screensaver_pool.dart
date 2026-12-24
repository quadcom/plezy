import 'dart:math';

import '../media/ids.dart';
import '../media/media_item.dart';
import '../media/media_kind.dart';
import '../utils/global_key_utils.dart';

/// Which films the idle screensaver shows, in order (PLAN_SHA_103): films in
/// Continue Watching first, then recently added films, then random unwatched
/// films. Films only (no shows or episodes for now, Adrian 2026-12-23), each
/// once, never from a hidden library. Parental limits are the server's: it
/// leaves out what the signed-in user may not see.
List<MediaItem> buildIdleScreensaverPool({
  required Iterable<MediaItem> continueWatching,
  required Iterable<MediaItem> recentlyAdded,
  required Iterable<MediaItem> randomUnwatched,
  Set<String> hiddenLibraryKeys = const {},
}) {
  final seen = <String>{};
  final out = <MediaItem>[];
  void addAll(Iterable<MediaItem> items, {bool unwatchedOnly = false}) {
    for (final item in items) {
      if (item.kind != MediaKind.movie) continue;
      if (unwatchedOnly && item.isWatched) continue;
      if (isInHiddenLibrary(item, hiddenLibraryKeys)) continue;
      if (!seen.add(item.globalKey)) continue;
      out.add(item);
    }
  }

  addAll(continueWatching);
  addAll(recentlyAdded);
  addAll(randomUnwatched, unwatchedOnly: true);
  return out;
}

/// Whether [item] sits in one of [hiddenLibraryKeys] (library global keys).
bool isInHiddenLibrary(MediaItem item, Set<String> hiddenLibraryKeys) {
  final libraryId = item.libraryId;
  final serverId = item.serverId;
  if (libraryId == null || serverId == null || hiddenLibraryKeys.isEmpty) return false;
  return hiddenLibraryKeys.contains(buildGlobalKey(ServerId(serverId), libraryId));
}

/// Walks a pool in order with no repeats; when it runs out it starts over with
/// the same films shuffled, so a long night doesn't loop in the same order.
class IdleScreensaverCursor {
  IdleScreensaverCursor(List<MediaItem> pool, {Random? random}) : _items = List.of(pool), _random = random ?? Random();

  final List<MediaItem> _items;
  final Random _random;
  int _next = 0;

  int get length => _items.length;

  /// The next film, or null when the pool is empty.
  MediaItem? next() {
    if (_items.isEmpty) return null;
    if (_next >= _items.length) {
      final last = _items.last;
      _items.shuffle(_random);
      // Don't show the same film twice in a row across the wrap.
      if (_items.length > 1 && identical(_items.first, last)) {
        _items.add(_items.removeAt(0));
      }
      _next = 0;
    }
    return _items[_next++];
  }
}

/// The part of a film the idle screensaver's frames come from: the first
/// quarter (no spoilers), and no further than the first trick-play sheet covers
/// ([firstSheetSpan]) so each film costs one sheet download.
Duration idleScreensaverFrameWindow({required Duration duration, Duration? firstSheetSpan}) {
  var end = duration * 0.25;
  if (firstSheetSpan != null && firstSheetSpan > Duration.zero && firstSheetSpan < end) end = firstSheetSpan;
  return end < Duration.zero ? Duration.zero : end;
}
