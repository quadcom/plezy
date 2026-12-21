import '../utils/app_logger.dart';
import 'media_browser_dialect.dart';

/// Backend identifier for a media item, library, or server.
///
/// Used as a discriminator on neutral domain types so consumers can branch on
/// backend-specific behavior and so persisted records can round-trip the
/// source of an item. Plex support was removed (PlezyFin only).
enum MediaBackend {
  jellyfin,
  emby;

  String get id => switch (this) {
    MediaBackend.jellyfin => 'jellyfin',
    MediaBackend.emby => 'emby',
  };

  static MediaBackend fromId(String id) => switch (id) {
    'jellyfin' => MediaBackend.jellyfin,
    'emby' => MediaBackend.emby,
    _ => throw ArgumentError('Unknown MediaBackend id: $id'),
  };

  /// Like [fromId] but returns `null` for a missing, legacy (`plex`) or
  /// unknown id instead of throwing. Used by JSON deserialization of cached
  /// offline data: `null` is the pre-Jellyfin (Plex) shape, which this app no
  /// longer reads, so callers drop such rows.
  static MediaBackend? tryParse(String? id) {
    switch (id) {
      case 'jellyfin':
        return MediaBackend.jellyfin;
      case 'emby':
        return MediaBackend.emby;
      case null || 'plex':
        return null;
      default:
        appLogger.w('Unknown MediaBackend id "$id"; ignoring the row');
        return null;
    }
  }

  /// True for backends served by the MediaBrowser HTTP API — every backend
  /// now that Plex is gone.
  bool get usesMediaBrowserApi => dialect != null;

  /// The MediaBrowser dialect this backend speaks.
  MediaBrowserDialect? get dialect => switch (this) {
    MediaBackend.jellyfin => MediaBrowserDialect.jellyfin,
    MediaBackend.emby => MediaBrowserDialect.emby,
  };
}
