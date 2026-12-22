import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/ids.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/media/media_server_client.dart';
import 'package:plezy/models/catalog/catalog_item.dart';
import 'package:plezy/models/plezyfin_watchlist.dart';
import 'package:plezy/services/catalog/library_watchlist_candidates.dart';
import 'package:plezy/services/catalog/plezyfin_catalog_source.dart';
import 'package:plezy/services/jellyfin_mappers.dart';
import 'package:plezy/utils/external_ids.dart';

import '../../test_helpers/media_items.dart';

/// PlezyFin's watchlist calls, answered from memory.
class _FakeWatchlistApi implements PlezyFinWatchlistApi {
  _FakeWatchlistApi(this.entries);

  @override
  String? get serverId => 'server-1';

  List<PlezyFinWatchlistEntry> entries;
  Object? mutationError;
  int fetches = 0;
  final List<String> calls = [];

  @override
  Future<PlezyFinWatchlistPage> fetchWatchlist({required int startIndex, required int limit}) async {
    fetches++;
    final page = entries.skip(startIndex).take(limit).toList();
    return PlezyFinWatchlistPage(entries: page, totalCount: entries.length);
  }

  Future<void> _call(String call) async {
    if (mutationError != null) throw mutationError!;
    calls.add(call);
  }

  @override
  Future<void> addItem(String itemId) => _call('add $itemId');

  @override
  Future<void> removeItem(String itemId) => _call('remove $itemId');

  @override
  Future<void> removeEntry(String entryId) => _call('removeEntry $entryId');
}

class _ExternalIdsClient implements MediaServerClient {
  _ExternalIdsClient(this.ids);

  final ExternalIds ids;

  @override
  Future<ExternalIds> fetchExternalIds(String itemId) async => ids;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PlezyFinWatchlistEntry _entry(
  String id, {
  MediaKind kind = MediaKind.movie,
  ExternalIds ids = const ExternalIds(),
  String? itemId,
  bool comingSoon = false,
}) => PlezyFinWatchlistEntry(
  id: id,
  kind: kind,
  providerIds: ids,
  name: 'Title $id',
  item: itemId == null ? null : testMediaItem(id: itemId, serverId: 'server-1'),
  isComingSoon: comingSoon,
);

void main() {
  group('PlezyFinWatchlistPage.fromJson', () {
    test('reads entries, kinds, provider ids and the library item', () {
      final page = PlezyFinWatchlistPage.fromJson({
        'Items': [
          {
            'Id': 'e1',
            'Kind': 'Series',
            'ProviderIds': {'Tvdb': '81189', 'Imdb': 'tt0903747'},
            'Name': 'Breaking Bad',
            'ProductionYear': 2008,
            'DateAdded': '2026-10-31T18:00:00Z',
            'Item': {'Id': 'show-1', 'Name': 'Breaking Bad', 'Type': 'Series'},
            'IsComingSoon': false,
          },
          {
            'Id': 'e2',
            'Kind': 'Movie',
            'ProviderIds': {'Tmdb': '12'},
            'Name': 'Gone',
            'Item': null,
          },
          {'Name': 'no id - dropped'},
        ],
        'TotalRecordCount': 2,
      }, mapItem: (json) => JellyfinMappers.mediaItem(json, serverId: ServerId('server-1'), absolutizer: null));

      expect(page.totalCount, 2);
      expect(page.entries, hasLength(2));
      final show = page.entries.first;
      expect(show.kind, MediaKind.show);
      expect(show.providerIds.tvdb, 81189);
      expect(show.providerIds.imdb, 'tt0903747');
      expect(show.year, 2008);
      expect(show.item?.id, 'show-1');
      expect(show.dateAdded, DateTime.utc(2026, 10, 31, 18));
      final gone = page.entries.last;
      expect(gone.kind, MediaKind.movie);
      expect(gone.item, isNull);
      expect(gone.providerIds.tmdb, 12);
    });
  });

  test('the mapper reads UserData.IsOnWatchlist', () {
    final item = JellyfinMappers.mediaItem(
      {
        'Id': 'm1',
        'Name': 'Film',
        'Type': 'Movie',
        'UserData': {'IsOnWatchlist': true},
      },
      serverId: ServerId('server-1'),
      absolutizer: null,
    )!;
    expect(item.isOnWatchlist, isTrue);
    final plain = JellyfinMappers.mediaItem(
      {'Id': 'm2', 'Name': 'Film', 'Type': 'Movie'},
      serverId: ServerId('server-1'),
      absolutizer: null,
    )!;
    expect(plain.isOnWatchlist, isNull);
  });

  group('PlezyFinCatalogSource', () {
    test('membership by any provider id; a Coming Soon stand-in and the real film are one entry', () async {
      // The server merged the Tmdb-only Coming Soon stand-in into the real film's entry.
      final api = _FakeWatchlistApi([
        _entry(
          'e1',
          ids: const ExternalIds(tmdb: 550, imdb: 'tt0137523'),
          itemId: 'film-1',
        ),
      ]);
      final source = PlezyFinCatalogSource(api);
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 550)), isNull);

      await source.ensureWatchlistLoaded();

      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 550)), isTrue);
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(imdb: 'tt0137523')), isTrue);
      expect(source.isOnWatchlist(MediaKind.show, const CatalogItemIds(tmdb: 550)), isFalse);
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 1)), isFalse);

      // Removing through the Coming Soon item's Tmdb id drops the whole entry, Imdb form included.
      await source.removeFromWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 550, serverItemId: 'coming-1'));
      expect(api.calls, ['remove coming-1']);
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(imdb: 'tt0137523')), isFalse);
      source.dispose();
    });

    test('add goes by server item id and shows at once', () async {
      final api = _FakeWatchlistApi([]);
      final source = PlezyFinCatalogSource(api);
      await source.ensureWatchlistLoaded();

      await source.addToWatchlist(MediaKind.show, const CatalogItemIds(tvdb: 81189, serverItemId: 'show-1'));

      expect(api.calls, ['add show-1']);
      expect(source.isOnWatchlist(MediaKind.show, const CatalogItemIds(tvdb: 81189)), isTrue);
      expect(() => source.addToWatchlist(MediaKind.show, const CatalogItemIds(tvdb: 2)), throwsA(isA<ArgumentError>()));
      source.dispose();
    });

    test('an entry whose title left the server is removed by its entry id', () async {
      final api = _FakeWatchlistApi([_entry('e9', ids: const ExternalIds(tmdb: 77))]);
      final source = PlezyFinCatalogSource(api);
      await source.ensureWatchlistLoaded();

      await source.removeFromWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 77));

      expect(api.calls, ['removeEntry e9']);
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 77)), isFalse);
      source.dispose();
    });

    test('without an item id, a remove uses the entry item', () async {
      final api = _FakeWatchlistApi([
        _entry(
          'e3',
          ids: const ExternalIds(imdb: 'tt1'),
          itemId: 'film-3',
        ),
      ]);
      final source = PlezyFinCatalogSource(api);
      await source.ensureWatchlistLoaded();

      await source.removeFromWatchlist(MediaKind.movie, const CatalogItemIds(imdb: 'tt1'));

      expect(api.calls, ['remove film-3']);
      source.dispose();
    });

    test("a refusal keeps the list as it was and carries the server's sentence", () async {
      final api = _FakeWatchlistApi([])
        ..mutationError = const PlezyFinWatchlistException('Seasons cannot go on the watchlist.', statusCode: 400);
      final source = PlezyFinCatalogSource(api);
      await source.ensureWatchlistLoaded();

      Object? error;
      try {
        await source.addToWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 5, serverItemId: 'x'));
      } catch (e) {
        error = e;
      }

      expect(error, isA<PlezyFinWatchlistException>());
      expect(watchlistFailureMessage(error!), 'Seasons cannot go on the watchlist.');
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 5)), isFalse);
      source.dispose();
    });

    test('reloadWatchlist reads the list again (edits made on the web)', () async {
      final api = _FakeWatchlistApi([]);
      final source = PlezyFinCatalogSource(api);
      await source.ensureWatchlistLoaded();
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 8)), isFalse);

      api.entries = [_entry('e8', ids: const ExternalIds(tmdb: 8), itemId: 'film-8')];
      await source.ensureWatchlistLoaded();
      expect(api.fetches, 1);
      await source.reloadWatchlist();

      expect(api.fetches, 2);
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 8)), isTrue);
      source.dispose();
    });

    test('pages through a long list', () async {
      final api = _FakeWatchlistApi([for (var i = 0; i < 450; i++) _entry('e$i', ids: ExternalIds(tmdb: i + 1))]);
      final source = PlezyFinCatalogSource(api);
      await source.ensureWatchlistLoaded();

      expect(api.fetches, 3);
      expect(source.isOnWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 450)), isTrue);
      await source.removeFromWatchlist(MediaKind.movie, const CatalogItemIds(tmdb: 450));
      expect(api.calls, ['removeEntry e449']);
      source.dispose();
    });

    test('library items resolve with their server item id, on its own server only', () async {
      final source = PlezyFinCatalogSource(_FakeWatchlistApi([]));
      final client = _ExternalIdsClient(const ExternalIds(tmdb: 603, imdb: 'tt0133093'));

      final candidates = await resolveWatchlistCandidates(
        client: client,
        item: testMediaItem(id: 'film-603', serverId: 'server-1'),
        sources: [source],
      );
      expect(candidates.single.ids.serverItemId, 'film-603');
      expect(candidates.single.ids.tmdb, 603);

      final other = await source.resolveServerItemIds(
        testMediaItem(id: 'elsewhere', serverId: 'server-2'),
        const ExternalIds(tmdb: 603),
      );
      expect(other?.serverItemId, isNull);

      final episode = await source.resolveServerItemIds(
        testMediaItem(id: 'ep', serverId: 'server-1', kind: MediaKind.episode),
        const ExternalIds(tmdb: 1),
      );
      expect(episode, isNull);
      source.dispose();
    });

    test('the server item id is no identity', () {
      const ids = CatalogItemIds(tmdb: 1, serverItemId: 'abc');
      expect(ids.allKeys, ['tmdb:1']);
      expect(ids.toJson(), {'tmdb': 1});
      expect(const CatalogItemIds(serverItemId: 'abc').hasAny, isFalse);
    });
  });
}
