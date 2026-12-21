import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plezy/media/media_backend.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/metadata_edit/jellyfin_metadata_edit_adapter.dart';
import 'package:plezy/services/jellyfin_client.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';
import '../test_helpers/media_items.dart';

void main() {
  test('a save does not send the name-pair arrays', () async {
    final postedBodies = <String>[];
    final client = _clientForDto(dto: _jellyfinItem(), postedBodies: postedBodies);
    addTearDown(client.close);
    final adapter = JellyfinMetadataEditAdapter(client);
    final draft = await adapter.load(_sourceItem());

    draft.setValue('genre', ['Adventure', 'Comedy']);
    draft.setValue('label', ['family', 'favorite']);

    expect(await adapter.save(draft), isTrue);
    expect(postedBodies, hasLength(1));
    final body = jsonDecode(postedBodies.single) as Map<String, dynamic>;
    expect(body['Genres'], ['Adventure', 'Comedy']);
    expect(body['Tags'], ['family', 'favorite']);
    expect(body.containsKey('GenreItems'), isFalse);
    expect(body.containsKey('TagItems'), isFalse);
  });

  test('a DTO with only name pairs has its genres and tags read from them', () async {
    final client = _clientForDto(dto: _namePairItem(), postedBodies: <String>[]);
    addTearDown(client.close);
    final adapter = JellyfinMetadataEditAdapter(client);

    final draft = await adapter.load(_sourceItem());

    expect(draft.values['label'], ['archive']);
    expect(draft.values['genre'], ['Action']);
  });
}

JellyfinClient _clientForDto({required Map<String, dynamic> dto, required List<String> postedBodies}) {
  final connection = testJellyfinConnection(createdAt: DateTime.fromMillisecondsSinceEpoch(0));
  return JellyfinClient.forTesting(
    connection: connection,
    httpClient: MockClient((request) async {
      if (request.method == 'GET' && request.url.path == '/Users/${connection.userId}/Items/item-1') {
        return jsonResponse(dto);
      }
      if (request.method == 'POST' && request.url.path == '/Items/item-1') {
        postedBodies.add(request.body);
        return http.Response('', 204);
      }
      return http.Response('Unexpected ${request.method} ${request.url}', 500);
    }),
  );
}

MediaItem _sourceItem() {
  return testMediaItem(id: 'item-1', backend: MediaBackend.jellyfin, kind: MediaKind.movie);
}

Map<String, dynamic> _namePairItem() {
  return {
    'Id': 'item-1',
    'Name': 'Movie',
    'Type': 'Movie',
    'Overview': 'Original summary',
    'ProviderIds': <String, String>{},
    'Genres': <String>[],
    'GenreItems': [
      {'Name': 'Action', 'Id': 3},
    ],
    'TagItems': [
      {'Name': 'archive', 'Id': 7},
    ],
  };
}

Map<String, dynamic> _jellyfinItem() {
  return {
    'Id': 'item-1',
    'Name': 'Movie',
    'Type': 'Movie',
    'Overview': 'Original summary',
    'ProviderIds': <String, String>{},
    'Genres': ['Drama'],
    'Tags': ['Favorite'],
  };
}
