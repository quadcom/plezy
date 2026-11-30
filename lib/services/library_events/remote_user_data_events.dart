import 'dart:async';

import '../../media/ids.dart';

/// One entry of a MediaBrowser `UserDataChanged` message: the server's new
/// watch state for one item of this user (local/plans/watched-on-other-tv.md).
///
/// The server sends one when a playback starts or stops, or an item is marked
/// played/unplayed, on any device of the user; never for in-play progress
/// saves. Each changed item also brings its parents (season, series, box set).
class RemoteUserData {
  const RemoteUserData({
    required this.itemId,
    required this.played,
    required this.positionMs,
    required this.isContainer,
  });

  final String itemId;
  final bool played;

  /// Resume point in milliseconds; 0 when there is none.
  final int positionMs;

  /// A season, series, box set or other folder. Only containers carry
  /// `UnplayedItemCount`; a film or an episode never does (checked on
  /// PlezyFin 2026-11-29).
  final bool isContainer;

  static RemoteUserData? fromJson(Object? json) {
    if (json is! Map) return null;
    final itemId = json['ItemId'];
    if (itemId is! String || itemId.isEmpty) return null;
    final played = json['Played'];
    final ticks = json['PlaybackPositionTicks'];
    return RemoteUserData(
      itemId: itemId,
      played: played == true,
      positionMs: ticks is num && ticks > 0 ? ticks ~/ 10000 : 0,
      isContainer: json.containsKey('UnplayedItemCount'),
    );
  }

  /// Every usable entry of a `UserDataChanged` message's `Data`.
  static List<RemoteUserData> listFromMessage(Object? data) {
    if (data is! Map) return const [];
    final list = data['UserDataList'];
    if (list is! List) return const [];
    return [for (final entry in list) ?RemoteUserData.fromJson(entry)];
  }
}

/// A batch of [RemoteUserData] from one server's socket, or ([resync]) a
/// reconnect after the socket was down, when changes may have been missed.
class RemoteUserDataChange {
  const RemoteUserDataChange({
    required this.serverId,
    required this.cacheServerId,
    this.entries = const [],
    this.resync = false,
  });

  final ServerId serverId;

  /// The user-scoped id the client keys its cache and watch patches with.
  final String cacheServerId;
  final List<RemoteUserData> entries;
  final bool resync;

  Set<String> get itemIds => {for (final e in entries) e.itemId};
}

/// App-wide channel for [RemoteUserDataChange]s. The socket only reports;
/// [RemoteUserDataApplier] turns film/episode entries into watch-state
/// patches, and pages that show a container's counts refetch it themselves.
class RemoteUserDataEvents {
  RemoteUserDataEvents();

  static final instance = RemoteUserDataEvents();

  final _changes = StreamController<RemoteUserDataChange>.broadcast(sync: true);

  Stream<RemoteUserDataChange> get changes => _changes.stream;

  void notify(RemoteUserDataChange change) => _changes.add(change);
}
