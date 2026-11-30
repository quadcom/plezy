import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/ids.dart';
import 'package:plezy/media/media_backend.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/services/library_events/remote_user_data_events.dart';
import 'package:plezy/services/remote_user_data_applier.dart';
import 'package:plezy/utils/watch_state_notifier.dart';

import '../test_helpers/media_items.dart';

// local/plans/watched-on-other-tv.md
void main() {
  late List<WatchStateEvent> events;
  late Map<String, MediaItem> cache;
  String? playingHere;

  setUp(() {
    events = [];
    cache = {};
    playingHere = null;
  });

  Future<void> run(List<RemoteUserData> entries) async {
    final notifier = WatchStateNotifier();
    final subscription = notifier.stream.listen(events.add);
    final applier = RemoteUserDataApplier(
      isPlayingHere: (key) => key == playingHere,
      lookupCached: (scope, id) async {
        expect(scope, 'srv/user-1');
        return cache[id];
      },
      events: RemoteUserDataEvents(),
      notifier: notifier,
    );
    await applier.apply(RemoteUserDataChange(serverId: ServerId('srv'), cacheServerId: 'srv/user-1', entries: entries));
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
  }

  RemoteUserData entry(String id, {bool played = false, int positionMs = 0, bool container = false}) =>
      RemoteUserData(itemId: id, played: played, positionMs: positionMs, isContainer: container);

  test('a film finished elsewhere becomes an acknowledged watched patch', () async {
    await run([entry('dune', played: true)]);
    final event = events.single;
    expect(event.itemId, 'dune');
    expect(event.serverId, 'srv');
    expect(event.cacheServerId, 'srv/user-1');
    expect(event.changeType, WatchStateChangeType.watched);
    expect(event.isNowWatched, isTrue);
    expect(event.serverAcknowledged, isTrue);
  });

  test('a part-way stop becomes a progress patch; position 0 and unplayed becomes unwatched', () async {
    await run([entry('a', positionMs: 1260000), entry('b')]);
    expect(events[0].changeType, WatchStateChangeType.progressUpdate);
    expect(events[0].viewOffset, 1260000);
    expect(events[0].isNowWatched, isNull);
    expect(events[1].changeType, WatchStateChangeType.unwatched);
    expect(events[1].isNowWatched, isFalse);
  });

  test('a rewatch of a played film keeps its resume point', () async {
    await run([entry('blade-runner', played: true, positionMs: 8514381)]);
    expect(events.single.changeType, WatchStateChangeType.progressUpdate);
    expect(events.single.viewOffset, 8514381);
  });

  test('seasons and series never become patches: they would reach every episode', () async {
    cache['show'] = testMediaItem(id: 'show', backend: MediaBackend.jellyfin, kind: MediaKind.show);
    await run([
      entry('season', container: true),
      // Cached as a show though the entry looks like a leaf.
      entry('show'),
    ]);
    expect(events, isEmpty);
  });

  test('the item playing on this device is left to its player', () async {
    playingHere = 'srv:dune';
    await run([entry('dune', played: true), entry('other', played: true)]);
    expect([for (final e in events) e.itemId], ['other']);
  });

  test('a cached episode brings its parent chain and library', () async {
    cache['ep'] = testMediaItem(
      id: 'ep',
      backend: MediaBackend.jellyfin,
      kind: MediaKind.episode,
      parentId: 'season',
      grandparentId: 'show',
      libraryId: 'tv',
    );
    await run([entry('ep', played: true)]);
    expect(events.single.parentChain, ['season', 'show']);
    expect(events.single.librarySectionID, 'tv');
  });
}
