import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/media/library_filter_result.dart';
import 'package:plezy/media/media_filter.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/services/jellyfin_client.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';

/// PlezyFin's picture / sound library filters (PLAN_SHA_114 stage 3, server
/// side PLAN_PFN_151): offered only when the server lists `media-filters`;
/// the slow value counts are asked for once, in the background, and the
/// listing never waits on them.
void main() {
  Map<String, Object?> info({List<String>? features}) => {
    'Id': 'server-1',
    'PlezyFinVersion': '3',
    'PlezyFinFeatures': ?features,
  };

  Map<String, Object?> facets() => {
    'Genres': ['Drama'],
    'Years': [2024],
  };

  Map<String, Object?> counts() => {
    'VideoRanges': [
      {'Value': 'SDR', 'Count': 40},
      {'Value': 'HDR10', 'Count': 12},
      {'Value': 'HLG', 'Count': 0},
      {'Value': 'DolbyVision', 'Count': 5},
      {'Value': 'Bogus', 'Count': 3},
    ],
    'DvProfiles': [
      {'Value': 8, 'Count': 4},
      {'Value': '5', 'Count': 1},
    ],
    'VideoCodecs': [
      {'Value': 'h264', 'Count': 30},
      {'Value': 'hevc', 'Count': 20},
      {'Value': 'prores', 'Count': 1},
    ],
    'AudioFormats': [
      {'Value': 'Atmos', 'Count': 9},
      {'Value': 'DTSHDMA', 'Count': 3},
    ],
  };

  JellyfinClient client(
    List<http.Request> requests, {
    List<String>? features = const ['media-filters'],
    Future<http.Response> Function()? mediaFilters,
  }) {
    final c = testJellyfinClient(
      handler: (request) async {
        requests.add(request);
        return switch (request.url.path) {
          '/System/Info/Public' => jsonResponse(info(features: features)),
          '/Items/Filters' => jsonResponse(facets()),
          '/PlezyFin/MediaFilters' => (mediaFilters ?? () async => jsonResponse(counts()))(),
          _ => jsonResponse(<String, Object?>{}),
        };
      },
    );
    addTearDown(c.close);
    return c;
  }

  Iterable<http.Request> countRequests(List<http.Request> requests) =>
      requests.where((request) => request.url.path == '/PlezyFin/MediaFilters');

  List<String> fields(LibraryFilterResult result) => result.filters.map((filter) => filter.filter).toList();

  test('a server without the feature offers none of the four and is never asked for counts', () async {
    final requests = <http.Request>[];
    final c = client(requests, features: null);

    final result = await c.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);

    expect(fields(result), isNot(anyOf(contains('videoRange'), contains('dvProfile'))));
    expect(fields(result), isNot(anyOf(contains('videoCodec'), contains('audioFormat'))));
    expect(result.cachedValues.containsKey('videoRange'), isFalse);
    expect(countRequests(requests), isEmpty);
  });

  test('the feature adds four filters with every choice, without waiting on the slow counts', () async {
    final requests = <http.Request>[];
    final answer = Completer<http.Response>();
    final c = client(requests, mediaFilters: () => answer.future);

    // The counts never answer during the listing: it must not wait on them.
    final result = await c.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);

    expect(fields(result), containsAll(MediaFilterField.plezyFinMediaFields));
    // Next to resolution, before the yes/no file facts.
    expect(fields(result).indexOf('videoRange'), fields(result).indexOf('resolution') + 1);
    final byField = {for (final filter in result.filters) filter.filter: filter};
    for (final field in MediaFilterField.plezyFinMediaFields) {
      expect(byField[field]!.editorKind, FilterEditorKind.valueList, reason: field);
      expect(byField[field]!.singleChoice, isFalse, reason: field);
      expect(byField[field]!.supportsExclusion, isFalse, reason: field);
    }
    expect(result.cachedValues['videoRange']!.map((v) => v.key), ['SDR', 'HDR10', 'HDR10Plus', 'HLG', 'DolbyVision']);
    expect(result.cachedValues['videoRange']!.map((v) => v.title), ['SDR', 'HDR10', 'HDR10+', 'HLG', 'Dolby Vision']);
    expect(result.cachedValues['videoRange']![1].subtitle, contains('HDR10 base'));
    expect(result.cachedValues['dvProfile']!.map((v) => v.title), ['Profile 5', 'Profile 7', 'Profile 8']);
    expect(result.cachedValues['videoCodec']!.map((v) => v.title), [
      'HEVC',
      'H.264',
      'AV1',
      'VP9',
      'MPEG-2',
      'VC-1',
      'MPEG-4',
    ]);
    expect(result.cachedValues['audioFormat']!.map((v) => v.key), MediaFilterField.audioFormatValues);
    expect(result.cachedValues['audioFormat']!.map((v) => v.title), [
      'Dolby Atmos',
      'DTS:X',
      'Dolby TrueHD',
      'DTS-HD MA',
      'DTS',
      'Dolby Digital Plus',
      'Dolby Digital',
      'AAC',
      'FLAC',
      'PCM',
      'Opus',
      'MP3',
    ]);

    // The counts were asked for in the background, once, scoped to the
    // library and user.
    expect(countRequests(requests), hasLength(1));
    final asked = countRequests(requests).single.url.queryParameters;
    expect(asked['parentId'], 'lib-1');
    expect(asked['userId'], 'user-1');

    // Another listing and the browse tab's follow-up join the same request.
    await c.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);
    final pending = c.fetchLibraryMediaFilterValues('lib-1');
    expect(countRequests(requests), hasLength(1));

    answer.complete(jsonResponse(counts()));
    final values = await pending;
    expect(values!['videoRange']!.map((v) => v.key), ['SDR', 'HDR10', 'DolbyVision']);

    // Kept: the next listing narrows to the library's own values with no new
    // request.
    final again = await c.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);
    expect(again.cachedValues['videoRange']!.map((v) => v.key), ['SDR', 'HDR10', 'DolbyVision']);
    expect(again.cachedValues['audioFormat']!.map((v) => v.title), ['Dolby Atmos', 'DTS-HD MA']);
    expect(countRequests(requests), hasLength(1));
  });

  test('a show library gets the four too; music gets none and asks nothing', () async {
    final requests = <http.Request>[];
    final c = client(requests);

    final shows = await c.fetchLibraryFiltersWithValues('tv-1', libraryKind: MediaKind.show);
    expect(fields(shows), containsAll(MediaFilterField.plezyFinMediaFields));

    final musicRequestsBefore = requests.length;
    final music = await c.fetchLibraryFiltersWithValues('music-1', libraryKind: MediaKind.artist);
    expect(fields(music), isNot(contains('videoRange')));
    expect(requests.skip(musicRequestsBefore).where((r) => r.url.path == '/PlezyFin/MediaFilters'), isEmpty);
  });

  test('a field the library has no values for is left out once the counts are known', () async {
    final requests = <http.Request>[];
    final c = client(
      requests,
      mediaFilters: () async => jsonResponse({
        'VideoRanges': [
          {'Value': 'SDR', 'Count': 10},
        ],
        'DvProfiles': <Object?>[],
        'VideoCodecs': [
          {'Value': 'h264', 'Count': 10},
        ],
        'AudioFormats': [
          {'Value': 'AAC', 'Count': 10},
        ],
      }),
    );

    await c.fetchLibraryMediaFilterValues('lib-1');
    final result = await c.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);

    expect(fields(result), containsAll(['videoRange', 'videoCodec', 'audioFormat']));
    expect(fields(result), isNot(contains('dvProfile')));
    expect(countRequests(requests), hasLength(1));
  });

  test('failed counts leave the fixed lists, and are not asked again straight away', () async {
    final requests = <http.Request>[];
    final c = client(requests, mediaFilters: () async => jsonResponse({'error': 'busy'}, status: 500));

    final result = await c.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);
    expect(await c.fetchLibraryMediaFilterValues('lib-1'), isNull);
    expect(result.cachedValues['videoRange']!.map((v) => v.key), MediaFilterField.videoRangeValues);

    final again = await c.fetchLibraryFiltersWithValues('lib-1', libraryKind: MediaKind.movie);
    expect(again.cachedValues['dvProfile']!.map((v) => v.key), MediaFilterField.dvProfileValues);
    expect(await c.fetchLibraryMediaFilterValues('lib-1'), isNull);
    expect(countRequests(requests), hasLength(1));
  });

  test('the counts answer is read into friendly labels, unknown range names and empty counts dropped', () {
    final values = PlezyFinMediaFilters.parseValues(counts())!;

    expect(values['videoRange']!.map((v) => v.key), ['SDR', 'HDR10', 'DolbyVision']);
    expect(values['dvProfile']!.map((v) => (v.key, v.title)), [('5', 'Profile 5'), ('8', 'Profile 8')]);
    expect(values['videoCodec']!.map((v) => (v.key, v.title)), [
      ('h264', 'H.264'),
      ('hevc', 'HEVC'),
      ('prores', 'PRORES'),
    ]);
    expect(values['audioFormat']!.map((v) => v.title), ['Dolby Atmos', 'DTS-HD MA']);
    expect(PlezyFinMediaFilters.parseValues('nope'), isNull);
  });
}
