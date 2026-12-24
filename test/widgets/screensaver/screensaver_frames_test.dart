import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/widgets/screensaver/screensaver_burn_in_guard.dart';
import 'package:plezy/widgets/screensaver/screensaver_frames.dart';

void main() {
  group('screensaverFrameTimes (PLAN_SHA_102)', () {
    test('never a frame after the paused moment, paused frame first', () {
      const paused = Duration(minutes: 72, seconds: 30);
      final times = screensaverFrameTimes(from: Duration.zero, to: paused, first: paused);
      expect(times.first, paused);
      expect(times.every((t) => t <= paused), isTrue);
      expect(times.length, 25); // the paused frame + 24 spread over what was watched
    });

    test('skips the opening logos when the span can spare them', () {
      const paused = Duration(minutes: 30);
      final times = screensaverFrameTimes(from: Duration.zero, to: paused, first: paused);
      expect(times.skip(1).every((t) => t >= const Duration(seconds: 30)), isTrue);
    });

    test('a short watched span gives few frames, spaced apart', () {
      const paused = Duration(seconds: 45);
      final times = screensaverFrameTimes(from: Duration.zero, to: paused, first: paused);
      expect(times.first, paused);
      expect(times.length, lessThanOrEqualTo(5));
      final sorted = [...times]..sort();
      for (var i = 1; i < sorted.length; i++) {
        expect(sorted[i] - sorted[i - 1], greaterThanOrEqualTo(const Duration(seconds: 5)));
      }
    });

    test('paused right at the start: just the paused frame', () {
      final times = screensaverFrameTimes(from: Duration.zero, to: Duration.zero, first: Duration.zero);
      expect(times, [Duration.zero]);
    });

    test('a whole film without a first frame (the idle screensaver)', () {
      const film = Duration(hours: 2);
      final times = screensaverFrameTimes(from: Duration.zero, to: film, count: 40);
      expect(times.length, 40);
      expect(times.first, const Duration(seconds: 30));
      expect(times.every((t) => t < film), isTrue);
    });
  });

  group('ScreensaverProgress', () {
    test('played, left and ends at', () {
      const p = ScreensaverProgress(
        position: Duration(minutes: 72, seconds: 30),
        duration: Duration(minutes: 117, seconds: 40),
      );
      expect(p.played, const Duration(minutes: 72, seconds: 30));
      expect(p.left, const Duration(minutes: 45, seconds: 10));
      final now = DateTime(2026, 12, 23, 21, 2);
      expect(p.endsAt(now), DateTime(2026, 12, 23, 21, 47, 10));
      expect(p.fraction, closeTo(0.616, 0.001));
    });

    test('ends at moves forward while paused', () {
      const p = ScreensaverProgress(position: Duration(minutes: 10), duration: Duration(minutes: 40));
      final a = p.endsAt(DateTime(2026, 12, 23, 20));
      final b = p.endsAt(DateTime(2026, 12, 23, 20, 5));
      expect(b.difference(a), const Duration(minutes: 5));
    });

    test('playing speed shortens the time to the end', () {
      const p = ScreensaverProgress(position: Duration.zero, duration: Duration(minutes: 30), rate: 1.5);
      expect(p.endsAt(DateTime(2026)), DateTime(2026).add(const Duration(minutes: 20)));
    });

    test('no duration: nothing left, no bar', () {
      const p = ScreensaverProgress(position: Duration(minutes: 3), duration: Duration.zero);
      expect(p.hasDuration, isFalse);
      expect(p.left, Duration.zero);
      expect(p.fraction, 0);
    });
  });

  group('ScreensaverDelay', () {
    test('device default: 2 min on a big screen, off elsewhere', () {
      expect(ScreensaverDelay.deviceDefault.resolve(bigScreen: true), const Duration(minutes: 2));
      expect(ScreensaverDelay.deviceDefault.resolve(bigScreen: false), isNull);
      expect(ScreensaverDelay.off.resolve(bigScreen: true), isNull);
      expect(ScreensaverDelay.fiveMinutes.resolve(bigScreen: false), const Duration(minutes: 5));
    });
  });

  group('screensaverDriftAt', () {
    test('stays within the drift radius and comes round each lap', () {
      const lap = Duration(minutes: 20);
      for (var m = 0; m < 40; m += 3) {
        final o = screensaverDriftAt(Duration(minutes: m), maxOffset: 24, lap: lap);
        expect(o.distance, closeTo(24, 0.001));
      }
      expect(screensaverDriftAt(Duration.zero, maxOffset: 24, lap: lap), const Offset(24, 0));
      final full = screensaverDriftAt(lap, maxOffset: 24, lap: lap);
      expect(full.dx, closeTo(24, 0.001));
      expect(full.dy, closeTo(0, 0.001));
    });
  });
}
