import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/utils/player_log_throttle.dart';

// local/plans/player-log-flood.md (PLAN_SHA_88): the Greatroom streamer froze twice on
// 2026-12-17 logging a flood of mpv error lines.
void main() {
  late DateTime now;
  PlayerLogThrottle throttle({int maxPerSecond = 20}) =>
      PlayerLogThrottle(maxPerSecond: maxPerSecond, clock: () => now);

  setUp(() => now = DateTime.utc(2026, 12, 17, 15, 29, 30));

  test('a burst of the same line logs it once, then one summary with its text', () {
    final t = throttle();
    final logged = <String>[];
    for (var i = 0; i < 1000; i++) {
      logged.addAll(t.add('[ffmpeg/video] hevc: Could not find ref with POC $i'));
      now = now.add(const Duration(milliseconds: 1));
    }
    expect(logged, ['[ffmpeg/video] hevc: Could not find ref with POC 0']);
    expect(t.flush(), ['repeated 999 more times: [ffmpeg/video] hevc: Could not find ref with POC 0']);
  });

  test('a different line ends the run and reports it first', () {
    final t = throttle();
    t.add('[cplayer] a 1');
    t.add('[cplayer] a 2');
    expect(t.add('[cplayer] b'), ['repeated 1 more time: [cplayer] a 1', '[cplayer] b']);
  });

  test('distinct lines are capped per second, with a note for the rest', () {
    final t = throttle(maxPerSecond: 3);
    final logged = <String>[];
    for (final word in ['one', 'two', 'three', 'four', 'five']) {
      logged.addAll(t.add('[x] $word'));
    }
    expect(logged, ['[x] one', '[x] two', '[x] three']);
    now = now.add(const Duration(seconds: 1));
    expect(t.add('[x] six'), ['2 more player error lines not logged (flood)', '[x] six']);
  });

  test('the same line after the repeat window is logged again', () {
    final t = throttle();
    expect(t.add('[x] stall'), ['[x] stall']);
    now = now.add(const Duration(seconds: 3));
    expect(t.add('[x] stall'), ['[x] stall']);
  });

  test('nothing held back means nothing to flush', () {
    final t = throttle();
    t.add('[x] once');
    expect(t.flush(), isEmpty);
  });
}
