import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/media_browser_paths.dart';

/// Route table for Jellyfin's user-scoped endpoints. These are the exact
/// strings the client sends, so a regression here is a silent loss of watch
/// state or Continue Watching.
void main() {
  const jellyfin = MediaBrowserPaths(userId: 'user-1');

  group('Jellyfin uses the 10.9+ unprefixed routes', () {
    test('current user', () => expect(jellyfin.currentUser, '/Users/Me'));
    test('resume', () => expect(jellyfin.resumeItems, '/UserItems/Resume'));
    test('played', () => expect(jellyfin.playedItem('item-9'), '/UserPlayedItems/item-9'));
    test('favorite', () => expect(jellyfin.favoriteItem('item-9'), '/UserFavoriteItems/item-9'));
    test('rating', () => expect(jellyfin.itemRating('item-9'), '/UserItems/item-9/Rating'));
    test('trailers', () => expect(jellyfin.localTrailers('item-9'), '/Items/item-9/LocalTrailers'));
    test('extras', () => expect(jellyfin.specialFeatures('item-9'), '/Items/item-9/SpecialFeatures'));
    test('user configuration', () => expect(jellyfin.userConfiguration, '/Users/user-1/Configuration'));
  });

  group('path segment encoding', () {
    test('item ids are percent-encoded so a hostile id cannot escape the path', () {
      expect(jellyfin.playedItem('a/b?c'), '/UserPlayedItems/a%2Fb%3Fc');
    });

    test('user ids are percent-encoded in the user-scoped forms', () {
      const hostile = MediaBrowserPaths(userId: 'u/1');
      expect(hostile.userConfiguration, '/Users/u%2F1/Configuration');
    });
  });
}
