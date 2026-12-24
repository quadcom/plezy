import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/services/jellyfin_client.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';

/// PlezyFin's 1080p screensaver stills (PLAN_SHA_106 step 2, server side
/// PLAN_PFN_150): asked for only when the server lists the feature, once per
/// film, with 404s and failures handled.
void main() {
  Map<String, Object?> info({List<String>? features}) => {
    'Id': 'server-1',
    'PlezyFinVersion': '3',
    'PlezyFinFeatures': ?features,
  };

  Map<String, Object?> still(int index, int ms) => {
    'Index': index,
    'PositionMs': ms,
    'Width': 1920,
    'Height': 804,
    'Tag': 'tag$index',
  };

  JellyfinClient client(
    List<String> paths, {
    List<String>? features = const ['screensaver-stills'],
    required Future<http.Response> Function(http.Request request) stills,
  }) {
    final c = testJellyfinClient(
      handler: (request) async {
        paths.add(request.url.path);
        if (request.url.path == '/System/Info/Public') return jsonResponse(info(features: features));
        if (request.url.path.startsWith('/PlezyFin/Stills/')) return stills(request);
        return jsonResponse(<String, Object?>{});
      },
    );
    addTearDown(c.close);
    return c;
  }

  test('a server without the feature is never asked for stills', () async {
    final paths = <String>[];
    final c = client(paths, features: null, stills: (_) async => jsonResponse({}));

    expect(await c.fetchScreensaverStills('m1'), isNull);
    expect(await c.plezyFinFeatures(), isEmpty);
    expect(paths.where((p) => p.startsWith('/PlezyFin/Stills')), isEmpty);
  });

  test('ready stills come back in film order, asked for once per film', () async {
    final paths = <String>[];
    final c = client(
      paths,
      stills: (_) async => jsonResponse({
        'Status': 'ready',
        'Items': [still(1, 600000), still(0, 120000), still(2, 1200000)],
      }),
    );

    final first = await c.fetchScreensaverStills('m1');
    final again = await c.fetchScreensaverStills('m1');

    expect(first!.status, ScreensaverStillsStatus.ready);
    expect(first.stills.map((s) => s.index), [0, 1, 2]);
    expect(first.stills.first.position, const Duration(minutes: 2));
    expect(again!.stills, hasLength(3));
    expect(paths.where((p) => p == '/PlezyFin/Stills/m1'), hasLength(1));
    expect(paths.where((p) => p == '/System/Info/Public'), hasLength(1));
  });

  test('two asks at once share one request', () async {
    final paths = <String>[];
    final c = client(
      paths,
      stills: (_) async => jsonResponse({
        'Status': 'ready',
        'Items': [still(0, 1000)],
      }),
    );

    final both = await Future.wait([c.fetchScreensaverStills('m1'), c.fetchScreensaverStills('m1')]);

    expect(both.every((r) => r!.stills.length == 1), isTrue);
    expect(paths.where((p) => p == '/PlezyFin/Stills/m1'), hasLength(1));
  });

  test('pending and none carry no stills; pending is not asked again straight away', () async {
    final paths = <String>[];
    final c = client(
      paths,
      stills: (request) async => jsonResponse({
        'Status': request.url.path.endsWith('p1') ? 'pending' : 'none',
        'Items': [still(0, 1000)],
      }),
    );

    final pending = await c.fetchScreensaverStills('p1');
    final none = await c.fetchScreensaverStills('n1');
    await c.fetchScreensaverStills('p1');

    expect(pending!.status, ScreensaverStillsStatus.pending);
    expect(pending.stills, isEmpty);
    expect(none!.status, ScreensaverStillsStatus.none);
    expect(none.stills, isEmpty);
    expect(paths.where((p) => p == '/PlezyFin/Stills/p1'), hasLength(1));
  });

  test('an unknown film (404) counts as none and is remembered', () async {
    final paths = <String>[];
    final c = client(paths, stills: (_) async => http.Response('', 404));

    final result = await c.fetchScreensaverStills('gone');
    await c.fetchScreensaverStills('gone');

    expect(result!.status, ScreensaverStillsStatus.none);
    expect(paths.where((p) => p == '/PlezyFin/Stills/gone'), hasLength(1));
  });

  test('a failed ask gives null and is tried again next time', () async {
    final paths = <String>[];
    final c = client(paths, stills: (_) async => http.Response('', 500));

    expect(await c.fetchScreensaverStills('m1'), isNull);
    expect(await c.fetchScreensaverStills('m1'), isNull);
    expect(paths.where((p) => p == '/PlezyFin/Stills/m1'), hasLength(2));
  });

  test('the image path carries the index and tag', () {
    final c = testJellyfinClient();
    addTearDown(c.close);
    const s = ScreensaverStill(index: 4, position: Duration(minutes: 9), width: 1920, height: 804, tag: 'a1 b2');

    expect(c.screensaverStillPath('m1', s), '/PlezyFin/Stills/m1/4?tag=a1+b2');
  });

  test('bad entries are dropped', () {
    final result = ScreensaverStills.fromJson({
      'Status': 'ready',
      'Items': [
        still(0, 1000),
        {'Index': 1},
        'junk',
      ],
    });

    expect(result.stills.map((s) => s.index), [0]);
  });
}
