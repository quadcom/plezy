import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:plezy/database/app_database.dart';
import 'package:plezy/media/media_server_client.dart';
import 'package:plezy/services/jellyfin_api_cache.dart';
import 'package:plezy/services/jellyfin_client.dart';
import 'package:plezy/services/multi_server_manager.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';
import '../test_helpers/multi_server_fixtures.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    JellyfinApiCache.initialize(db);
  });

  tearDown(() => db.close());

  JellyfinClient jellyfinClient(http.Client httpClient) => testJellyfinClient(
    connection: testJellyfinConnection(
      machineId: 'jellyfin-machine',
      userId: 'user-1',
      baseUrl: 'https://jellyfin.example.com',
      serverName: 'Jellyfin',
      accessToken: 'jellyfin-token',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    ),
    httpClient: httpClient,
  );

  test('Jellyfin exposes a DVR adapter that preserves the synthesized server identity', () async {
    final client = jellyfinClient(MockClient((_) async => fail('DVR adapter access must not issue a request')));
    addTearDown(client.close);

    expect(client.capabilities.liveTv, isTrue);
    expect(client.capabilities.liveTvDvr, isTrue);
    final dvr = client.liveTvDvr;
    expect(dvr, isNotNull);
    // No Plex-style rule re-evaluation on MediaBrowser; the bolt action hides.
    expect(dvr!.supportsRuleProcessing, isFalse);
    // Empty on purpose: a non-empty list would replace the synthesized
    // `dvrKey: backend.id` identity that channels/favorites/playback key off.
    expect(await dvr.fetchDvrs(), isEmpty);
  });

  test('availability call site gates DVR requests and still includes Jellyfin', () async {
    final jellyfinRequests = <Uri>[];
    final jellyfin = jellyfinClient(
      MockClient((request) async {
        jellyfinRequests.add(request.url);
        if (request.url.path != '/LiveTv/Channels') fail('Jellyfin DVR endpoint was not gated: ${request.url}');
        return jsonResponse({'TotalRecordCount': 1, 'Items': const []});
      }),
    );
    final manager = MultiServerManager();
    manager.debugRegisterJellyfinClientForTesting(jellyfin);
    final provider = testMultiServerProvider(manager);
    addTearDown(() {
      provider.dispose();
      manager.dispose();
    });

    await provider.checkLiveTvAvailability();

    expect(jellyfinRequests.map((uri) => uri.path), ['/LiveTv/Channels']);
    expect(provider.liveTvServers.map((server) => (server.serverId, server.dvrKey)), [
      ('jellyfin-machine', 'jellyfin'),
    ]);
  });
}
