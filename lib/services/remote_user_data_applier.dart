import 'dart:async';

import '../media/ids.dart';
import '../media/media_item.dart';
import '../media/media_kind.dart';
import '../utils/app_logger.dart';
import '../utils/global_key_utils.dart';
import '../utils/watch_state_notifier.dart';
import 'jellyfin_api_cache.dart';
import 'library_events/remote_user_data_events.dart';

/// Turns another device's watch changes ([RemoteUserDataEvents]) into
/// watch-state patches, so every open page, poster and the home rows show
/// them without a refetch (local/plans/watched-on-other-tv.md).
///
/// Films and episodes only. A patch on a season or series would reach every
/// episode under it, and the server sends parents with `Played: false` while
/// any episode is unwatched; pages showing a container's counts refetch that
/// item from [RemoteUserDataEvents] themselves.
class RemoteUserDataApplier {
  RemoteUserDataApplier({
    required this.isPlayingHere,
    Future<MediaItem?> Function(String cacheServerId, String itemId)? lookupCached,
    RemoteUserDataEvents? events,
    WatchStateNotifier? notifier,
  }) : _lookupCached = lookupCached ?? _lookupJellyfinCache,
       _events = events ?? RemoteUserDataEvents.instance,
       _notifier = notifier ?? WatchStateNotifier();

  /// True for the item this device is playing now: its own player owns that
  /// item's state, and the server's echo must not fight the live position.
  final bool Function(String globalKey) isPlayingHere;

  final Future<MediaItem?> Function(String cacheServerId, String itemId) _lookupCached;
  final RemoteUserDataEvents _events;
  final WatchStateNotifier _notifier;
  StreamSubscription<RemoteUserDataChange>? _subscription;

  static RemoteUserDataApplier? _running;

  /// Starts the app-wide applier once.
  static void start({required bool Function(String globalKey) isPlayingHere}) {
    _running ??= RemoteUserDataApplier(isPlayingHere: isPlayingHere)..listen();
  }

  void listen() {
    _subscription ??= _events.changes.listen((change) => unawaited(apply(change)));
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  static Future<MediaItem?> _lookupJellyfinCache(String cacheServerId, String itemId) async {
    try {
      return await JellyfinApiCache.instance.getMetadata(ServerId(cacheServerId), itemId);
    } catch (_) {
      return null;
    }
  }

  Future<void> apply(RemoteUserDataChange change) async {
    for (final entry in change.entries) {
      if (entry.isContainer) continue;
      if (isPlayingHere(buildGlobalKey(change.serverId, entry.itemId))) continue;
      // The cache gives the parent chain (so a show page holding the episode
      // hears it) and a second check that this really is a film or episode.
      final cached = await _lookupCached(change.cacheServerId, entry.itemId);
      if (cached != null && !_isLeaf(cached)) continue;
      final WatchStateChangeType type;
      if (entry.positionMs > 0) {
        type = WatchStateChangeType.progressUpdate;
      } else {
        type = entry.played ? WatchStateChangeType.watched : WatchStateChangeType.unwatched;
      }
      appLogger.d('RemoteUserData: ${entry.itemId} $type at ${entry.positionMs} ms');
      _notifier.notify(
        WatchStateEvent(
          itemId: entry.itemId,
          serverId: change.serverId,
          cacheServerId: change.cacheServerId,
          changeType: type,
          parentChain: cached?.parentChain ?? const [],
          viewOffset: type == WatchStateChangeType.progressUpdate ? entry.positionMs : null,
          isNowWatched: switch (type) {
            WatchStateChangeType.watched => true,
            WatchStateChangeType.unwatched => false,
            _ => null,
          },
          librarySectionID: cached?.libraryId,
          // The server already holds this state, so a later fresh read may
          // replace the patch.
          serverAcknowledged: true,
        ),
      );
    }
  }

  static bool _isLeaf(MediaItem item) => item.kind.isPlayable || item.kind == MediaKind.unknown;
}
