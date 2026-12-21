import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/media/library_layout.dart';
import 'package:plezy/media/media_backend.dart';
import 'package:plezy/media/media_library.dart';
import 'package:plezy/providers/hidden_libraries_provider.dart';
import 'package:plezy/services/base_shared_preferences_service.dart';
import 'package:plezy/services/storage_service.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';
import '../test_helpers/prefs.dart';

void main() {
  setUp(resetSharedPreferencesForTest);

  group('HiddenLibrariesProvider', () {
    test('device mode: server-hidden reads as folded', () async {
      final p = HiddenLibrariesProvider();
      await p.ensureInitialized();
      await p.hideLibrary('srv-other:1');

      var notified = 0;
      p.addListener(() => notified++);
      const libraries = [
        MediaLibrary(id: 'kids', backend: MediaBackend.jellyfin, title: 'Kids', hidden: true, serverId: 'srv-jf'),
        MediaLibrary(id: 'movies', backend: MediaBackend.jellyfin, title: 'Movies', serverId: 'srv-jf'),
      ];
      p.syncLibraries(libraries);
      final kids = libraries.first.globalKey;

      expect(p.stateOf(libraries.first), LibraryState.folded);
      expect(p.stateOf(libraries.last), LibraryState.shown);
      expect(p.foldedLibraryKeys, {kids});
      expect(p.hiddenLibraryKeys, {'srv-other:1', kids});
      expect(p.offLibraryKeys, isEmpty);
      expect(notified, 1);

      p.syncLibraries(libraries);
      expect(notified, 1);

      p.dispose();
    });

    test('device mode: Not shown is kept apart from folded and survives a new provider', () async {
      final posted = <Map<String, dynamic>>[];
      final client = testJellyfinClient(
        connection: testJellyfinConnection(machineId: 'srv-jf'),
        handler: (request) async {
          // Not a PlezyFin server, so the provider stays in device mode.
          if (request.url.path == '/System/Info/Public') return jsonResponse({'Id': 'srv-jf'});
          if (request.method == 'GET' && request.url.path == '/Users/Me') {
            return jsonResponse({
              'Configuration': {'MyMediaExcludes': <String>[]},
            });
          }
          if (request.method == 'POST' && request.url.path == '/Users/user-1/Configuration') {
            posted.add(jsonDecode(request.body) as Map<String, dynamic>);
            return http.Response('', 204);
          }
          return http.Response('', 404);
        },
      );
      addTearDown(client.close);
      final p = HiddenLibrariesProvider();
      addTearDown(p.dispose);
      await p.ensureInitialized();
      p.bind(
        clientFor: (serverId) => serverId.toString() == 'srv-jf' ? client : null,
        onServerHiddenChanged: (_, _) {},
      );
      const libraries = [
        MediaLibrary(id: 'kids', backend: MediaBackend.jellyfin, title: 'Kids', hidden: true, serverId: 'srv-jf'),
        MediaLibrary(id: 'movies', backend: MediaBackend.jellyfin, title: 'Movies', serverId: 'srv-jf'),
      ];
      p.syncLibraries(libraries);
      await p.refreshAccount();
      expect(p.isAccountLayout, isFalse);
      final kids = libraries.first.globalKey;
      final movies = libraries.last;

      await p.setLibraryState(movies, LibraryState.off);

      expect(posted.single['MyMediaExcludes'], ['movies']);
      expect(p.offLibraryKeys, {movies.globalKey});
      expect(p.hiddenLibraryKeys, contains(movies.globalKey));
      expect(p.foldedLibraryKeys, {kids});

      final again = HiddenLibrariesProvider();
      addTearDown(again.dispose);
      await again.ensureInitialized();
      again.syncLibraries(libraries);
      expect(again.stateOf(movies), LibraryState.off);
    });

    test('starts uninitialized and exposes empty set', () async {
      final p = HiddenLibrariesProvider();
      expect(p.isInitialized, isFalse);
      expect(p.hiddenLibraryKeys, isEmpty);
      await p.ensureInitialized();
      expect(p.isInitialized, isTrue);
      expect(p.hiddenLibraryKeys, isEmpty);
      p.dispose();
    });

    test('hideLibrary persists key and notifies listeners', () async {
      final p = HiddenLibrariesProvider();
      await p.ensureInitialized();

      var notified = 0;
      p.addListener(() => notified++);

      await p.hideLibrary('lib-1');
      expect(p.isLibraryHidden('lib-1'), isTrue);
      expect(p.hiddenLibraryKeys, contains('lib-1'));
      expect(notified, 1);

      await p.hideLibrary('lib-1');
      expect(notified, 1);

      p.dispose();
    });

    test('persists across provider instances via SharedPreferences', () async {
      final first = HiddenLibrariesProvider();
      await first.ensureInitialized();
      await first.hideLibrary('lib-A');
      await first.hideLibrary('lib-B');
      first.dispose();

      // Reset only the cached singleton, NOT SharedPreferences — values survive.
      BaseSharedPreferencesService.resetForTesting();

      final second = HiddenLibrariesProvider();
      await second.ensureInitialized();
      expect(second.isLibraryHidden('lib-A'), isTrue);
      expect(second.isLibraryHidden('lib-B'), isTrue);
      expect(second.isLibraryHidden('lib-C'), isFalse);
      second.dispose();
    });

    test('unhideLibrary removes the key', () async {
      final p = HiddenLibrariesProvider();
      await p.ensureInitialized();
      await p.hideLibrary('lib-1');
      await p.hideLibrary('lib-2');

      await p.unhideLibrary('lib-1');
      expect(p.isLibraryHidden('lib-1'), isFalse);
      expect(p.isLibraryHidden('lib-2'), isTrue);

      await p.unhideLibrary('lib-3');
      expect(p.hiddenLibraryKeys, equals({'lib-2'}));

      p.dispose();
    });

    test('refresh re-reads from storage', () async {
      final p = HiddenLibrariesProvider();
      await p.ensureInitialized();
      expect(p.hiddenLibraryKeys, isEmpty);

      // Mutate underlying storage out-of-band, then refresh.
      final storage = await StorageService.getInstance();
      await storage.saveHiddenLibraries({'external-1', 'external-2'});

      await p.refresh();
      expect(p.hiddenLibraryKeys, equals({'external-1', 'external-2'}));

      p.dispose();
    });

    test('explicit profile id stays isolated when active profile changes', () async {
      final storage = await StorageService.getInstance();
      await storage.saveHiddenLibrariesForProfile('owner', {'srv:movies'});
      await storage.saveHiddenLibrariesForProfile('kids', {'srv:kids'});
      await storage.setActiveProfileId('owner');

      final ownerProvider = HiddenLibrariesProvider(storageService: storage, profileId: 'owner');
      final kidsProvider = HiddenLibrariesProvider(storageService: storage, profileId: 'kids');

      await storage.setActiveProfileId('kids');
      await ownerProvider.refresh();
      await kidsProvider.refresh();

      expect(ownerProvider.hiddenLibraryKeys, {'srv:movies'});
      expect(kidsProvider.hiddenLibraryKeys, {'srv:kids'});

      await ownerProvider.hideLibrary('srv:documentaries');

      expect(storage.getHiddenLibrariesForProfile('owner'), {'srv:movies', 'srv:documentaries'});
      expect(storage.getHiddenLibrariesForProfile('kids'), {'srv:kids'});
      expect(storage.getHiddenLibraries(), {'srv:kids'});

      ownerProvider.dispose();
      kidsProvider.dispose();
    });

    test('refresh marks provider initialized after deterministic reload', () async {
      final storage = await StorageService.getInstance();
      await storage.saveHiddenLibrariesForProfile('owner', {'srv:movies'});

      final p = HiddenLibrariesProvider(storageService: storage, profileId: 'owner');
      expect(p.isInitialized, isFalse);

      await p.refresh();

      expect(p.isInitialized, isTrue);
      expect(p.hiddenLibraryKeys, {'srv:movies'});

      p.dispose();
    });

    test('hiddenLibraryKeys returns an unmodifiable view', () async {
      final p = HiddenLibrariesProvider();
      await p.ensureInitialized();
      await p.hideLibrary('lib-1');

      expect(() => p.hiddenLibraryKeys.add('mutated'), throwsUnsupportedError);

      p.dispose();
    });

    test('safeNotifyListeners no-ops after dispose', () async {
      final p = HiddenLibrariesProvider();
      await p.ensureInitialized();
      p.dispose();
      await p.refresh();
    });
  });
}
