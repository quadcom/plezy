/// `plezy://` links that other apps and automations (Home Assistant, adb,
/// a Windows shortcut) use to drive Plezy (PLAN_SHA_98 pick #22, a smaller
/// port of upstream 8c20d9547 for PlezyFin):
///
///     plezy://open
///     plezy://play?id=<item>[&server=<server>]
///     plezy://play?type=movie|show&tmdb=<id>|tvdb=<id>|imdb=<id>
///     plezy://play?content_id=plezy_<server>_<item>   (launcher shelf)
///
/// A movie link plays it; a show link opens its page. Anything else, or a
/// link missing what it needs, parses to null and is ignored.
sealed class DeepLink {
  const DeepLink();

  static DeepLink? parse(String raw) {
    final Uri uri;
    try {
      uri = Uri.parse(raw.trim());
    } on FormatException {
      return null;
    }
    if (uri.scheme.toLowerCase() != 'plezy') return null;
    // `plezy://play?x` puts "play" in the host; `plezy:play?x` in the path.
    final action = (uri.host.isNotEmpty ? uri.host : uri.path).toLowerCase().replaceAll('/', '');
    final q = uri.queryParameters;
    String? param(String name) {
      final v = q[name]?.trim();
      return (v == null || v.isEmpty) ? null : v;
    }

    switch (action) {
      case 'open':
        return const OpenDeepLink();
      case 'play':
        final contentId = param('content_id');
        if (contentId != null) {
          if (!contentId.startsWith('plezy_')) return null;
          final parts = contentId.substring(6).split('_');
          if (parts.length < 2) return null;
          return PlayItemDeepLink(serverId: parts.first, itemId: parts.sublist(1).join('_'));
        }
        final id = param('id');
        if (id != null) return PlayItemDeepLink(serverId: param('server'), itemId: id);
        final type = param('type')?.toLowerCase();
        final kind = switch (type) {
          'movie' || 'film' => CatalogLinkKind.movie,
          'show' || 'series' || 'tv' => CatalogLinkKind.show,
          _ => null,
        };
        final tmdb = int.tryParse(param('tmdb') ?? '');
        final tvdb = int.tryParse(param('tvdb') ?? '');
        final imdb = param('imdb');
        if (kind == null || (tmdb == null && tvdb == null && imdb == null)) return null;
        return PlayCatalogDeepLink(kind: kind, tmdb: tmdb, tvdb: tvdb, imdb: imdb);
      default:
        return null;
    }
  }
}

/// Bring Plezy to the front; nothing else.
final class OpenDeepLink extends DeepLink {
  const OpenDeepLink();
}

/// Play one item by its server item id. [serverId] null means any server
/// that has it.
final class PlayItemDeepLink extends DeepLink {
  final String? serverId;
  final String itemId;
  const PlayItemDeepLink({this.serverId, required this.itemId});
}

enum CatalogLinkKind { movie, show }

/// Find a title by its TMDB/TVDB/IMDb id on the user's servers.
final class PlayCatalogDeepLink extends DeepLink {
  final CatalogLinkKind kind;
  final int? tmdb;
  final int? tvdb;
  final String? imdb;
  const PlayCatalogDeepLink({required this.kind, this.tmdb, this.tvdb, this.imdb});
}
