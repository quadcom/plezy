import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/models/plezyfin_person.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';

// local/plans/plezyfin-pick-pin.md, PlezyFin PLAN_PFN_95. Fakes only: never a real server.
void main() {
  test('reads people with their PIN, lock and admin flags', () async {
    late Uri asked;
    final client = testJellyfinClient(
      handler: (request) async {
        asked = request.url;
        return jsonResponse([
          {
            'Id': 'u1',
            'Name': 'Adrian',
            'PrimaryImageTag': 'tag1',
            'HasPin': false,
            'IsLocked': false,
            'IsAdministrator': true,
            'IsCurrent': true,
          },
          {
            'Id': 'u2',
            'Name': 'Kid',
            'HasPin': true,
            'IsLocked': true,
            'LockedUntil': '2026-12-22T15:30:00Z',
            'IsAdministrator': false,
            'IsCurrent': false,
          },
          {'Id': '', 'Name': 'broken row'},
        ]);
      },
    );
    addTearDown(client.close);

    final people = await client.fetchPlezyFinPeople();

    expect(asked.path, '/PlezyFin/People');
    expect(people.map((p) => p.name), ['Adrian', 'Kid']);
    expect(people.first.isCurrent, isTrue);
    expect(people.first.isAdministrator, isTrue);
    expect(people.last.hasPin, isTrue);
    expect(people.last.lockedUntil, DateTime.utc(2026, 12, 22, 15, 30).toLocal());
    expect(people.last.lockedAt(DateTime.utc(2026, 12, 22, 15)), isTrue);
    expect(people.last.lockedAt(DateTime.utc(2026, 12, 22, 16)), isFalse);
    expect(client.plezyFinPersonImageUrl(people.first), contains('/Users/u1/Images/Primary'));
    expect(client.plezyFinPersonImageUrl(people.last), isNull);
  });

  test('switch sends the PIN and returns the new token', () async {
    late http.Request seen;
    final client = testJellyfinClient(
      handler: (request) async {
        seen = request;
        return jsonResponse({
          'AccessToken': 'new-token',
          'User': {
            'Id': 'u2',
            'Name': 'Kid',
            'Policy': {'IsAdministrator': false},
          },
          'SessionInfo': {},
        });
      },
    );
    addTearDown(client.close);

    final result = await client.switchPlezyFinPerson('u2', pin: '1234');

    expect('${seen.method} ${seen.url.path}', 'POST /PlezyFin/People/u2/Switch');
    expect(jsonDecode(seen.body), {'Pin': '1234'});
    expect(result.accessToken, 'new-token');
    expect(result.userId, 'u2');
    expect(result.userName, 'Kid');
    expect(result.isAdministrator, isFalse);
  });

  test('switch without a PIN sends an empty body', () async {
    late http.Request seen;
    final client = testJellyfinClient(
      handler: (request) async {
        seen = request;
        return jsonResponse({
          'AccessToken': 't',
          'User': {'Id': 'u3', 'Name': 'Guest'},
        });
      },
    );
    addTearDown(client.close);

    await client.switchPlezyFinPerson('u3');
    expect(jsonDecode(seen.body), isEmpty);
  });

  for (final (status, body) in [
    (401, 'Wrong PIN. 3 tries left.'),
    (429, '{"Message":"Locked for 15 minutes.","LockedUntil":"2026-12-22T15:30:00Z"}'),
    (403, 'Set a PIN first.'),
    (400, 'The PIN must be 4 digits.'),
    (404, ''),
  ]) {
    test("a $status refusal carries the server's sentence", () async {
      final client = testJellyfinClient(
        handler: (_) async => http.Response(
          body,
          status,
          headers: body.startsWith('{') ? const {'content-type': 'application/json'} : const {},
        ),
      );
      addTearDown(client.close);

      await expectLater(
        client.switchPlezyFinPerson('u2', pin: '0000'),
        throwsA(
          isA<PlezyFinPeopleException>()
              .having((e) => e.statusCode, 'status', status)
              .having((e) => e.message, 'message', switch (status) {
                429 => 'Locked for 15 minutes.',
                404 => isNull,
                _ => body,
              })
              .having((e) => e.lockedUntil, 'lockedUntil', status == 429 ? isNotNull : isNull),
        ),
      );
    });
  }

  test('set, change and remove own PIN hit their routes', () async {
    final seen = <String>[];
    final client = testJellyfinClient(
      handler: (request) async {
        seen.add('${request.method} ${request.url.path} ${request.body}');
        return http.Response('', 204);
      },
    );
    addTearDown(client.close);

    await client.setMyPlezyFinPin(newPin: '1111');
    await client.setMyPlezyFinPin(currentPin: '1111', newPin: '2222');
    await client.removeMyPlezyFinPin(currentPin: '2222');

    expect(seen, [
      'POST /PlezyFin/People/Me/Pin {"NewPin":"1111"}',
      'POST /PlezyFin/People/Me/Pin {"CurrentPin":"1111","NewPin":"2222"}',
      'DELETE /PlezyFin/People/Me/Pin {"CurrentPin":"2222"}',
    ]);
  });
}
