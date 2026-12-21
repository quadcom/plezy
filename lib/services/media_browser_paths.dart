/// Route builders for Jellyfin's user-scoped endpoints.
///
/// Jellyfin 10.9 renamed a batch of user-scoped routes to unprefixed forms
/// (`/Users/{uid}/PlayedItems/{id}` → `/UserPlayedItems/{id}`) and introduced
/// `/Users/Me`; the client uses the modern spellings, gathered here.
///
/// Routes with one plain spelling (`/Items`, `/Users/{uid}/Views`,
/// `/Users/{uid}/Items/{id}`, `/Users/{uid}/Items/Latest`, `/Shows/*`,
/// `/Sessions/Playing*`, `/Items/{id}/PlaybackInfo`, image and stream routes)
/// deliberately do not appear here.
class MediaBrowserPaths {
  const MediaBrowserPaths({required this.userId});

  final String userId;

  String get _user => '/Users/${Uri.encodeComponent(userId)}';

  static String _id(String itemId) => Uri.encodeComponent(itemId);

  /// The authenticated user's own DTO — health probe and user-preference read.
  String get currentUser => '/Users/Me';

  /// Whole-object user-configuration write. Jellyfin's modern spelling is
  /// `POST /Users/Configuration?userId=`, but this legacy user-scoped route is
  /// kept because Jellyfin still routes it through
  /// `UserController.UpdateUserConfigurationLegacy`.
  String get userConfiguration => '$_user/Configuration';

  /// Per-user, per-client key/value store. `GET` returns the row, `POST`
  /// replaces it; both need `userId` and `client` query parameters.
  ///
  /// The row is keyed `(userId, displayPreferencesId, client)`, so a value
  /// written under Plezy's own client name follows the user across devices and
  /// installs without touching the `emby` row that jellyfin-web and
  /// jellyfin-androidtv share.
  static String displayPreferences(String displayPreferencesId) => '/DisplayPreferences/${_id(displayPreferencesId)}';

  /// Continue Watching / resumable items.
  String get resumeItems => '/UserItems/Resume';

  /// Played flag write route (`POST` to mark, `DELETE` to unmark).
  String playedItem(String itemId) => '/UserPlayedItems/${_id(itemId)}';

  /// Per-user playback-state write. `POST` with `{"PlaybackPositionTicks": 0}`
  /// clears the resume bookmark while leaving `Played` untouched (verified on
  /// Jellyfin 10.11.10 for both spellings).
  ///
  /// Continue Watching membership on this API is derived purely from
  /// `UserData.PlaybackPositionTicks > 0` — `Played` is not consulted — so this
  /// is the only route that can guarantee a finished item stops being
  /// resumable. See [MediaServerClient.markWatched].
  String userItemData(String itemId) => '/UserItems/${_id(itemId)}/UserData';

  /// Favourite flag write route (`POST` to add, `DELETE` to remove).
  String favoriteItem(String itemId) => '/UserFavoriteItems/${_id(itemId)}';

  /// Thumbs-up/down write route (`POST ?Likes=`, `DELETE` to clear).
  String itemRating(String itemId) => '/UserItems/${_id(itemId)}/Rating';

  /// Trailers attached to a movie/series.
  String localTrailers(String itemId) => '/Items/${_id(itemId)}/LocalTrailers';

  /// Extras/behind-the-scenes children.
  String specialFeatures(String itemId) => '/Items/${_id(itemId)}/SpecialFeatures';
}
