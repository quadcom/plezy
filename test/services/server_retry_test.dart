import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/server_retry.dart';

void main() {
  group('retry delays (PLAN_SHA_101)', () {
    test('splash waits about 30 s in all', () {
      final total = startupServerRetryDelays.fold<int>(0, (sum, d) => sum + d.inSeconds);
      expect(startupServerRetryDelays.map((d) => d.inSeconds), [2, 4, 8, 15]);
      expect(total, 29);
    });

    test('offline shell backs off 30, 45, then 60 s', () {
      expect(offlineServerRetryDelay(0), const Duration(seconds: 30));
      expect(offlineServerRetryDelay(1), const Duration(seconds: 45));
      expect(offlineServerRetryDelay(2), const Duration(seconds: 60));
      expect(offlineServerRetryDelay(9), const Duration(seconds: 60));
    });
  });

  group('waitOrWake', () {
    test('returns false when the delay runs out', () {
      fakeAsync((async) {
        bool? woke;
        unawaited(waitOrWake(const Duration(seconds: 4), null).then((v) => woke = v));
        async.elapse(const Duration(seconds: 3));
        expect(woke, isNull);
        async.elapse(const Duration(seconds: 1));
        expect(woke, isFalse);
      });
    });

    test('a wake-up (network back) cuts the wait short', () {
      fakeAsync((async) {
        final wake = StreamController<Object?>.broadcast();
        bool? woke;
        unawaited(waitOrWake(const Duration(seconds: 15), wake.stream).then((v) => woke = v));
        async.elapse(const Duration(seconds: 2));
        wake.add(null);
        async.flushMicrotasks();
        expect(woke, isTrue);
        unawaited(wake.close());
      });
    });
  });

  group('ServerRetryController', () {
    test('tries on its timer with back-off and counts down', () {
      fakeAsync((async) {
        var calls = 0;
        final c = ServerRetryController(
          attempt: () async {
            calls++;
            return false;
          },
        );
        c.start();
        expect(c.secondsLeft, 30);
        async.elapse(const Duration(seconds: 10));
        expect(c.secondsLeft, 20);
        async.elapse(const Duration(seconds: 20));
        async.flushMicrotasks();
        expect(calls, 1);
        expect(c.secondsLeft, 45);
        async.elapse(const Duration(seconds: 45));
        async.flushMicrotasks();
        expect(calls, 2);
        expect(c.secondsLeft, 60);
        c.dispose();
      });
    });

    test('stops once connected', () {
      fakeAsync((async) {
        var calls = 0;
        final c = ServerRetryController(
          attempt: () async {
            calls++;
            return true;
          },
        );
        c.start();
        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();
        expect(calls, 1);
        expect(c.isRunning, isFalse);
        async.elapse(const Duration(minutes: 5));
        expect(calls, 1);
        c.dispose();
      });
    });

    test('tryNow runs at once, one at a time, and restarts the countdown', () {
      fakeAsync((async) {
        var calls = 0;
        final gate = Completer<bool>();
        final c = ServerRetryController(
          attempt: () {
            calls++;
            return gate.future;
          },
        );
        c.start();
        async.elapse(const Duration(seconds: 5));
        unawaited(c.tryNow(why: 'network change'));
        unawaited(c.tryNow(why: 'button'));
        async.flushMicrotasks();
        expect(calls, 1);
        expect(c.isRetrying, isTrue);
        expect(c.secondsLeft, 0);
        gate.complete(false);
        async.flushMicrotasks();
        expect(c.isRetrying, isFalse);
        expect(c.secondsLeft, 45);
        c.dispose();
      });
    });

    test('a failed attempt that throws keeps retrying', () {
      fakeAsync((async) {
        var calls = 0;
        final c = ServerRetryController(
          attempt: () async {
            calls++;
            throw StateError('boom');
          },
        );
        c.start();
        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();
        expect(calls, 1);
        expect(c.isRunning, isTrue);
        c.dispose();
      });
    });
  });
}
