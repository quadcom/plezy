import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/connection/connection.dart';
import 'package:plezy/media/account_preferences.dart';
import 'package:plezy/media/account_ref.dart';
import 'package:plezy/media/media_backend.dart';
import 'package:plezy/media/media_browser_dialect.dart';
import 'package:plezy/profiles/profile.dart';
import 'package:plezy/profiles/profile_connection.dart';
import 'package:plezy/providers/account_preferences_controller.dart';
import 'package:plezy/services/multi_server_manager.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';
import '../test_helpers/prefs.dart';
import '../test_helpers/profile_stack.dart';

void main() {
  setUp(resetSharedPreferencesForTest);

  group('AccountPreferencesController.activePreferences', () {
    test('local profile reads with the selected account, not another bound owner token', () async {
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);

      await fixture.controller.ensureActiveLoaded();

      expect(fixture.requests, hasLength(1));
      expect(fixture.requests.single.headers['X-Emby-Token'], 'selected-owner-token');
      expect(fixture.controller.activePreferences?.defaultAudioLanguage, 'fra');
    });

    test('ensureActiveLoaded keeps an already loaded value instead of re-fetching', () async {
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);

      await fixture.controller.ensureActiveLoaded();
      await fixture.controller.ensureActiveLoaded();

      expect(fixture.requests, hasLength(1));
    });

    test('a profile switch nulls the active preferences synchronously and notifies', () async {
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);
      await fixture.controller.ensureActiveLoaded();
      expect(fixture.controller.activePreferences, isNotNull);

      final other = Profile.local(id: 'local-other', displayName: 'Other', createdAt: DateTime(2026, 1, 2));
      await fixture.stack.profiles.upsert(other);
      var notified = 0;
      fixture.controller.addListener(() => notified++);
      await fixture.stack.active.activate(other);

      expect(fixture.controller.activePreferences, isNull);
      expect(notified, greaterThan(0));
    });

    test('a settings-screen write to the active account is visible to playback', () async {
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);
      await fixture.controller.ensureActiveLoaded();
      final ref = fixture.controller.accounts.single.ref;

      var notified = 0;
      fixture.controller.addListener(() => notified++);
      fixture.audioLanguage = 'deu';
      await fixture.controller.repository.update(
        ref,
        AccountPreferencesPatch.of(AccountPreferenceKey.preferredAudioLanguage, 'deu'),
      );

      expect(fixture.controller.activePreferences?.defaultAudioLanguage, 'deu');
      expect(notified, 1);
    });

    test('a Jellyfin account with the remember flag off gets it turned on, once, with its other fields kept', () async {
      // The flag gates whether the server keeps the stream indexes Plezy
      // reports at all. Jellyfin replaces the whole UserConfiguration on write,
      // so the sibling flag and the fields Plezy does not model must survive.
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);
      await fixture.controller.ensureActiveLoaded();
      final borrowed = testJellyfinConnection();
      await fixture.bindBorrowed(borrowed);
      await pumpEventQueue();
      final posts = <http.Request>[];
      fixture.registerBorrowedClient(
        borrowed,
        configuration: {
          'AudioLanguagePreference': 'deu',
          'RememberAudioSelections': false,
          'RememberSubtitleSelections': false,
          'OrderedViews': ['movies', 'shows'],
        },
        onPost: posts.add,
      );
      final ref = AccountRef.mediaBrowser(backend: MediaBackend.jellyfin, connectionId: borrowed.id);

      expect(
        await fixture.controller.ensureRemembersTrackSelections(ref, AccountPreferenceKey.rememberAudioSelections),
        isTrue,
      );
      expect(posts.map((post) => post.url.path), ['/Users/user-1/Configuration']);
      expect(jsonDecode(posts.single.body), {
        'AudioLanguagePreference': 'deu',
        'RememberAudioSelections': true,
        'RememberSubtitleSelections': false,
        'OrderedViews': ['movies', 'shows'],
      });

      // The next pick of the same type is answered from the cache.
      expect(
        await fixture.controller.ensureRemembersTrackSelections(ref, AccountPreferenceKey.rememberAudioSelections),
        isTrue,
      );
      expect(posts, hasLength(1));

      // The sibling flag is its own switch.
      expect(
        await fixture.controller.ensureRemembersTrackSelections(ref, AccountPreferenceKey.rememberSubtitleSelections),
        isTrue,
      );
      expect(posts, hasLength(2));
      expect(jsonDecode(posts.last.body), containsPair('RememberSubtitleSelections', true));
    });

    test('an Emby account cannot be asked to remember picks and is not written', () async {
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);
      await fixture.controller.ensureActiveLoaded();
      final borrowed = testJellyfinConnection(dialect: MediaBrowserDialect.emby);
      await fixture.bindBorrowed(borrowed);
      await pumpEventQueue();
      var requests = 0;
      fixture.registerBorrowedClient(
        borrowed,
        configuration: {'RememberAudioSelections': false},
        onRequest: () => requests++,
      );
      final ref = AccountRef.mediaBrowser(backend: MediaBackend.emby, connectionId: borrowed.id);

      expect(
        await fixture.controller.ensureRemembersTrackSelections(ref, AccountPreferenceKey.rememberAudioSelections),
        isFalse,
      );
      expect(requests, 0);
    });

    for (final dialect in MediaBrowserDialect.values) {
      test('local $dialect default selects its own preferences without reachable-account substitution', () async {
        final fixture = await _Fixture.local();
        addTearDown(fixture.dispose);
        await fixture.controller.ensureActiveLoaded();
        final borrowed = testJellyfinConnection(dialect: dialect);
        await fixture.bindBorrowed(borrowed);
        await pumpEventQueue();
        await fixture.controller.ensureActiveLoaded();
        expect(fixture.controller.activePreferences, isNull);
        fixture.registerBorrowedClient(borrowed, language: 'deu');
        await fixture.controller.ensureActiveLoaded();
        expect(fixture.controller.activePreferences?.defaultAudioLanguage, 'deu');
        await fixture.stack.profileConnections.setDefault(fixture.stack.active.activeId!, _Fixture.selectedOwner.id);
        await pumpEventQueue();
        await fixture.controller.ensureActiveLoaded();
        expect(fixture.controller.activePreferences?.defaultAudioLanguage, 'fra');
      });
    }

    test('an old load cannot repopulate preferences after A to B to A', () async {
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);
      await fixture.controller.ensureActiveLoaded();
      final original = fixture.stack.active.active!;
      final oldGate = Completer<void>();
      final started = Completer<void>();
      fixture.responseGate = oldGate.future;
      fixture.requestStarted = started;
      final oldLoad = fixture.controller.repository.load(fixture.controller.accounts.single.ref, forceRefresh: true);
      await started.future;
      final other = Profile.local(id: 'other', displayName: 'Other', createdAt: DateTime(2026));
      await fixture.stack.profiles.upsert(other);
      await fixture.stack.active.activate(other);
      fixture.responseGate = null;
      fixture.audioLanguage = 'deu';
      await fixture.stack.active.activate(original);
      await fixture.controller.ensureActiveLoaded();
      expect(fixture.controller.activePreferences?.defaultAudioLanguage, 'deu');
      oldGate.complete();
      await oldLoad;
      expect(fixture.controller.activePreferences?.defaultAudioLanguage, 'deu');
    });

    test('same-principal token refresh detaches an old load before publishing the replacement', () async {
      final fixture = await _Fixture.local();
      addTearDown(fixture.dispose);
      await fixture.controller.ensureActiveLoaded();
      final oldGate = Completer<void>();
      final started = Completer<void>();
      fixture.responseGate = oldGate.future;
      fixture.requestStarted = started;
      final oldLoad = fixture.controller.repository.load(fixture.controller.accounts.single.ref, forceRefresh: true);
      await started.future;
      fixture.responseGate = null;
      fixture.audioLanguage = 'deu';
      final replacement = fixture.nextLoad();
      final refreshed = _Fixture.selectedOwner.copyWith(accessToken: 'new-token');
      fixture.registerOwnerClient(refreshed);
      await fixture.stack.connections.upsert(refreshed);
      await replacement;
      expect(fixture.requests.last.headers['X-Emby-Token'], 'new-token');
      oldGate.complete();
      await oldLoad;
      expect(fixture.controller.activePreferences?.defaultAudioLanguage, 'deu');
    });
  });
}

class _Fixture {
  _Fixture._(this.stack, this.controller, this.requests, this.serverManager);

  /// An owner account stored on the device but not linked to the profile.
  static final otherOwner = testJellyfinConnection(
    machineId: 'srv-a',
    userId: 'user-a',
    accessToken: 'wrong-owner-token',
    serverName: 'Server A',
  );

  /// The profile's default account.
  static final selectedOwner = testJellyfinConnection(
    machineId: 'srv-b',
    userId: 'user-b',
    accessToken: 'selected-owner-token',
    serverName: 'Server B',
  );

  final ProfileStack stack;
  final AccountPreferencesController controller;
  final List<http.Request> requests;
  String audioLanguage = 'jpn';
  final MultiServerManager serverManager;
  Future<void>? responseGate;
  Completer<void>? requestStarted;

  Future<void> bindBorrowed(JellyfinConnection connection) async {
    await stack.connections.upsert(connection);
    await stack.profileConnections.upsert(
      ProfileConnection(
        profileId: stack.active.activeId!,
        connectionId: connection.id,
        userIdentifier: connection.userId,
        userToken: connection.accessToken,
        isDefault: true,
      ),
      makeDefault: true,
    );
  }

  /// Serve a MediaBrowser account whose `UserConfiguration` starts as
  /// [configuration] (plus [language], when given). Configuration writes are
  /// applied to the served state, because the client re-reads after posting.
  void registerBorrowedClient(
    JellyfinConnection connection, {
    String? language,
    Map<String, dynamic> configuration = const {},
    void Function(http.Request request)? onPost,
    void Function()? onRequest,
  }) {
    final served = <String, dynamic>{...configuration, 'AudioLanguagePreference': ?language};
    serverManager.debugRegisterJellyfinClientForTesting(
      testJellyfinClient(
        connection: connection,
        handler: (request) async {
          onRequest?.call();
          final isDisplayPreferences = request.url.path.contains('/DisplayPreferences/');
          if (request.method == 'POST') {
            onPost?.call(request);
            if (!isDisplayPreferences) {
              served
                ..clear()
                ..addAll(jsonDecode(request.body) as Map<String, dynamic>);
            }
            return http.Response('', 204);
          }
          return jsonResponse(isDisplayPreferences ? {'CustomPrefs': <String, dynamic>{}} : {'Configuration': served});
        },
      ),
    );
  }

  /// Resolves when the repository next publishes a value for the active
  /// account.
  Future<void> nextLoad() {
    final completer = Completer<void>();
    late final StreamSubscription<Object?> sub;
    sub = controller.repository.changes.listen((_) {
      if (controller.activePreferences == null) return;
      sub.cancel();
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  /// Serve an owner account whose `UserConfiguration` carries [audioLanguage].
  /// Reads of the configuration are recorded in [requests] and held by
  /// [responseGate]; writes update [audioLanguage].
  void registerOwnerClient(JellyfinConnection connection) {
    serverManager.debugRegisterJellyfinClientForTesting(
      testJellyfinClient(
        connection: connection,
        handler: (request) async {
          if (request.url.path.contains('/DisplayPreferences/')) {
            return request.method == 'POST'
                ? http.Response('', 204)
                : jsonResponse({'CustomPrefs': <String, dynamic>{}});
          }
          if (request.method == 'POST') {
            final language = (jsonDecode(request.body) as Map<String, dynamic>)['AudioLanguagePreference'];
            if (language is String) audioLanguage = language;
            return http.Response('', 204);
          }
          requests.add(request);
          final response = jsonResponse({
            'Configuration': {'AudioLanguagePreference': audioLanguage},
          });
          final gate = responseGate;
          final started = requestStarted;
          if (started != null && !started.isCompleted) started.complete();
          await gate;
          return response;
        },
      ),
    );
  }

  static Future<_Fixture> local() async {
    final stack = await ProfileStack.create();
    final profile = Profile.local(id: 'local-owner', displayName: 'Owner', createdAt: DateTime(2026, 1, 1));
    await stack.profiles.upsert(profile);
    await stack.connections.upsert(otherOwner);
    await stack.connections.upsert(selectedOwner);
    await stack.profileConnections.upsert(
      ProfileConnection(
        profileId: profile.id,
        connectionId: selectedOwner.id,
        userIdentifier: selectedOwner.userId,
        userToken: selectedOwner.accessToken,
        isDefault: true,
      ),
      makeDefault: true,
    );
    await stack.storage.setActiveProfileId(profile.id);
    await stack.active.initialize();
    return _attach(stack, audioLanguage: 'fra');
  }

  static _Fixture _attach(ProfileStack stack, {required String audioLanguage}) {
    final requests = <http.Request>[];
    final serverManager = MultiServerManager();
    final controller = AccountPreferencesController();
    final fixture = _Fixture._(stack, controller, requests, serverManager)..audioLanguage = audioLanguage;
    fixture
      ..registerOwnerClient(otherOwner)
      ..registerOwnerClient(selectedOwner);
    controller.attach(
      connections: stack.connections,
      profileConnections: stack.profileConnections,
      activeProfile: stack.active,
      serverManager: serverManager,
    );
    return fixture;
  }

  Future<void> dispose() async {
    controller.dispose();
    serverManager.dispose();
    await stack.dispose();
  }
}
