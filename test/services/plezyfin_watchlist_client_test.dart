import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/models/plezyfin_watchlist.dart';
import 'package:plezy/services/jellyfin_client.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';

// local/plans/plezyfin-watchlist.md, PlezyFin PLAN_PFN_94.
void main() {
  const filmDto = {'Id': 'film-1', 'Name': 'Fight Club', 'Type': 'Movie', 'ProductionYear': 1999};

  test('reads the list, newest first, with each library item', () async {
    late Uri asked;
    final client = testJellyfinClient(
      handler: (request) async {
        asked = request.url;
        return jsonResponse({
          'Items': [
            {
              'Id': 'e1',
              'Kind': 'Movie',
              'ProviderIds': {'Tmdb': '550'},
              'Name': 'Fight Club',
              'Item': filmDto,
            },
            {
              'Id': 'e2',
              'Kind': 'Series',
              'ProviderIds': {'Tvdb': '1'},
              'Name': 'Gone Show',
              'Item': null,
            },
          ],
          'TotalRecordCount': 2,
        });
      },
    );
    addTearDown(client.close);

    final page = await client.fetchPlezyFinWatchlist(startIndex: 0, limit: 50);

    expect(asked.path, '/PlezyFin/Watchlist');
    expect(asked.queryParameters['startIndex'], '0');
    expect(asked.queryParameters['limit'], '50');
    expect(page.entries.map((e) => e.id), ['e1', 'e2']);
    expect(page.entries.first.item?.id, 'film-1');
    expect(page.entries.last.item, isNull);
  });

  test('add, remove and remove-by-entry hit their routes', () async {
    final seen = <String>[];
    final client = testJellyfinClient(
      handler: (request) async {
        seen.add('${request.method} ${request.url.path}');
        return request.method == 'POST' ? jsonResponse({'Id': 'e1'}) : http.Response('', 204);
      },
    );
    addTearDown(client.close);

    await client.addToPlezyFinWatchlist('film-1');
    await client.removeFromPlezyFinWatchlist('film-1');
    await client.removePlezyFinWatchlistEntry('e9');

    expect(seen, [
      'POST /PlezyFin/Watchlist/film-1',
      'DELETE /PlezyFin/Watchlist/film-1',
      'DELETE /PlezyFin/Watchlist/Entries/e9',
    ]);
  });

  test("a 400 refusal carries the server's sentence", () async {
    final client = testJellyfinClient(
      handler: (_) async => http.Response('Only films and whole shows can go on the watchlist.', 400),
    );
    addTearDown(client.close);

    await expectLater(
      client.addToPlezyFinWatchlist('season-1'),
      throwsA(
        isA<PlezyFinWatchlistException>().having(
          (e) => e.message,
          'message',
          'Only films and whole shows can go on the watchlist.',
        ),
      ),
    );
  });

  test('the Watchlist page lists the entries that have an item', () async {
    final client = testJellyfinClient(
      handler: (_) async => jsonResponse({
        'Items': [
          {'Id': 'e1', 'Kind': 'Movie', 'Name': 'Fight Club', 'Item': filmDto},
          {'Id': 'e2', 'Kind': 'Movie', 'Name': 'Gone', 'Item': null},
        ],
        'TotalRecordCount': 2,
      }),
    );
    addTearDown(client.close);

    final page = await client.fetchMoreHubItemsPage(plezyFinWatchlistHubId, start: 0, size: 50);

    expect(page.items.map((i) => i.id), ['film-1']);
    expect(page.totalCount, 1);
  });

  test('plezyFinErrorText ignores HTML and empty bodies', () {
    expect(plezyFinErrorText({'Message': 'No id.'}), 'No id.');
    expect(plezyFinErrorText('<html>bad</html>'), isNull);
    expect(plezyFinErrorText(''), isNull);
    expect(plezyFinErrorText(null), isNull);
  });
}
