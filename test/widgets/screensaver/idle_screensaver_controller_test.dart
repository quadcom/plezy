import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/widgets/screensaver/idle_screensaver_controller.dart';
import 'package:plezy/widgets/screensaver/idle_screensaver_inhibit.dart';
import 'package:plezy/widgets/screensaver/screensaver_gate.dart';

void main() {
  group('Idle screensaver timing (PLAN_SHA_103)', () {
    late bool blocked;
    late Duration? delay;
    late Duration? blackAfter;

    IdleScreensaverController make() => IdleScreensaverController(
      delay: () => delay,
      blocked: () => blocked,
      blackAfter: () => blackAfter,
      recheck: const Duration(seconds: 30),
    );

    setUp(() {
      blocked = false;
      delay = const Duration(minutes: 5);
      blackAfter = const Duration(hours: 1);
    });

    test('shows after the wait with no input', () {
      fakeAsync((async) {
        final c = make()..start();
        async.elapse(const Duration(minutes: 4, seconds: 59));
        expect(c.value, isFalse);
        async.elapse(const Duration(seconds: 1));
        expect(c.value, isTrue);
        expect(ScreensaverGate.isShowing, isTrue);
        c.dispose();
        expect(ScreensaverGate.isShowing, isFalse);
      });
    });

    test('any input restarts the wait', () {
      fakeAsync((async) {
        final c = make()..start();
        async.elapse(const Duration(minutes: 4));
        c.noteActivity();
        async.elapse(const Duration(minutes: 4));
        expect(c.value, isFalse);
        async.elapse(const Duration(minutes: 1));
        expect(c.value, isTrue);
        c.dispose();
      });
    });

    test('never while blocked (player, dialog, typing); looks again later', () {
      fakeAsync((async) {
        blocked = true;
        final c = make()..start();
        async.elapse(const Duration(minutes: 10));
        expect(c.value, isFalse);
        blocked = false;
        async.elapse(const Duration(seconds: 30));
        expect(c.value, isTrue);
        c.dispose();
      });
    });

    test('off means never', () {
      fakeAsync((async) {
        delay = null;
        final c = make()..start();
        async.elapse(const Duration(hours: 2));
        expect(c.value, isFalse);
        c.dispose();
      });
    });

    test('dismiss closes it and starts the wait again', () {
      fakeAsync((async) {
        final c = make()..start();
        async.elapse(const Duration(minutes: 5));
        c.dismiss();
        expect(c.value, isFalse);
        async.elapse(const Duration(minutes: 5));
        expect(c.value, isTrue);
        c.dispose();
      });
    });

    test('fades to black after the long run, and not when set to never', () {
      fakeAsync((async) {
        final c = make()..start();
        async.elapse(const Duration(minutes: 5));
        async.elapse(const Duration(minutes: 59));
        expect(c.black.value, isFalse);
        async.elapse(const Duration(minutes: 1));
        expect(c.black.value, isTrue);
        c.dismiss();
        expect(c.black.value, isFalse);
        blackAfter = null;
        async.elapse(const Duration(minutes: 5));
        async.elapse(const Duration(hours: 3));
        expect(c.value, isTrue);
        expect(c.black.value, isFalse);
        c.dispose();
      });
    });
  });

  group('Idle screensaver inhibitor', () {
    test('counts holders and never goes below zero', () {
      expect(IdleScreensaverInhibitor.isInhibited, isFalse);
      IdleScreensaverInhibitor.acquire();
      IdleScreensaverInhibitor.acquire();
      IdleScreensaverInhibitor.release();
      expect(IdleScreensaverInhibitor.isInhibited, isTrue);
      IdleScreensaverInhibitor.release();
      IdleScreensaverInhibitor.release();
      expect(IdleScreensaverInhibitor.isInhibited, isFalse);
      expect(IdleScreensaverInhibitor.holders.value, 0);
    });
  });
}
