/// PlezyFin's own watchlist (PLAN_PFN_94; Plezy side: local/plans/plezyfin-watchlist.md).
///
/// `GET /PlezyFin/Watchlist` answers `{ Items: WatchlistEntryDto[], TotalRecordCount }`, newest first. An entry is a
/// film or a whole show, keyed on the server by its provider ids, so a Coming Soon stand-in and the real film are the
/// same entry. `Item` is the library item when the title is on the server, else null (the entry then only has a name,
/// a year and its ids).
library;

import '../media/media_item.dart';
import '../media/media_kind.dart';
import '../utils/external_ids.dart';
import '../utils/json_utils.dart';

Object? _field(Map json, String name) => json[name] ?? json[name[0].toLowerCase() + name.substring(1)];

String? _text(Map json, String name) {
  final value = _field(json, name)?.toString().trim();
  return value == null || value.isEmpty ? null : value;
}

/// One watchlist entry.
class PlezyFinWatchlistEntry {
  /// The entry's own id (for `DELETE /PlezyFin/Watchlist/Entries/{id}`).
  final String id;
  final MediaKind kind;
  final ExternalIds providerIds;
  final String name;
  final int? year;
  final DateTime? dateAdded;

  /// The library item, or null when the title is not (or no longer) on the server.
  final MediaItem? item;
  final bool isComingSoon;

  const PlezyFinWatchlistEntry({
    required this.id,
    required this.kind,
    required this.providerIds,
    required this.name,
    this.year,
    this.dateAdded,
    this.item,
    this.isComingSoon = false,
  });

  /// Null for a malformed entry (no id or no name).
  static PlezyFinWatchlistEntry? fromJson(Object? json, {required MediaItem? Function(Map<String, dynamic>) mapItem}) {
    if (json is! Map) return null;
    final id = _text(json, 'Id');
    final rawItem = _field(json, 'Item');
    final item = rawItem is Map<String, dynamic> ? mapItem(rawItem) : null;
    final name = _text(json, 'Name') ?? item?.title;
    if (id == null || name == null) return null;
    final rawIds = _field(json, 'ProviderIds');
    final kind = switch (_text(json, 'Kind')?.toLowerCase()) {
      'series' || 'show' => MediaKind.show,
      _ => item?.kind == MediaKind.show ? MediaKind.show : MediaKind.movie,
    };
    final added = _text(json, 'DateAdded');
    return PlezyFinWatchlistEntry(
      id: id,
      kind: kind,
      providerIds: rawIds is Map
          ? ExternalIds.fromJellyfinProviderIds(rawIds.cast<String, Object?>())
          : const ExternalIds(),
      name: name,
      year: flexibleInt(_field(json, 'ProductionYear')) ?? item?.year,
      dateAdded: added == null ? null : DateTime.tryParse(added),
      item: item,
      isComingSoon: flexibleBool(_field(json, 'IsComingSoon')),
    );
  }
}

/// One page of the watchlist.
class PlezyFinWatchlistPage {
  final List<PlezyFinWatchlistEntry> entries;
  final int totalCount;

  const PlezyFinWatchlistPage({required this.entries, required this.totalCount});

  static PlezyFinWatchlistPage fromJson(Object? json, {required MediaItem? Function(Map<String, dynamic>) mapItem}) {
    final raw = json is Map ? _field(json, 'Items') : json;
    final entries = [
      if (raw is List)
        for (final entry in raw) ?PlezyFinWatchlistEntry.fromJson(entry, mapItem: mapItem),
    ];
    final total = json is Map ? flexibleInt(_field(json, 'TotalRecordCount')) : null;
    return PlezyFinWatchlistPage(entries: entries, totalCount: total ?? entries.length);
  }
}

/// The server refused a watchlist change with a sentence meant for the user (a season or episode, or a title with no
/// TMDb/TVDb/IMDb id: both 400). Shown as it comes.
class PlezyFinWatchlistException implements Exception {
  final String message;
  final int statusCode;

  const PlezyFinWatchlistException(this.message, {required this.statusCode});

  @override
  String toString() => 'PlezyFinWatchlistException($statusCode): $message';
}
