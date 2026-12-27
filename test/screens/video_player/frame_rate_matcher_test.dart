import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/screens/video_player/frame_rate_matcher.dart';

void main() {
  test('single suppression window lasts through its configured deadline', () {
    fakeAsync((async) {
      final matcher = FrameRateMatcher();

      matcher.beginSuppressWindow(2);
      expect(matcher.suppressesMediaPause, isTrue);

      async.elapse(const Duration(milliseconds: 4999));
      expect(matcher.suppressesMediaPause, isTrue);

      async.elapse(const Duration(milliseconds: 1));
      expect(matcher.suppressesMediaPause, isFalse);
      matcher.dispose();
    });
  });

  test('overlapping suppression windows remain active until the newest deadline', () {
    fakeAsync((async) {
      final matcher = FrameRateMatcher();

      matcher.beginSuppressWindow(0);
      async.elapse(const Duration(seconds: 2));
      matcher.beginSuppressWindow(0);
      expect(async.nonPeriodicTimerCount, 1);

      async.elapse(const Duration(seconds: 1));
      expect(
        matcher.suppressesMediaPause,
        isTrue,
        reason: 'the older window must not clear the overlapping newer window',
      );

      async.elapse(const Duration(milliseconds: 1999));
      expect(matcher.suppressesMediaPause, isTrue);

      async.elapse(const Duration(milliseconds: 1));
      expect(matcher.suppressesMediaPause, isFalse);
      matcher.dispose();
    });
  });

  test('dispose cancels an active suppression deadline', () {
    fakeAsync((async) {
      final matcher = FrameRateMatcher()..beginSuppressWindow(0);
      expect(async.nonPeriodicTimerCount, 1);

      matcher.dispose();
      expect(matcher.suppressesMediaPause, isFalse);
      expect(async.nonPeriodicTimerCount, 0);

      async.elapse(const Duration(seconds: 10));
      expect(matcher.suppressesMediaPause, isFalse);
    });
  });

  test('a newer open abandons the pending first-frame hold instead of releasing it', () async {
    final matcher = FrameRateMatcher();
    final token = matcher.beginDisplayNegotiation();
    final hold = matcher.displayNegotiation!;

    // A reload resets per-item state while the old gate is still switching.
    matcher.resetForNewItem();
    expect(await hold, isFalse, reason: 'the old item must not reveal the new item\'s frame');
    expect(matcher.displayNegotiation, isNull);

    final next = matcher.beginDisplayNegotiation();
    final nextHold = matcher.displayNegotiation!;
    // The old gate finishing late cannot release the new item's hold.
    matcher.endDisplayNegotiation(token);
    expect(matcher.displayNegotiation, same(nextHold));
    matcher.endDisplayNegotiation(next);
    expect(await nextHold, isTrue);
    expect(matcher.displayNegotiation, isNull);
    matcher.dispose();
  });

  group('same-film first-frame hold skip', () {
    const film = (item: 'srv-1/pick', sourceFps: 23.976, matchRate: true, matchResolution: false);

    test('a first open has nothing recorded and keeps the hold', () {
      final matcher = FrameRateMatcher();
      expect(matcher.skipsFirstFrameHold(sameItemReload: false, key: film), isFalse);
      expect(matcher.skipsFirstFrameHold(sameItemReload: true, key: film), isFalse);
      matcher.dispose();
    });

    test('a reload of the same film after a finished negotiation skips the hold', () {
      final matcher = FrameRateMatcher()..recordNegotiatedDisplay(film);
      // resetForNewItem runs before every open, reloads included: the record survives it.
      matcher.resetForNewItem();
      expect(matcher.skipsFirstFrameHold(sameItemReload: true, key: film), isTrue);
      expect(
        matcher.skipsFirstFrameHold(
          sameItemReload: true,
          key: (item: 'srv-1/pick', sourceFps: 23.976, matchRate: true, matchResolution: false),
        ),
        isTrue,
        reason: 'keys compare by value',
      );
      matcher.dispose();
    });

    test('another item, a fresh open, a new source rate or changed settings keep the hold', () {
      final matcher = FrameRateMatcher()..recordNegotiatedDisplay(film);
      expect(
        matcher.skipsFirstFrameHold(
          sameItemReload: true,
          key: (item: 'srv-1/next-episode', sourceFps: 23.976, matchRate: true, matchResolution: false),
        ),
        isFalse,
      );
      expect(matcher.skipsFirstFrameHold(sameItemReload: false, key: film), isFalse);
      expect(
        matcher.skipsFirstFrameHold(
          sameItemReload: true,
          key: (item: 'srv-1/pick', sourceFps: 25.0, matchRate: true, matchResolution: false),
        ),
        isFalse,
      );
      expect(
        matcher.skipsFirstFrameHold(
          sameItemReload: true,
          key: (item: 'srv-1/pick', sourceFps: 23.976, matchRate: true, matchResolution: true),
        ),
        isFalse,
      );
      expect(matcher.skipsFirstFrameHold(sameItemReload: true, key: null), isFalse, reason: 'live TV, Old School');
      matcher.dispose();
    });

    test('a timed-out or failed negotiation, or a handed-back mode, forgets the record', () {
      final matcher = FrameRateMatcher()..recordNegotiatedDisplay(film);
      matcher.forgetNegotiatedDisplay();
      expect(matcher.skipsFirstFrameHold(sameItemReload: true, key: film), isFalse);
      matcher.dispose();
    });
  });
}
