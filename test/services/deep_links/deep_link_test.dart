import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/deep_links/deep_link.dart';

void main() {
  group('DeepLink.parse', () {
    test('open', () {
      expect(DeepLink.parse('plezy://open'), isA<OpenDeepLink>());
      expect(DeepLink.parse('PLEZY://OPEN'), isA<OpenDeepLink>());
    });

    test('play by item id, with or without a server', () {
      final withServer = DeepLink.parse('plezy://play?server=abc&id=123') as PlayItemDeepLink;
      expect(withServer.serverId, 'abc');
      expect(withServer.itemId, '123');
      final anyServer = DeepLink.parse('plezy://play?id=123') as PlayItemDeepLink;
      expect(anyServer.serverId, isNull);
      expect(anyServer.itemId, '123');
    });

    test('the launcher shelf content id keeps working', () {
      final link = DeepLink.parse('plezy://play?content_id=plezy_srv1_item_with_underscores') as PlayItemDeepLink;
      expect(link.serverId, 'srv1');
      expect(link.itemId, 'item_with_underscores');
      expect(DeepLink.parse('plezy://play?content_id=other_x'), isNull);
    });

    test('play by catalogue id', () {
      final movie = DeepLink.parse('plezy://play?type=movie&tmdb=603') as PlayCatalogDeepLink;
      expect(movie.kind, CatalogLinkKind.movie);
      expect(movie.tmdb, 603);
      final show = DeepLink.parse('plezy://play?type=show&tvdb=81189&imdb=tt0903747') as PlayCatalogDeepLink;
      expect(show.kind, CatalogLinkKind.show);
      expect(show.tvdb, 81189);
      expect(show.imdb, 'tt0903747');
    });

    test('anything incomplete or foreign is ignored', () {
      for (final raw in [
        'https://example.test/play?id=1',
        'plezy://play',
        'plezy://play?type=movie',
        'plezy://play?type=album&tmdb=1',
        'plezy://play?tmdb=603',
        'plezy://live?channel=5',
        'plezy://',
        '::not a uri',
      ]) {
        expect(DeepLink.parse(raw), isNull, reason: raw);
      }
    });
  });
}
