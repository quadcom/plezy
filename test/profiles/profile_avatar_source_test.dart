import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/connection/connection.dart';
import 'package:plezy/profiles/profile.dart';
import 'package:plezy/profiles/profile_avatar_source.dart';
import 'package:plezy/profiles/profile_connection.dart';

JellyfinConnection _jellyfin(
  String id, {
  required DateTime createdAt,
  String? primaryImageTag,
  String userId = 'jf-user',
  String baseUrl = 'https://jelly.example',
}) {
  return JellyfinConnection(
    id: id,
    baseUrl: baseUrl,
    serverName: 'Jelly',
    serverMachineId: 'machine-$id',
    userId: userId,
    userName: 'Agent',
    accessToken: 'secret-token',
    deviceId: 'device-1',
    primaryImageTag: primaryImageTag,
    createdAt: createdAt,
  );
}

ProfileConnection _link(String connectionId) {
  return ProfileConnection(profileId: 'local-1', connectionId: connectionId, userIdentifier: 'jf-user');
}

Profile _local([String id = 'local-1']) => Profile.local(id: id, displayName: 'Owner', createdAt: DateTime(2026, 1, 1));

String? _resolve({
  required List<Profile> profiles,
  required Map<String, List<ProfileConnection>> links,
  required Map<String, Connection> connections,
}) {
  return resolveProfileAvatarUrls(
    profiles: profiles,
    connectionsByProfile: links,
    connectionsById: connections,
  )['local-1'];
}

void main() {
  group('resolveProfileAvatarUrls', () {
    test('uses the picture of the oldest linked connection', () {
      final older = _jellyfin('jf-older', createdAt: DateTime(2026, 1, 1), primaryImageTag: 'older-tag');
      final newer = _jellyfin('jf-newer', createdAt: DateTime(2026, 6, 1), primaryImageTag: 'newer-tag');

      final url = _resolve(
        profiles: [_local()],
        // Deliberately newest-first: the registry stream has no ordering
        // guarantee, so resolution must sort rather than take the head.
        links: {
          'local-1': [_link('jf-newer'), _link('jf-older')],
        },
        connections: {'jf-older': older, 'jf-newer': newer},
      );

      expect(url, contains('tag=older-tag'));
    });

    test('falls back to initials when the first connection has no picture', () {
      final first = _jellyfin('jf-first', createdAt: DateTime(2026, 1, 1));
      final second = _jellyfin('jf-second', createdAt: DateTime(2026, 6, 1), primaryImageTag: 'second-tag');

      final url = _resolve(
        profiles: [_local()],
        links: {
          'local-1': [_link('jf-first'), _link('jf-second')],
        },
        connections: {'jf-first': first, 'jf-second': second},
      );

      // "First wins" is literal: we do not skip ahead to a later connection
      // that happens to have an image.
      expect(url, isNull);
    });

    test('breaks a createdAt tie on connection id so the choice is stable', () {
      final sameInstant = DateTime(2026, 1, 1);
      final b = _jellyfin('jf-b', createdAt: sameInstant, primaryImageTag: 'b-tag');
      final a = _jellyfin('jf-a', createdAt: sameInstant, primaryImageTag: 'a-tag');

      final url = _resolve(
        profiles: [_local()],
        links: {
          'local-1': [_link('jf-b'), _link('jf-a')],
        },
        connections: {'jf-b': b, 'jf-a': a},
      );

      expect(url, contains('tag=a-tag'));
    });

    test('ignores links whose connection is gone, including for ordering', () {
      final survivor = _jellyfin('jf-survivor', createdAt: DateTime(2026, 6, 1), primaryImageTag: 'survivor-tag');

      final url = _resolve(
        profiles: [_local()],
        links: {
          'local-1': [_link('jf-removed'), _link('jf-survivor')],
        },
        connections: {'jf-survivor': survivor},
      );

      expect(url, contains('tag=survivor-tag'));
    });

    test('gives no picture to a profile with no links', () {
      expect(_resolve(profiles: [_local()], links: const {}, connections: const {}), isNull);
    });

    test('covers every profile so callers can look up by id', () {
      final map = resolveProfileAvatarUrls(
        profiles: [_local('local-1'), _local('local-2')],
        connectionsByProfile: const {},
        connectionsById: const {},
      );

      expect(map.keys, containsAll(['local-1', 'local-2']));
    });
  });
}
