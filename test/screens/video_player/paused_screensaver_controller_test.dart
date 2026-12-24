import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/screens/video_player/paused_screensaver_controller.dart';
import 'package:plezy/widgets/screensaver/screensaver_gate.dart';

void main() {
  PausedScreensaverController make({Duration? delay = const Duration(minutes: 2), bool Function()? blocked}) =>
      PausedScreensaverController(delay: () => delay, blocked: blocked ?? () => false);

  group('PausedScreensaverController (PLAN_SHA_102)', () {
    test('shows after the delay paused, never while playing', () {
      fakeAsync((async) {
        final c = make();
        c.onPlayingChanged(true);
        async.elapse(const Duration(minutes: 5));
        expect(c.value, isFalse);

        c.onPlayingChanged(false);
        async.elapse(const Duration(minutes: 1, seconds: 59));
        expect(c.value, isFalse);
        async.elapse(const Duration(seconds: 1));
        expect(c.value, isTrue);
        expect(ScreensaverGate.isShowing, isTrue);

        c.onPlayingChanged(true);
        expect(c.value, isFalse);
        expect(ScreensaverGate.isShowing, isFalse);
        c.dispose();
      });
    });

    test('input while paused restarts the wait', () {
      fakeAsync((async) {
        final c = make();
        c.onPlayingChanged(false);
        async.elapse(const Duration(seconds: 90));
        c.noteActivity();
        async.elapse(const Duration(seconds: 90));
        expect(c.value, isFalse);
        async.elapse(const Duration(seconds: 30));
        expect(c.value, isTrue);
        c.dispose();
      });
    });

    test('a menu or prompt open: waits and looks again', () {
      fakeAsync((async) {
        var open = true;
        final c = make(blocked: () => open);
        c.onPlayingChanged(false);
        async.elapse(const Duration(minutes: 3));
        expect(c.value, isFalse);
        open = false;
        async.elapse(const Duration(seconds: 30));
        expect(c.value, isTrue);
        c.dispose();
      });
    });

    test('dismiss closes it and a long pause brings it back', () {
      fakeAsync((async) {
        final c = make();
        c.onPlayingChanged(false);
        async.elapse(const Duration(minutes: 2));
        expect(c.value, isTrue);
        c.dismiss();
        expect(c.value, isFalse);
        async.elapse(const Duration(minutes: 2));
        expect(c.value, isTrue);
        c.dispose();
      });
    });

    test('off in settings: never shows', () {
      fakeAsync((async) {
        final c = make(delay: null);
        c.onPlayingChanged(false);
        async.elapse(const Duration(hours: 1));
        expect(c.value, isFalse);
        expect(c.isWaiting, isFalse);
        c.dispose();
      });
    });

    test('stop (item changed) forgets the pause', () {
      fakeAsync((async) {
        final c = make();
        c.onPlayingChanged(false);
        async.elapse(const Duration(minutes: 1));
        c.stop();
        async.elapse(const Duration(minutes: 5));
        expect(c.value, isFalse);
        c.dispose();
      });
    });
  });
}
