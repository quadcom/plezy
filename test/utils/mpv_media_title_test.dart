import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/utils/mpv_media_title.dart';

import '../test_helpers/media_items.dart';

void main() {
  group('mpvMediaTitle', () {
    test('an episode is "Show - SxxEyy - Name"', () {
      final item = testMediaItem(
        kind: MediaKind.episode,
        title: 'Pilot',
        grandparentTitle: 'The Show',
        parentIndex: 1,
        index: 2,
      );
      expect(mpvMediaTitle(item), 'The Show - S01E02 - Pilot');
    });

    test('an episode without numbers keeps show and name', () {
      final item = testMediaItem(kind: MediaKind.episode, title: 'Special', grandparentTitle: 'The Show');
      expect(mpvMediaTitle(item), 'The Show - Special');
    });

    test('a movie gets its year', () {
      expect(mpvMediaTitle(testMediaItem(kind: MediaKind.movie, title: 'Alien', year: 1979)), 'Alien (1979)');
    });

    test('nothing known falls back to Plezy, never an address', () {
      expect(mpvMediaTitle(null), 'Plezy');
      expect(mpvMediaTitle(testMediaItem(kind: MediaKind.movie, title: '  ')), 'Plezy');
    });
  });
}
