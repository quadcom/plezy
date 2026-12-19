import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';

// local/plans/server-picks-trailer.md (PLAN_SHA_90), PlezyFin PLAN_PFN_147.
void main() {
  const trailerDto = {
    'Id': 'monster-s04-trailer',
    'Name': 'Monster S04 Trailer',
    'Type': 'Trailer',
    'MediaType': 'Video',
    'RunTimeTicks': 1500000000,
  };

  test('a season gets its own trailer', () async {
    late Uri asked;
    final client = testJellyfinClient(
      handler: (request) async {
        asked = request.url;
        return jsonResponse({'Trailer': trailerDto, 'Reason': 'season'});
      },
    );
    addTearDown(client.close);
    final pick = await client.plezyFinTrailer('season-4');
    expect(asked.path, '/PlezyFin/Trailer/season-4');
    expect(pick?.trailer?.id, 'monster-s04-trailer');
    expect(pick?.isShowTrailer, isFalse);
  });

  test('a season without one gets the show\'s, marked as the show\'s', () async {
    final client = testJellyfinClient(
      handler: (_) async => jsonResponse({'Trailer': trailerDto, 'Reason': 'newest-season'}),
    );
    addTearDown(client.close);
    final pick = await client.plezyFinTrailer('season-2');
    expect(pick?.trailer?.id, 'monster-s04-trailer');
    expect(pick?.isShowTrailer, isTrue);
  });

  test('no trailer is an answer: no button', () async {
    final client = testJellyfinClient(handler: (_) async => jsonResponse({'Trailer': null, 'Reason': null}));
    addTearDown(client.close);
    final pick = await client.plezyFinTrailer('ahsoka');
    expect(pick, isNotNull);
    expect(pick!.trailer, isNull);
  });

  test('an older server (404) or a failure leaves the choice to Plezy', () async {
    final missing = testJellyfinClient(handler: (_) async => http.Response('', 404));
    addTearDown(missing.close);
    expect(await missing.plezyFinTrailer('x'), isNull);

    final failing = testJellyfinClient(handler: (_) async => http.Response('boom', 500));
    addTearDown(failing.close);
    expect(await failing.plezyFinTrailer('x'), isNull);
  });
}
