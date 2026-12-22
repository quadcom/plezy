import '../../media/media_item.dart';
import '../../media/media_kind.dart';
import '../../models/catalog/catalog_item.dart';
import '../../models/plezyfin_watchlist.dart';
import '../../utils/external_ids.dart';
import '../jellyfin_client.dart';
import 'catalog_source.dart';
import 'catalog_watchlist_machinery.dart';

/// The PlezyFin calls the watchlist source needs; [JellyfinClient] in the app, a fake in tests.
abstract interface class PlezyFinWatchlistApi {
  /// The server the watchlist lives on (item ids are only good there).
  String? get serverId;

  Future<PlezyFinWatchlistPage> fetchWatchlist({required int startIndex, required int limit});

  Future<void> addItem(String itemId);

  Future<void> removeItem(String itemId);

  Future<void> removeEntry(String entryId);
}

/// [PlezyFinWatchlistApi] over the PlezyFin server's [JellyfinClient].
class JellyfinWatchlistApi implements PlezyFinWatchlistApi {
  JellyfinWatchlistApi(this.client);

  final JellyfinClient client;

  @override
  String? get serverId => client.serverId;

  @override
  Future<PlezyFinWatchlistPage> fetchWatchlist({required int startIndex, required int limit}) =>
      client.fetchPlezyFinWatchlist(startIndex: startIndex, limit: limit);

  @override
  Future<void> addItem(String itemId) => client.addToPlezyFinWatchlist(itemId);

  @override
  Future<void> removeItem(String itemId) => client.removeFromPlezyFinWatchlist(itemId);

  @override
  Future<void> removeEntry(String entryId) => client.removePlezyFinWatchlistEntry(entryId);
}

/// A watchlist source that also needs the library item itself (its server item id), not only its external ids.
/// [resolveWatchlistCandidates] asks it instead of [CatalogSource.resolveItemIds].
abstract interface class ServerItemWatchlistSource {
  Future<CatalogItemIds?> resolveServerItemIds(MediaItem item, ExternalIds external);
}

/// PlezyFin's own watchlist as a catalog source (PLAN_PFN_94; local/plans/plezyfin-watchlist.md), so the detail
/// page's bookmark button and the card menus work unchanged. Not an Explore source: it serves no Explore rows of its
/// own (the side menu's Watchlist page lists it), and it never decides whether the Explore tab shows.
///
/// Membership comes from the provider ids of each entry, so a Coming Soon stand-in and the real film are one entry.
/// Adding needs the server item id ([CatalogItemIds.serverItemId]); removing uses it when known, else the entry found
/// by any of the ids: by its item when the entry has one, by the entry id when the title is gone from the server.
class PlezyFinCatalogSource with CatalogWatchlistMachinery implements CatalogSource, ServerItemWatchlistSource {
  PlezyFinCatalogSource(this._api);

  final PlezyFinWatchlistApi _api;

  /// Every membership key of the last snapshot -> its entry (item id + entry id), for removes without an item id.
  Map<String, PlezyFinWatchlistEntry> _entriesByKey = {};
  Map<String, PlezyFinWatchlistEntry> _loadingEntries = {};

  @override
  CatalogSourceId get id => CatalogSourceId.plezyfin;

  @override
  String get displayName => 'PlezyFin';

  @override
  List<CatalogRowId> get supportedRows => const [CatalogRowId.watchlist];

  @override
  bool get supportsWatchlist => true;

  @override
  String get watchlistLogLabel => 'PlezyFin: watchlist';

  @override
  int get watchlistPageLimit => 200;

  @override
  int get watchlistMaxPages => 10;

  static CatalogItemIds _idsOf(PlezyFinWatchlistEntry entry) =>
      CatalogItemIds.fromExternal(entry.providerIds).mergedWith(CatalogItemIds(serverItemId: entry.item?.id));

  @override
  Future<CatalogPage> fetchRow(CatalogRowId row, {int page = 1, int limit = 25}) async {
    if (row != CatalogRowId.watchlist) throw ArgumentError('PlezyFin does not serve ${row.name}');
    final start = (page < 1 ? 0 : page - 1) * limit;
    final result = await _api.fetchWatchlist(startIndex: start, limit: limit);
    final items = [
      for (final entry in result.entries)
        CatalogItem(
          source: CatalogSourceId.plezyfin,
          kind: entry.kind,
          title: entry.name,
          year: entry.year,
          ids: _idsOf(entry),
          addedAt: entry.dateAdded,
        ),
    ];
    return CatalogPage(
      items: items,
      hasMore: start + result.entries.length < result.totalCount,
      totalResults: result.totalCount,
    );
  }

  @override
  Future<List<CatalogItem>> search(String query, {int limit = 30}) async => const [];

  @override
  Future<CatalogDetail> fetchDetail(CatalogItem item, {int castLimit = 20, int relatedLimit = 20}) async =>
      CatalogDetail(item: item);

  @override
  Future<CatalogItemIds?> resolveItemIds(MediaKind kind, ExternalIds external) async {
    if (kind != MediaKind.movie && kind != MediaKind.show) return null;
    return external.hasCatalogIds ? CatalogItemIds.fromExternal(external) : null;
  }

  @override
  Future<CatalogItemIds?> resolveServerItemIds(MediaItem item, ExternalIds external) async {
    final ids = await resolveItemIds(item.kind, external);
    if (ids == null) return null;
    final sameServer = item.serverId == null || _api.serverId == null || item.serverId == _api.serverId;
    return sameServer ? ids.mergedWith(CatalogItemIds(serverItemId: item.id)) : ids;
  }

  @override
  Future<WatchlistKeyPage> fetchWatchlistKeyPage(int page, int limit) async {
    if (page <= 1) _loadingEntries = {};
    final result = await _api.fetchWatchlist(startIndex: (page - 1) * limit, limit: limit);
    final groups = <List<String>>[];
    for (final entry in result.entries) {
      final keys = membershipKeysFor(entry.kind, _idsOf(entry));
      if (keys.isEmpty) continue;
      groups.add(keys);
      for (final key in keys) {
        _loadingEntries[key] = entry;
      }
    }
    final hasMore = result.entries.isNotEmpty && (page - 1) * limit + result.entries.length < result.totalCount;
    if (!hasMore) _entriesByKey = _loadingEntries;
    return (groups: groups, hasMore: hasMore);
  }

  @override
  Future<void> performWatchlistMutation(MediaKind kind, CatalogItemIds ids, {required bool add}) async {
    final itemId = ids.serverItemId;
    if (add) {
      if (itemId == null) throw ArgumentError('PlezyFin adds to its watchlist by server item id');
      await _api.addItem(itemId);
      return;
    }
    if (itemId != null) {
      await _api.removeItem(itemId);
      return;
    }
    final entry = membershipKeysFor(kind, ids).map((key) => _entriesByKey[key]).nonNulls.firstOrNull;
    if (entry == null) throw StateError('PlezyFin: not on the watchlist');
    final entryItemId = entry.item?.id;
    if (entryItemId != null) {
      await _api.removeItem(entryItemId);
    } else {
      await _api.removeEntry(entry.id);
    }
  }

  @override
  void dispose() => disposeWatchlistMachinery();
}
