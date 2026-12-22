part of '../../jellyfin_client.dart';

/// Hub id of the PlezyFin watchlist page (side menu "Watchlist"); paged through [JellyfinClient.fetchMoreHubItemsPage].
const plezyFinWatchlistHubId = 'plezyfin.watchlist';

/// PlezyFin's own watchlist (PLAN_PFN_94; Plezy side local/plans/plezyfin-watchlist.md). Films and whole shows only.
/// The list is read when a screen opens; the server pushes nothing ([[dont-hammer-server]]).
mixin _JellyfinWatchlistMethods on _JellyfinClientInternals {
  /// `GET /PlezyFin/Watchlist`, newest first.
  Future<PlezyFinWatchlistPage> fetchPlezyFinWatchlist({
    int startIndex = 0,
    int limit = 100,
    String? includeItemTypes,
    AbortController? abort,
  }) async {
    final response = await _http.get(
      '/PlezyFin/Watchlist',
      queryParameters: {
        'startIndex': startIndex.toString(),
        'limit': limit.toString(),
        'includeItemTypes': ?includeItemTypes,
        'fields': _hubRowFields,
        ...jellyfinImageQueryParameters,
      },
      abort: abort,
    );
    throwIfHttpError(response);
    return PlezyFinWatchlistPage.fromJson(response.data, mapItem: _mapItem);
  }

  /// `POST /PlezyFin/Watchlist/{itemId}`; adding twice is harmless.
  Future<void> addToPlezyFinWatchlist(String itemId) async {
    final response = await _http.post('/PlezyFin/Watchlist/${_segment(itemId)}');
    _throwWatchlistError(response);
  }

  /// `DELETE /PlezyFin/Watchlist/{itemId}`: the server finds the entry by provider ids, so a Coming Soon item and the
  /// real film remove the same entry.
  Future<void> removeFromPlezyFinWatchlist(String itemId) async {
    final response = await _http.delete('/PlezyFin/Watchlist/${_segment(itemId)}');
    _throwWatchlistError(response);
  }

  /// `DELETE /PlezyFin/Watchlist/Entries/{entryId}`: for an entry whose title is no longer on the server.
  Future<void> removePlezyFinWatchlistEntry(String entryId) async {
    final response = await _http.delete('/PlezyFin/Watchlist/Entries/${_segment(entryId)}');
    _throwWatchlistError(response);
  }

  /// A 400 carries a full sentence for the user (a season/episode, or a title with no TMDb/TVDb/IMDb id).
  void _throwWatchlistError(MediaServerResponse response) {
    if (response.statusCode == 400) {
      final message = plezyFinErrorText(response.data);
      if (message != null) throw PlezyFinWatchlistException(message, statusCode: 400);
    }
    throwIfHttpError(response);
  }
}

/// The user-facing sentence in a PlezyFin error body: a plain string, or `Message`/`message` in a JSON object. Null
/// for HTML pages and empty bodies.
String? plezyFinErrorText(Object? data) {
  final raw = data is Map ? (data['Message'] ?? data['message']) : data;
  final text = raw is String ? raw.trim() : null;
  if (text == null || text.isEmpty || text.startsWith('<')) return null;
  return text;
}
