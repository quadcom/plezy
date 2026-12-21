import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/exceptions/media_server_exceptions.dart';
import 'package:plezy/media/library_query.dart';
import 'package:plezy/media/media_backend.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/media/media_server_client.dart';
import 'package:plezy/services/jellyfin_client.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';
import '../test_helpers/media_items.dart';

class _RequestCapture {
  _RequestCapture(this._respond);

  final http.Response Function(http.Request request) _respond;
  final List<String> log = [];
  final List<({String method, Uri url, String body})> requests = [];

  Future<http.Response> handle(http.Request request) async {
    log.add('${request.method} ${request.url.path}?${request.url.query}');
    requests.add((method: request.method, url: request.url, body: request.body));
    return _respond(request);
  }
}

MediaItem _item({MediaKind kind = MediaKind.movie}) =>
    testMediaItem(id: 'item-1', backend: MediaBackend.jellyfin, kind: kind, serverId: 'srv-1');

Future<void> _reportPlaybackTriple(JellyfinClient client, {String? playSessionId}) async {
  await client.reportPlaybackStarted(
    itemId: 'item-1',
    position: const Duration(seconds: 1),
    playSessionId: playSessionId,
  );
  await client.reportPlaybackProgress(
    itemId: 'item-1',
    position: const Duration(seconds: 2),
    duration: const Duration(minutes: 1),
    playSessionId: playSessionId,
  );
  await client.reportPlaybackStopped(
    itemId: 'item-1',
    position: const Duration(seconds: 3),
    playSessionId: playSessionId,
  );
}

Map<String, Object?> _chapterItem({List<Map<String, Object?>>? chapters}) => {
  'Id': 'item-1',
  'Name': 'Episode',
  'Type': 'Episode',
  'RunTimeTicks': 1200000000,
  'Chapters':
      chapters ??
      [
        {'Name': 'OP', 'StartPositionTicks': 100000000},
        {'Name': 'Episode', 'StartPositionTicks': 450000000},
        {'Name': 'ED', 'StartPositionTicks': 900000000},
      ],
};

void main() {
  group('user-scoped routes', () {
    test('current-user probes use /Users/Me', () async {
      final requests = _RequestCapture((_) => jsonResponse({'Configuration': <String, Object?>{}}));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      expect(await client.checkHealth(), HealthStatus.online);

      expect(requests.log, ['GET /Users/Me?']);
      expect(requests.requests.every((request) => request.body.isEmpty), isTrue);
    });

    test('watched, favorite, and rating writes use the unprefixed routes', () async {
      final requests = _RequestCapture((_) => http.Response('', 204));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);
      final item = _item();

      await client.markWatched(item);
      await client.markUnwatched(item);
      await client.setFavorite(item, true);
      await client.setFavorite(item, false);
      await client.rate(item, 7);
      await client.rate(item, -1);

      expect(requests.log, [
        'POST /UserPlayedItems/item-1?userId=user-1',
        'DELETE /UserPlayedItems/item-1?userId=user-1',
        'POST /UserFavoriteItems/item-1?userId=user-1',
        'DELETE /UserFavoriteItems/item-1?userId=user-1',
        'POST /UserItems/item-1/Rating?userId=user-1&Likes=true',
        'DELETE /UserItems/item-1/Rating?userId=user-1',
      ]);
      expect(requests.requests.every((request) => request.body.isEmpty), isTrue);
    });

    test('Continue Watching reads the resume route and Next Up', () async {
      http.Response respond(http.Request request) => jsonResponse({'Items': <Object?>[], 'TotalRecordCount': 0});

      final requests = _RequestCapture(respond);
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      expect(await client.fetchContinueWatching(count: 1), isEmpty);

      expect(requests.requests.map((request) => '${request.method} ${request.url.path}').toList(), [
        'GET /UserItems/Resume',
        'GET /Shows/NextUp',
      ], reason: requests.log.join('\n'));
      expect(requests.requests.first.url.queryParameters, {
        'userId': 'user-1',
        'Limit': '1',
        // Jellyfin volunteers year/rating and filters its own resume route,
        // but withholds DateCreated (addedAt) unless Fields names it.
        'Fields': 'Overview,DateCreated,ProviderIds',
        'MediaTypes': 'Video',
        'Recursive': 'true',
        'EnableTotalRecordCount': 'false',
        'EnableImageTypes': 'Primary,Backdrop,Logo',
        'ImageTypeLimit': '3',
      });
      expect(requests.requests.every((request) => request.body.isEmpty), isTrue);
    });

    test('trailers and special features use the item routes', () async {
      final requests = _RequestCapture((_) => jsonResponse({'Items': <Object?>[]}));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      expect(await client.fetchExtras('item-1'), isEmpty);

      expect(requests.log, [
        'GET /Items/item-1/LocalTrailers?'
            'userId=user-1&EnableImageTypes=Primary%2CBackdrop%2CLogo&ImageTypeLimit=3',
        'GET /Items/item-1/SpecialFeatures?'
            'userId=user-1&EnableImageTypes=Primary%2CBackdrop%2CLogo&ImageTypeLimit=3',
      ]);
      expect(requests.requests.every((request) => request.body.isEmpty), isTrue);
    });
  });

  group('row played dates', () {
    test('request strings never name UserDataLastPlayedDate', () async {
      final requests = _RequestCapture((_) => jsonResponse({'Items': <Object?>[]}));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      await client.fetchLibraryPagedContent('lib-1', query: const LibraryQuery(limit: 5));
      await client.fetchChildren('season-1');

      for (final request in requests.requests) {
        expect(request.url.query, isNot(contains('UserDataLastPlayedDate')));
      }
    });
  });

  group('Next Up shelf', () {
    test('Jellyfin keeps the single unscoped Next Up request', () async {
      final requests = _RequestCapture(
        (_) => jsonResponse({
          'Items': [
            {'Id': 'next-1', 'Name': 'Next', 'Type': 'Episode'},
          ],
          'TotalRecordCount': 1,
        }),
      );
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      final rows = await client.fetchMoreHubItemsPage('home.nextup', start: 0, size: 10);

      expect(requests.requests.map((request) => request.url.path).toList(), ['/Shows/NextUp']);
      expect(requests.requests.single.url.queryParameters.containsKey('SeriesId'), isFalse);
      expect(rows.items.map((item) => item.id), ['next-1']);
    });
  });

  group('resume semantics', () {
    /// A started movie beside a zero-position episode.
    Map<String, Object?> resumePayload() => {
      'Items': [
        {
          'Id': 'movie-1',
          'Name': 'Half Watched Movie',
          'Type': 'Movie',
          'RunTimeTicks': 9000000000,
          'UserData': {'PlaybackPositionTicks': 2400000000, 'Played': false},
        },
        {
          'Id': 'ep-next',
          'Name': 'Next Episode',
          'Type': 'Episode',
          'RunTimeTicks': 9000000000,
          'UserData': {'PlaybackPositionTicks': 0, 'Played': false},
        },
      ],
      'TotalRecordCount': 2,
    };

    test('Jellyfin keeps its dedicated resume route unfiltered', () async {
      final requests = _RequestCapture((request) {
        if (request.url.path == '/UserItems/Resume') return jsonResponse(resumePayload());
        return jsonResponse({'Items': <Object?>[], 'TotalRecordCount': 0});
      });
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      final hubs = await client.fetchGlobalHubs(limit: 10);
      final continueHub = hubs.firstWhere((hub) => hub.id.endsWith('continue'));

      // Jellyfin's route is already filtered server-side; the client must not
      // second-guess it, and its request shape must be unchanged.
      expect(continueHub.items.map((item) => item.id), ['movie-1', 'ep-next']);
      final resumeRequest = requests.requests.firstWhere((request) => request.url.path == '/UserItems/Resume');
      expect(resumeRequest.url.queryParameters.containsKey('Filters'), isFalse);
      expect(resumeRequest.url.queryParameters.containsKey('SortBy'), isFalse);
    });
  });

  group('Continue Watching ordering', () {
    Map<String, Object?> episodeRow(String id, String seriesId, String created) => {
      'Id': id,
      'Name': id,
      'Type': 'Episode',
      'SeriesId': seriesId,
      'SeriesName': seriesId,
      'DateCreated': created,
    };

    test('Jellyfin still enriches and re-sorts by recency', () async {
      final requests = _RequestCapture((request) {
        final query = request.url.queryParameters;
        if (request.url.path == '/UserItems/Resume') {
          return jsonResponse({'Items': <Object?>[]});
        }
        if (request.url.path == '/Shows/NextUp') {
          return jsonResponse({
            'Items': [
              episodeRow('ep-a', 'series-a', '2020-01-01T00:00:00.0000000Z'),
              episodeRow('ep-b', 'series-b', '2020-01-01T00:00:00.0000000Z'),
            ],
          });
        }
        // The per-series enrichment: series-b was played more recently.
        final parentId = query['ParentId'];
        return jsonResponse({
          'Items': [
            {
              'Id': 'played-$parentId',
              'Type': 'Episode',
              'UserData': {
                'LastPlayedDate': parentId == 'series-b'
                    ? '2026-08-04T21:00:00.0000000Z'
                    : '2026-08-01T21:00:00.0000000Z',
              },
            },
          ],
        });
      });
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      final shelf = await client.fetchContinueWatching(count: 10);

      // series-b enriched to the newer date, so it must lead.
      expect(shelf.map((item) => item.id), ['ep-b', 'ep-a']);
      expect(
        requests.requests.where((request) => request.url.queryParameters.containsKey('ParentId')),
        isNotEmpty,
        reason: 'Jellyfin lost its recency enrichment',
      );
    });
  });

  group('library filter facets', () {
    test('Jellyfin keeps the single aggregate filter request', () async {
      final requests = _RequestCapture(
        (_) => jsonResponse({
          'Genres': ['Action'],
          'OfficialRatings': ['PG'],
          'Tags': ['Archive'],
          'Years': [2024],
        }),
      );
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      final result = await client.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);

      expect(requests.log, ['GET /Items/Filters?userId=user-1&ParentId=lib-1']);
      expect(requests.requests.single.url.queryParameters, {'userId': 'user-1', 'ParentId': 'lib-1'});
      expect(
        requests.requests.where(
          (request) => const {'/Genres', '/OfficialRatings', '/Tags', '/Years'}.contains(request.url.path),
        ),
        isEmpty,
      );
      expect(result.cachedValues['contentRating']!.map((value) => value.key).toList(), ['PG']);
    });
  });

  group('playback session identity', () {
    test('direct streams carry the ApiKey query parameter', () {
      final client = testJellyfinClient();
      addTearDown(client.close);

      final query = Uri.parse(client.buildDirectStreamUrl('item-1')).queryParameters;

      expect(query['ApiKey'], 'token');
      expect(query.containsKey('api_key'), isFalse);
    });

    test('Jellyfin keeps PlaySessionId absent when the caller supplies none', () async {
      final requests = _RequestCapture((_) => http.Response('', 204));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      await _reportPlaybackTriple(client);

      expect(requests.log, [
        'POST /Sessions/Playing?',
        'POST /Sessions/Playing/Progress?',
        'POST /Sessions/Playing/Stopped?',
      ]);
      final bodies = requests.requests.map((request) => jsonDecode(request.body) as Map<String, dynamic>).toList();
      expect(bodies, [
        {
          'ItemId': 'item-1',
          'PositionTicks': 10000000,
          'CanSeek': true,
          'IsPaused': false,
          'IsMuted': false,
          'PlayMethod': 'DirectPlay',
          'RepeatMode': 'RepeatNone',
          'PlaybackOrder': 'Default',
        },
        {
          'ItemId': 'item-1',
          'PositionTicks': 20000000,
          'CanSeek': true,
          'IsPaused': false,
          'IsMuted': false,
          'PlayMethod': 'DirectPlay',
          'RepeatMode': 'RepeatNone',
          'PlaybackOrder': 'Default',
        },
        {'ItemId': 'item-1', 'PositionTicks': 30000000, 'Failed': false},
      ]);
      expect(bodies.every((body) => !body.containsKey('PlaySessionId')), isTrue);
    });
  });

  group('playlists', () {
    test('Jellyfin keeps MediaTypes and lets the DTO media type win over the requested label', () async {
      final requests = _RequestCapture((request) {
        final requestedType = request.url.queryParameters['MediaTypes'];
        return jsonResponse({
          'Items': [
            {
              'Id': 'playlist-${requestedType!.toLowerCase()}',
              'Name': '$requestedType Playlist',
              'Type': 'Playlist',
              'MediaType': requestedType == 'Video' ? 'Audio' : 'Video',
            },
          ],
          'TotalRecordCount': 1,
        });
      });
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      final video = await client.fetchPlaylistsPage(playlistType: 'video');
      final audio = await client.fetchPlaylistsPage(playlistType: 'audio');

      expect(requests.requests.map((request) => '${request.method} ${request.url.path}').toList(), [
        'GET /Items',
        'GET /Items',
      ], reason: requests.log.join('\n'));
      expect(requests.requests.map((request) => request.url.queryParameters['MediaTypes']).toList(), [
        'Video',
        'Audio',
      ]);
      for (final request in requests.requests) {
        expect(request.url.queryParameters['IncludeItemTypes'], 'Playlist');
        expect(request.body, isEmpty);
      }
      expect(video.items.single.playlistType, 'audio');
      expect(audio.items.single.playlistType, 'video');
    });
  });

  group('Continue Watching removal', () {
    test('Jellyfin still refuses Continue Watching removal without a request', () async {
      final requests = _RequestCapture((_) => http.Response('', 204));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      // Jellyfin 10.11 404s on both HideFromResume spellings, so the operation
      // must stay unsupported and issue nothing.
      await expectLater(
        client.removeFromContinueWatching(testMediaItem(id: 'item-1', backend: MediaBackend.jellyfin)),
        throwsA(isA<UnsupportedError>()),
      );
      expect(requests.log, isEmpty);
      expect(client.capabilities.continueWatchingRemoval, isFalse);
    });
  });

  group('mark-watched clears a surviving resume position', () {
    // Continue Watching membership on this API is `PlaybackPositionTicks > 0`
    // alone, so a played item that keeps a position is pinned to the shelf
    // forever. markWatched must assert that postcondition, not assume it
    // (#1812).
    http.Response Function(http.Request) respondWithPosition(int ticks) {
      return (request) {
        if (request.url.path.endsWith('/UserData')) return http.Response('', 204);
        return jsonResponse({'ItemId': 'item-1', 'Played': true, 'PlaybackPositionTicks': ticks});
      };
    }

    test('Jellyfin clears it through the unprefixed user-data route', () async {
      final requests = _RequestCapture(respondWithPosition(12000000000));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      await client.markWatched(_item());

      expect(requests.log, [
        'POST /UserPlayedItems/item-1?userId=user-1',
        'POST /UserItems/item-1/UserData?userId=user-1',
      ]);
      expect(jsonDecode(requests.requests.last.body), {'PlaybackPositionTicks': 0});
    });

    test('a mark that already zeroed the position issues no follow-up write', () async {
      // The normal case. A second request on every mark would double the cost
      // of the app's most common watch-state write.
      final requests = _RequestCapture(respondWithPosition(0));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      await client.markWatched(_item());

      expect(requests.log, ['POST /UserPlayedItems/item-1?userId=user-1']);
    });

    test('a body without UserData is left alone', () async {
      // Older servers answer the played toggle with 204 and no DTO; there is
      // nothing to assert against, so do not guess.
      final requests = _RequestCapture((_) => http.Response('', 204));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      await client.markWatched(_item());

      expect(requests.log, ['POST /UserPlayedItems/item-1?userId=user-1']);
    });

    test('a failed clear surfaces as MediaServerHttpException', () async {
      final requests = _RequestCapture((request) {
        if (request.url.path.endsWith('/UserData')) return http.Response('nope', 500);
        return jsonResponse({'ItemId': 'item-1', 'Played': true, 'PlaybackPositionTicks': 12000000000});
      });
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      await expectLater(client.markWatched(_item()), throwsA(isA<MediaServerHttpException>()));
    });
  });

  group('name-pair item fields', () {
    test('tags and genres survive the browse path via the name-pair arrays', () async {
      // The plain arrays are absent and the name-pair siblings carry the
      // values. Reading only `Tags` would drop every label.
      final client = testJellyfinClient(
        handler: (_) async => jsonResponse({
          'Id': '7330',
          'Name': 'Movie 001',
          'Type': 'Movie',
          'Genres': <String>[],
          'GenreItems': [
            {'Name': 'Action', 'Id': 3},
            {'Name': 'Science Fiction', 'Id': 4},
          ],
          'TagItems': [
            {'Name': 'smoke-label', 'Id': 7},
          ],
        }),
      );
      addTearDown(client.close);

      final item = (await client.fetchItem('7330'))!;

      expect(item.labels, ['smoke-label']);
      expect(item.genres, ['Action', 'Science Fiction']);
      expect(item.backend, MediaBackend.jellyfin);
    });

    test('Jellyfin keeps reading the plain arrays and ignores absent name pairs', () async {
      final client = testJellyfinClient(
        handler: (_) async => jsonResponse({
          'Id': 'item-1',
          'Name': 'Movie',
          'Type': 'Movie',
          'Genres': ['Drama'],
          'Tags': ['archive'],
        }),
      );
      addTearDown(client.close);

      final item = (await client.fetchItem('item-1'))!;

      expect(item.genres, ['Drama']);
      expect(item.labels, ['archive']);
    });

    test('the plain array wins when a server sends both', () async {
      final client = testJellyfinClient(
        handler: (_) async => jsonResponse({
          'Id': '1',
          'Name': 'Both',
          'Type': 'Movie',
          'Tags': ['plain'],
          'TagItems': [
            {'Name': 'pair'},
          ],
        }),
      );
      addTearDown(client.close);

      expect((await client.fetchItem('1'))!.labels, ['plain']);
    });
  });

  group('feature gates', () {
    test('lyrics come from the lyrics route', () async {
      final requests = _RequestCapture(
        (_) => jsonResponse({
          'Lyrics': [
            {'Text': 'Line one'},
          ],
        }),
      );
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      final lyrics = await client.fetchLyrics(_item(kind: MediaKind.track));

      expect(requests.log, ['GET /Audio/item-1/Lyrics?']);
      expect(lyrics, isNotNull);
      expect(lyrics!.lines.map((line) => line.text).toList(), ['Line one']);
    });

    test('Jellyfin keeps requesting native media segments for playback markers', () async {
      final requests = _RequestCapture((request) {
        if (request.url.path == '/Users/user-1/Items/item-1') {
          return jsonResponse(_chapterItem(chapters: const []));
        }
        if (request.url.path == '/MediaSegments/item-1') {
          return jsonResponse({
            'Items': [
              {'Type': 'Intro', 'StartTicks': 50000000, 'EndTicks': 450000000},
            ],
          });
        }
        return http.Response('unexpected ${request.url}', 500);
      });
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      final extras = await client.fetchPlaybackExtras('item-1');

      expect(requests.requests.map((request) => '${request.method} ${request.url.path}').toList(), [
        'GET /Users/user-1/Items/item-1',
        'GET /MediaSegments/item-1',
      ], reason: requests.log.join('\n'));
      expect(requests.requests.last.url.query, isEmpty);
      expect(extras.markers.map((marker) => marker.type).toList(), ['intro']);
      expect(extras.markers.single.startTimeOffset, 5000);
      expect(extras.markers.single.endTimeOffset, 45000);
    });

    test('scrub thumbnails are advertised without network traffic', () {
      final requests = _RequestCapture((_) => http.Response('unexpected', 500));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      expect(client.capabilities.scrubThumbnails, isTrue);
      expect(requests.log, isEmpty);
    });
  });

  group('artwork upload', () {
    // Jellyfin 10.11 rejects a raw binary body with HTTP 500 (`Error
    // processing request.`) and accepts the base64 form with 204.
    test('artwork is sent as base64 text, not raw bytes', () async {
      final requests = _RequestCapture((_) => http.Response('', 204));
      final client = testJellyfinClient(handler: requests.handle);
      addTearDown(client.close);

      const bytes = [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10];
      final ok = await client.uploadItemImage('item-1', imageType: 'Primary', bytes: bytes, contentType: 'image/jpeg');

      expect(ok, isTrue);
      expect(requests.log, ['POST /Items/item-1/Images/Primary?']);
      final sent = requests.requests.single;
      expect(sent.body, base64Encode(bytes));
      // The decoded payload must still be the original image.
      expect(base64Decode(sent.body), bytes);
    });
  });
}
