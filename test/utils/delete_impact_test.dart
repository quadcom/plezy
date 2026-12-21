import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/media/media_part.dart';
import 'package:plezy/media/media_server_client.dart';
import 'package:plezy/media/media_version.dart';
import 'package:plezy/utils/delete_impact.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/media_items.dart';

/// The resolver only talks to the neutral [MediaServerClient] (`fetchItem`,
/// `fetchChildren`), so these cases drive it through [_ScriptedClient], which
/// answers with ready-made items and records which lookups were made. The
/// Jellyfin wire shape (`MediaSources[].Path` on rows and details) is covered
/// end to end by the delete flow in `media_context_menu_test.dart`.
void main() {
  const sharedFile = '/tv/Breaking Bad/Season 01/S01E02-E03.mkv';

  /// An episode row of season-1. [file]/[files] land on the parts of one
  /// version, which is what the shared-file signal reads.
  ///
  /// [partWithoutPath] gives a version whose part carries no `file` — a
  /// server that withholds paths. Passing none of the three leaves the item
  /// without versions entirely, the thin-row shape.
  MediaItem episode({
    required String id,
    required int index,
    String? file,
    List<String>? files,
    bool partWithoutPath = false,
  }) => testMediaItem(
    id: id,
    kind: MediaKind.episode,
    title: 'Episode $index',
    parentId: 'season-1',
    parentIndex: 1,
    index: index,
    grandparentId: 'show-1',
    grandparentTitle: 'Breaking Bad',
    serverId: 'srv-1',
    mediaVersions: file != null || files != null || partWithoutPath
        ? [
            MediaVersion(
              id: 'media-$id',
              container: 'mkv',
              parts: [
                if (partWithoutPath)
                  MediaPart(id: 'part-$id')
                else
                  for (final path in files ?? <String>[file!]) MediaPart(id: 'part-$id-${path.hashCode}', file: path),
              ],
            ),
          ]
        : null,
  );

  /// The reported shape: an episode row Plezy holds with no media at all.
  final thinEpisode = testMediaItem(
    id: 'ep-2',
    kind: MediaKind.episode,
    title: 'Cat in the Bag',
    parentId: 'season-1',
    parentIndex: 1,
    index: 2,
    grandparentId: 'show-1',
    grandparentTitle: 'Breaking Bad',
    serverId: 'srv-1',
  );

  test('a thin row recovers scope from detail and finds the episode sharing its file', () async {
    final client = _ScriptedClient(
      details: {'ep-2': episode(id: 'ep-2', index: 2, file: sharedFile)},
      children: {
        'season-1': [
          episode(id: 'ep-1', index: 1, file: '/tv/Breaking Bad/Season 01/S01E01.mkv'),
          episode(id: 'ep-2', index: 2, file: sharedFile),
          episode(id: 'ep-3', index: 3, file: sharedFile),
        ],
      },
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.broad);
    expect(impact.files, {sharedFile});
    expect(impact.sharedWith.map((item) => item.id), ['ep-3']);
    // The inline row carried nothing, so both lookups had to be made.
    expect(client.itemFetches, contains('ep-2'));
    expect(client.childrenFetches, contains('season-1'));
  });

  test('deletes only the resolved episode rating key', () async {
    final deleted = <String>[];
    final client = testJellyfinClient(
      handler: (request) async {
        if (request.method == 'DELETE') deleted.add(request.url.path);
        return http.Response('', 204);
      },
    );
    addTearDown(client.close);

    expect(await client.deleteMediaItem(thinEpisode), isTrue);

    expect(deleted, ['/Items/ep-2'], reason: 'a shared file must not widen the DELETE to its siblings');
  });

  test('an episode alone in its file resolves as exclusive', () async {
    const ownFile = '/tv/Breaking Bad/Season 01/S01E02.mkv';
    final client = _ScriptedClient(
      details: {'ep-2': episode(id: 'ep-2', index: 2, file: ownFile)},
      children: {
        'season-1': [
          episode(id: 'ep-2', index: 2, file: ownFile),
          episode(id: 'ep-3', index: 3, file: '/tv/Breaking Bad/Season 01/S01E03.mkv'),
        ],
      },
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.exclusive);
    expect(impact.sharedWith, isEmpty);
  });

  test('a multi-part episode counts every file it will destroy', () async {
    const parts = ['/tv/bb/S01E02-cd1.mkv', '/tv/bb/S01E02-cd2.mkv'];
    final client = _ScriptedClient(
      details: {'ep-2': episode(id: 'ep-2', index: 2, files: parts)},
      children: {
        'season-1': [episode(id: 'ep-2', index: 2, files: parts)],
      },
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.broad);
    expect(impact.files, parts.toSet());
    expect(impact.sharedWith, isEmpty);
  });

  test('a Part carrying no path is unverified, not a single known file', () async {
    // A server that withholds paths still sends versions and parts, but never
    // `file`. Skipping such a part instead of invalidating the answer would
    // report one path-less part as an exclusive single-file delete.
    final client = _ScriptedClient(
      details: {'ep-2': episode(id: 'ep-2', index: 2, partWithoutPath: true)},
      children: {
        'season-1': [episode(id: 'ep-2', index: 2, partWithoutPath: true)],
      },
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.unverified);
    expect(impact.reason, DeleteImpactUnverifiedReason.noFileInfo);
    expect(impact.files, isEmpty);
  });

  test('a payload with no media at all is unverified', () async {
    final client = _ScriptedClient(
      details: {'ep-2': episode(id: 'ep-2', index: 2)},
      children: {
        'season-1': [episode(id: 'ep-2', index: 2)],
      },
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.unverified);
    expect(impact.reason, DeleteImpactUnverifiedReason.noFileInfo);
  });

  test('a sibling whose path stays unknown blocks an exclusive verdict', () async {
    // Neither the browse row nor the detail refetch names ep-3's file, so it
    // could be backed by this very file. Assuming it is distinct would hide a
    // shared-file delete behind a confident confirmation.
    final client = _ScriptedClient(
      details: {
        'ep-2': episode(id: 'ep-2', index: 2, file: sharedFile),
        'ep-3': episode(id: 'ep-3', index: 3, partWithoutPath: true),
      },
      children: {
        'season-1': [
          episode(id: 'ep-2', index: 2, file: sharedFile),
          episode(id: 'ep-3', index: 3, partWithoutPath: true),
        ],
      },
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.unverified);
    expect(impact.reason, DeleteImpactUnverifiedReason.noFileInfo);
    expect(client.itemFetches, contains('ep-3'));
  });

  test('a sibling row without a path is resolved before ruling out a shared file', () async {
    final client = _ScriptedClient(
      details: {
        'ep-2': episode(id: 'ep-2', index: 2, file: sharedFile),
        'ep-3': episode(id: 'ep-3', index: 3, file: sharedFile),
      },
      // The browse row omits ep-3's path; trusting it would report the delete
      // as exclusive while the server destroys ep-3 with the same file.
      children: {
        'season-1': [episode(id: 'ep-2', index: 2, file: sharedFile), episode(id: 'ep-3', index: 3)],
      },
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.broad);
    expect(impact.sharedWith.map((item) => item.id), ['ep-3']);
    expect(client.itemFetches, contains('ep-3'));
  });

  // Direct contract of the predicate every verdict above rests on. Neither
  // mapper can currently produce a version with zero parts, so this is the
  // only place that shape is pinned.
  group('completePartFiles', () {
    test('rejects an empty version list', () {
      expect(completePartFiles(const []), isNull);
    });

    test('rejects a version with no parts rather than reporting zero files', () {
      expect(completePartFiles(const [MediaVersion(id: 'v-1')]), isNull);
    });

    test('rejects a version where any single part lacks a path', () {
      expect(
        completePartFiles(const [
          MediaVersion(
            id: 'v-1',
            parts: [
              MediaPart(id: 'p-1', file: '/tv/a.mkv'),
              MediaPart(id: 'p-2'),
            ],
          ),
        ]),
        isNull,
        reason: 'one unknown path makes the whole file list untrustworthy',
      );
    });

    test('collapses duplicate paths across versions into one file', () {
      expect(
        completePartFiles(const [
          MediaVersion(
            id: 'v-1',
            parts: [MediaPart(id: 'p-1', file: '/tv/a.mkv')],
          ),
          MediaVersion(
            id: 'v-2',
            parts: [MediaPart(id: 'p-2', file: '/tv/a.mkv')],
          ),
        ]),
        {'/tv/a.mkv'},
      );
    });

    test('returns every distinct path of a multi-part version', () {
      expect(
        completePartFiles(const [
          MediaVersion(
            id: 'v-1',
            parts: [
              MediaPart(id: 'p-1', file: '/tv/cd1.mkv'),
              MediaPart(id: 'p-2', file: '/tv/cd2.mkv'),
            ],
          ),
        ]),
        {'/tv/cd1.mkv', '/tv/cd2.mkv'},
      );
    });
  });

  test('a failed sibling lookup is a transient probe failure', () async {
    // No children are scripted, so the season lookup fails.
    final client = _ScriptedClient(
      details: {'ep-2': episode(id: 'ep-2', index: 2, file: sharedFile)},
    );

    final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

    expect(impact.scope, DeleteImpactScope.unverified);
    expect(impact.reason, DeleteImpactUnverifiedReason.probeFailed);
  });

  group('bounded probing', () {
    /// A season whose rows all arrive without paths — the shape that would fan
    /// out one detail request per episode.
    List<MediaItem> pathlessSeason(int count) => [
      episode(id: 'ep-2', index: 2, file: sharedFile),
      for (var index = 3; index < 3 + count; index++) episode(id: 'ep-$index', index: index, partWithoutPath: true),
    ];

    test('stops at the first sibling it cannot resolve instead of fanning out', () async {
      // Every sibling detail fails (none is scripted); only the first may
      // ever be asked.
      final client = _ScriptedClient(
        details: {'ep-2': episode(id: 'ep-2', index: 2, file: sharedFile)},
        children: {'season-1': pathlessSeason(60)},
      );

      final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

      expect(impact.scope, DeleteImpactScope.unverified);
      expect(impact.reason, DeleteImpactUnverifiedReason.probeFailed);
      expect(
        client.itemFetches,
        hasLength(2),
        reason: 'the target plus exactly one sibling — not one request per path-less episode',
      );
    });

    test('asks nothing extra of a season whose rows already carry paths', () async {
      final client = _ScriptedClient(
        details: {'ep-2': episode(id: 'ep-2', index: 2, file: sharedFile)},
        children: {
          'season-1': [
            episode(id: 'ep-2', index: 2, file: sharedFile),
            for (var index = 3; index < 40; index++)
              episode(id: 'ep-$index', index: index, file: '/tv/bb/S01E$index.mkv'),
          ],
        },
      );

      final impact = await resolveDeleteImpact(item: thinEpisode, client: client);

      expect(impact.scope, DeleteImpactScope.exclusive);
      expect(client.itemFetches, hasLength(1), reason: 'only the thin target itself needs a detail request');
    });
  });
  // Cancellation is pinned against a narrow fake whose lookups can be held
  // open, under `fakeAsync` — deterministic, and no wall-clock waiting.
  group('cancellation on timeout', () {
    const timeout = Duration(seconds: 10);

    MediaItem pathlessEpisode(String id, int index) => testMediaItem(
      id: id,
      kind: MediaKind.episode,
      title: 'Episode $index',
      parentId: 'season-1',
      parentIndex: 1,
      index: index,
      grandparentId: 'show-1',
      serverId: 'srv-1',
      mediaVersions: const [
        MediaVersion(
          id: 'v',
          parts: [MediaPart(id: 'p')],
        ),
      ],
    );

    test('no further sibling is fetched once the deadline has returned', () {
      final target = testMediaItem(
        id: 'ep-2',
        kind: MediaKind.episode,
        title: 'Cat in the Bag',
        parentId: 'season-1',
        parentIndex: 1,
        index: 2,
        grandparentId: 'show-1',
        serverId: 'srv-1',
        mediaVersions: const [
          MediaVersion(
            id: 'v-2',
            parts: [MediaPart(id: 'p-2', file: '/tv/bb/S01E02.mkv')],
          ),
        ],
      );
      // Every sibling row lacks a path, so each one costs a detail lookup.
      final client = _GatedClient(
        children: [target, for (var index = 3; index < 30; index++) pathlessEpisode('ep-$index', index)],
      );

      DeleteImpact? impact;
      fakeAsync((async) {
        resolveDeleteImpact(item: target, client: client, timeout: timeout).then((value) => impact = value);

        // Let the children lookup land and the first sibling fetch begin.
        async.flushMicrotasks();
        expect(client.itemFetches, 1, reason: 'one sibling in flight');
        expect(impact, isNull);

        async.elapse(timeout + const Duration(seconds: 1));
        expect(impact?.scope, DeleteImpactScope.unverified);
        expect(impact?.reason, DeleteImpactUnverifiedReason.probeFailed);
        expect(client.itemFetches, 1, reason: 'the deadline must not have started another');

        // The abandoned request finally answers. The loop resumes here — and
        // must stop instead of walking the remaining 26 siblings.
        client.releaseFetch();
        async.flushMicrotasks();
        async.elapse(const Duration(minutes: 1));

        expect(
          client.itemFetches,
          1,
          reason: 'a completed in-flight fetch must not restart the walk after the probe gave up',
        );
      });
    });

    test('an uninterrupted probe still visits every sibling', () {
      final target = testMediaItem(
        id: 'ep-2',
        kind: MediaKind.episode,
        parentId: 'season-1',
        index: 2,
        grandparentId: 'show-1',
        serverId: 'srv-1',
        mediaVersions: const [
          MediaVersion(
            id: 'v-2',
            parts: [MediaPart(id: 'p-2', file: '/tv/bb/S01E02.mkv')],
          ),
        ],
      );
      final client = _GatedClient(children: [target, pathlessEpisode('ep-3', 3), pathlessEpisode('ep-4', 4)])
        ..autoRelease = true
        ..detailFile = '/tv/bb/S01E02.mkv';

      DeleteImpact? impact;
      fakeAsync((async) {
        resolveDeleteImpact(item: target, client: client, timeout: timeout).then((value) => impact = value);
        async.flushMicrotasks();

        expect(client.itemFetches, 2, reason: 'both path-less siblings resolved');
        expect(impact?.scope, DeleteImpactScope.broad);
        expect(impact?.sharedWith.map((item) => item.id), ['ep-3', 'ep-4']);
      });
    });

    test('the season is never listed when the deadline expires on the item itself', () {
      // The target's own row carries no path, so its lookup is the first thing
      // outstanding. Resuming past it would ask the server for the children of
      // a season nobody is waiting on any more.
      final target = pathlessEpisode('ep-2', 2);
      final client = _GatedClient(children: [target, pathlessEpisode('ep-3', 3)]);

      DeleteImpact? impact;
      fakeAsync((async) {
        resolveDeleteImpact(item: target, client: client, timeout: timeout).then((value) => impact = value);
        async.flushMicrotasks();
        expect(client.itemFetches, 1);
        expect(client.childrenFetches, 0);

        async.elapse(timeout + const Duration(seconds: 1));
        expect(impact?.reason, DeleteImpactUnverifiedReason.probeFailed);

        client.releaseFetch();
        async.flushMicrotasks();
        async.elapse(const Duration(minutes: 1));

        expect(client.childrenFetches, 0, reason: 'an abandoned probe must not go on to list the season');
        expect(client.itemFetches, 1);
      });
    });
  });
}

/// Neutral client that answers `fetchItem` from [details] and `fetchChildren`
/// from [children]. An id with nothing scripted fails the way an unreachable
/// server does. The recorded ids let a test prove which lookups the resolver
/// actually made.
class _ScriptedClient implements MediaServerClient {
  _ScriptedClient({this.details = const {}, this.children = const {}});

  final Map<String, MediaItem> details;
  final Map<String, List<MediaItem>> children;
  final List<String> itemFetches = [];
  final List<String> childrenFetches = [];

  @override
  Future<MediaItem?> fetchItem(String id) async {
    itemFetches.add(id);
    final item = details[id];
    if (item == null) throw StateError('no detail scripted for $id');
    return item;
  }

  @override
  Future<List<MediaItem>> fetchChildren(String parentId) async {
    childrenFetches.add(parentId);
    final rows = children[parentId];
    if (rows == null) throw StateError('no children scripted for $parentId');
    return rows;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Neutral client whose item lookups can be held open, so a test can place the
/// probe deadline in the middle of one.
class _GatedClient implements MediaServerClient {
  _GatedClient({required this.children});

  final List<MediaItem> children;

  /// Answer item lookups immediately instead of gating them.
  bool autoRelease = false;

  /// Path reported by a released lookup.
  String detailFile = '/tv/bb/other.mkv';

  int itemFetches = 0;
  int childrenFetches = 0;
  final List<Completer<MediaItem?>> _pending = [];

  void releaseFetch() {
    for (final completer in _pending) {
      if (!completer.isCompleted) completer.complete(_detail());
    }
    _pending.clear();
  }

  MediaItem _detail() => testMediaItem(
    id: 'resolved',
    kind: MediaKind.episode,
    serverId: 'srv-1',
    mediaVersions: [
      MediaVersion(
        id: 'v',
        parts: [MediaPart(id: 'p', file: detailFile)],
      ),
    ],
  );

  @override
  Future<List<MediaItem>> fetchChildren(String parentId) async {
    childrenFetches++;
    return children;
  }

  @override
  Future<MediaItem?> fetchItem(String id) {
    itemFetches++;
    if (autoRelease) return Future.value(_detail());
    final completer = Completer<MediaItem?>();
    _pending.add(completer);
    return completer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
