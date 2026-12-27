import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/transcode_start_position.dart';

/// PLAN_SHA_115 step 1: a converted stream names where the player is about to
/// start as `PlezyStartTicks` on its master playlist URL — never
/// `StartTimeTicks`, which the server copies onto every segment URL and the
/// segment route refuses.
void main() {
  const master = 'https://jf.example/Videos/item-1/master.m3u8?MediaSourceId=src-1&PlaySessionId=ps-1&ApiKey=secret';

  group('withTranscodeStartPosition', () {
    test('adds PlezyStartTicks (ms x 10,000) for a resume past 0:00 and keeps every other parameter', () {
      final url = withTranscodeStartPosition(master, const Duration(hours: 1, minutes: 31, seconds: 40));
      final uri = Uri.parse(url);
      expect(uri.path, '/Videos/item-1/master.m3u8');
      expect(uri.queryParameters[plezyStartTicksParam], '${5_500_000 * 10_000}');
      expect(uri.queryParameters['MediaSourceId'], 'src-1');
      expect(uri.queryParameters['PlaySessionId'], 'ps-1');
      expect(uri.queryParameters['ApiKey'], 'secret');
    });

    test('never adds StartTimeTicks', () {
      final url = withTranscodeStartPosition(master, const Duration(minutes: 2));
      expect(Uri.parse(url).queryParameters.containsKey('StartTimeTicks'), isFalse);
      expect(url, isNot(contains('StartTimeTicks')));
    });

    test('leaves the URL alone at 0:00, with no position, and under a second (the player starts at 0 too)', () {
      expect(withTranscodeStartPosition(master, Duration.zero), master);
      expect(withTranscodeStartPosition(master, null), master);
      expect(withTranscodeStartPosition(master, const Duration(milliseconds: 900)), master);
    });

    test('replaces a parameter an earlier open left, and drops it for a start at 0:00', () {
      final first = withTranscodeStartPosition(master, const Duration(minutes: 10));
      final second = withTranscodeStartPosition(first, const Duration(minutes: 20));
      expect(Uri.parse(second).queryParametersAll[plezyStartTicksParam], ['${1_200_000 * 10_000}']);
      final restarted = Uri.parse(withTranscodeStartPosition(second, Duration.zero));
      expect(restarted.queryParameters.containsKey(plezyStartTicksParam), isFalse);
      expect(restarted.queryParameters['ApiKey'], 'secret');
    });

    test('only touches a master playlist: direct streams and other URLs stay as they are', () {
      const direct = 'https://jf.example/Videos/item-1/stream?Static=true&MediaSourceId=src-1&ApiKey=secret';
      const variant = 'https://jf.example/Videos/item-1/main.m3u8?ApiKey=secret';
      expect(withTranscodeStartPosition(direct, const Duration(minutes: 5)), direct);
      expect(withTranscodeStartPosition(variant, const Duration(minutes: 5)), variant);
      expect(withTranscodeStartPosition('/local/file.mkv', const Duration(minutes: 5)), '/local/file.mkv');
    });

    test('matches the master playlist name case-insensitively', () {
      const upper = 'https://jf.example/videos/item-1/Master.M3U8?ApiKey=secret';
      expect(Uri.parse(withTranscodeStartPosition(upper, const Duration(seconds: 30))).queryParameters, {
        'ApiKey': 'secret',
        plezyStartTicksParam: '${30_000 * 10_000}',
      });
      expect(isTranscodeMasterPlaylistUrl(upper), isTrue);
      expect(isTranscodeMasterPlaylistUrl('https://jf.example/Videos/item-1/stream.mkv'), isFalse);
    });
  });

  test('transcodeSegmentIndex is floor(position / 3 s)', () {
    expect(transcodeSegmentIndex(Duration.zero), 0);
    expect(transcodeSegmentIndex(const Duration(milliseconds: 2999)), 0);
    expect(transcodeSegmentIndex(const Duration(seconds: 3)), 1);
    expect(transcodeSegmentIndex(const Duration(hours: 1, minutes: 31, seconds: 40)), 1833);
  });
}
