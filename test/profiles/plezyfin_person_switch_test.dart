import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/connection/connection.dart';
import 'package:plezy/connection/connection_registry.dart';
import 'package:plezy/database/app_database.dart';
import 'package:plezy/models/plezyfin_person.dart';
import 'package:plezy/profiles/plezyfin_person_switch.dart';
import 'package:plezy/profiles/profile_connection.dart';
import 'package:plezy/profiles/profile_connection_registry.dart';

import '../test_helpers/prefs.dart';

JellyfinConnection _conn(String userId) => JellyfinConnection(
  id: 'machine/$userId',
  baseUrl: 'https://plezyfin.local',
  baseUrls: const ['https://plezyfin.local'],
  serverName: 'PlezyFin',
  serverMachineId: 'machine',
  userId: userId,
  userName: userId,
  accessToken: 'token-$userId',
  deviceId: 'device-1',
  isAdministrator: true,
  primaryImageTag: 'old-tag',
  createdAt: DateTime.fromMillisecondsSinceEpoch(1_000_000),
);

// local/plans/plezyfin-pick-pin.md: the new token is stored before anything else talks to the server.
void main() {
  late AppDatabase db;
  late ConnectionRegistry connections;
  late ProfileConnectionRegistry joins;

  setUp(() async {
    resetSharedPreferencesForTest();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    connections = ConnectionRegistry(db);
    joins = ProfileConnectionRegistry(db);
  });

  tearDown(() => db.close());

  test('moves the profile to the new person with the new token, keeping it default', () async {
    final from = _conn('adrian');
    await connections.upsert(from);
    await joins.upsert(
      const ProfileConnection(
        profileId: 'p1',
        connectionId: 'machine/adrian',
        userToken: 'token-adrian',
        userIdentifier: 'adrian',
      ),
      makeDefault: true,
    );

    final next = await savePlezyFinPersonSwitch(
      connections: connections,
      profileConnections: joins,
      profileId: 'p1',
      from: from,
      result: const PlezyFinSwitchResult(accessToken: 'kid-token', userId: 'kid', userName: 'Kid'),
      now: DateTime(2026, 12, 22),
    );

    expect(next.id, 'machine/kid');
    expect(next.accessToken, 'kid-token');
    expect(next.isAdministrator, isFalse);
    expect(next.primaryImageTag, isNull, reason: 'the old person\'s picture must not stay');
    expect(next.baseUrls, from.baseUrls);
    expect(next.deviceId, from.deviceId);

    final stored = await connections.list();
    final kid = stored.whereType<JellyfinConnection>().singleWhere((c) => c.id == 'machine/kid');
    expect(kid.accessToken, 'kid-token');

    final rows = await joins.listForProfile('p1');
    expect(rows.map((r) => r.connectionId), ['machine/kid']);
    expect(rows.single.userToken, 'kid-token');
    expect(rows.single.userIdentifier, 'kid');
    expect(rows.single.isDefault, isTrue);
  });

  test('switching back to the same person just refreshes the token', () async {
    final from = _conn('adrian');
    await connections.upsert(from);
    await joins.upsert(
      const ProfileConnection(
        profileId: 'p1',
        connectionId: 'machine/adrian',
        userToken: 'token-adrian',
        userIdentifier: 'adrian',
      ),
    );

    await savePlezyFinPersonSwitch(
      connections: connections,
      profileConnections: joins,
      profileId: 'p1',
      from: from,
      result: const PlezyFinSwitchResult(
        accessToken: 'fresh',
        userId: 'adrian',
        userName: 'adrian',
        isAdministrator: true,
      ),
    );

    final rows = await joins.listForProfile('p1');
    expect(rows.single.connectionId, 'machine/adrian');
    expect(rows.single.userToken, 'fresh');
  });

  test('another profile on the old person keeps its row', () async {
    final from = _conn('adrian');
    await connections.upsert(from);
    for (final profile in ['p1', 'p2']) {
      await joins.upsert(
        ProfileConnection(profileId: profile, connectionId: 'machine/adrian', userToken: 't', userIdentifier: 'adrian'),
      );
    }

    await savePlezyFinPersonSwitch(
      connections: connections,
      profileConnections: joins,
      profileId: 'p1',
      from: from,
      result: const PlezyFinSwitchResult(accessToken: 'kid-token', userId: 'kid', userName: 'Kid'),
    );

    expect((await joins.listForProfile('p2')).single.connectionId, 'machine/adrian');
    expect((await connections.list()).map((c) => c.id), containsAll(['machine/adrian', 'machine/kid']));
  });
}
