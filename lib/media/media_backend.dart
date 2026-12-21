import '../utils/app_logger.dart';

/// Product name used verbatim in UI that names the server. It is a name, so
/// it is not localized. Jellyfin shows as PlezyFin, the household's own
/// Jellyfin fork (Adrian, 2026-10-12).
const mediaServerProductName = 'PlezyFin';

/// Backend identifier for a media item, library, or server.
///
/// Used as a discriminator on neutral domain types so persisted records can
/// round-trip the source of an item. Plex and Emby support were removed
/// (PlezyFin only), so Jellyfin is the one value left.
enum MediaBackend {
  jellyfin;

  String get id => switch (this) {
    MediaBackend.jellyfin => 'jellyfin',
  };

  static MediaBackend fromId(String id) => switch (id) {
    'jellyfin' => MediaBackend.jellyfin,
    _ => throw ArgumentError('Unknown MediaBackend id: $id'),
  };

  /// Like [fromId] but returns `null` for a missing, legacy (`plex`, `emby`)
  /// or unknown id instead of throwing. Used by JSON deserialization of cached
  /// offline data: `null` is a shape this app no longer reads, so callers drop
  /// such rows.
  static MediaBackend? tryParse(String? id) {
    switch (id) {
      case 'jellyfin':
        return MediaBackend.jellyfin;
      case null || 'plex' || 'emby':
        return null;
      default:
        appLogger.w('Unknown MediaBackend id "$id"; ignoring the row');
        return null;
    }
  }

  /// True for backends served by the MediaBrowser HTTP API — every backend
  /// now that Plex is gone.
  bool get usesMediaBrowserApi => true;
}
