import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/services/idle_screensaver_pool.dart';

MediaItem _film(String id, {String library = 'films', int? viewCount, MediaKind kind = MediaKind.movie}) =>
    MediaItem.jellyfin(id: id, kind: kind, title: id, serverId: 's1', libraryId: library, viewCount: viewCount);

List<String> _ids(Iterable<MediaItem> items) => [for (final i in items) i.id];

void main() {
  group('Idle screensaver pool (PLAN_SHA_103)', () {
    test('Continue Watching first, then recently added, then random unwatched', () {
      final pool = buildIdleScreensaverPool(
        continueWatching: [_film('cw1'), _film('cw2')],
        recentlyAdded: [_film('new1')],
        randomUnwatched: [_film('rnd1'), _film('rnd2')],
      );
      expect(_ids(pool), ['cw1', 'cw2', 'new1', 'rnd1', 'rnd2']);
    });

    test('films only, each once', () {
      final pool = buildIdleScreensaverPool(
        continueWatching: [
          _film('a'),
          _film('ep', kind: MediaKind.episode),
        ],
        recentlyAdded: [
          _film('a'),
          _film('show', kind: MediaKind.show),
          _film('b'),
        ],
        randomUnwatched: [_film('b'), _film('c')],
      );
      expect(_ids(pool), ['a', 'b', 'c']);
    });

    test('leaves out hidden libraries', () {
      final pool = buildIdleScreensaverPool(
        continueWatching: [_film('kids', library: 'kids')],
        recentlyAdded: [_film('ok')],
        randomUnwatched: [_film('kids2', library: 'kids')],
        hiddenLibraryKeys: {'s1:kids'},
      );
      expect(_ids(pool), ['ok']);
    });

    test('random picks that were watched are dropped', () {
      final pool = buildIdleScreensaverPool(
        continueWatching: const [],
        recentlyAdded: const [],
        randomUnwatched: [_film('seen', viewCount: 2), _film('fresh')],
      );
      expect(_ids(pool), ['fresh']);
    });
  });

  group('Idle screensaver cursor', () {
    test('no repeats until the pool runs out, then starts over without a back-to-back repeat', () {
      final films = [for (var i = 0; i < 5; i++) _film('f$i')];
      final cursor = IdleScreensaverCursor(films, random: Random(7));
      final first = [for (var i = 0; i < 5; i++) cursor.next()!.id];
      expect(first, ['f0', 'f1', 'f2', 'f3', 'f4']);
      final second = [for (var i = 0; i < 5; i++) cursor.next()!.id];
      expect(second.toSet(), first.toSet());
      expect(second.first, isNot('f4'));
    });

    test('empty pool gives nothing', () {
      expect(IdleScreensaverCursor(const []).next(), isNull);
    });
  });

  group('Idle screensaver frame window', () {
    test('first quarter of the film, no spoilers', () {
      expect(idleScreensaverFrameWindow(duration: const Duration(minutes: 120)), const Duration(minutes: 30));
    });

    test('capped at what the first trick-play sheet covers (one download per film)', () {
      expect(
        idleScreensaverFrameWindow(
          duration: const Duration(minutes: 120),
          firstSheetSpan: const Duration(minutes: 16, seconds: 40),
        ),
        const Duration(minutes: 16, seconds: 40),
      );
      expect(
        idleScreensaverFrameWindow(duration: const Duration(minutes: 40), firstSheetSpan: const Duration(minutes: 16)),
        const Duration(minutes: 10),
      );
    });
  });
}
