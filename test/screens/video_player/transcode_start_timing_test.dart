import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/mpv/mpv.dart';
import 'package:plezy/screens/video_player/transcode_start_timing.dart';
import 'package:plezy/services/playback_open_outcome.dart';

import '../../test_helpers/watch_together_fakes.dart';

/// PLAN_SHA_115 step 4: one line per converted start, with the spans from the
/// playback request to the picture moving, where it started, and whether the
/// server was told (PlezyStartTicks), plus a settle line counting stalls.
void main() {
  group('TranscodeStartTiming lines', () {
    test('the summary line names every span, the start position, its segment and PlezyStartTicks', () {
      var now = 1000;
      final timing = TranscodeStartTiming(reason: 'source switch', clockMs: () => now);
      timing.markResolveStarted();
      now += 412;
      timing.markResolved();
      now += 96;
      timing.markOpenIssued(
        startPosition: const Duration(hours: 1, minutes: 31, seconds: 40),
        startTicksSent: true,
        preBuffer: const Duration(seconds: 2),
      );
      now += 1830;
      timing.markFileLoaded();
      now += 2210;
      timing.markFirstFrame();
      now += 4900;
      timing.markPlaying(movedFor: const Duration(seconds: 1));

      expect(
        timing.summaryLine(),
        'Transcode start (source switch): resolve 412 ms, resolved→open 96 ms, open→loaded 1830 ms, '
        'loaded→first frame 2210 ms, first frame→playing 3900 ms, total 8448 ms; '
        'start 1:31:40 (segment 1833), PlezyStartTicks sent; pre-buffer 2 s',
      );
    });

    test('a start at 0:00 without a timed resolve reads ? for what it never saw', () {
      var now = 0;
      final timing = TranscodeStartTiming(reason: 'open', clockMs: () => now);
      timing.markOpenIssued(startPosition: null, startTicksSent: false, preBuffer: const Duration(seconds: 4));
      now = 500;
      timing.markFirstFrame();

      final line = timing.summaryLine();
      expect(line, contains('resolve ?'));
      expect(line, contains('open→loaded ?'));
      expect(line, contains('first frame→playing not playing within 60 s'));
      expect(line, contains('start 0:00, no PlezyStartTicks'));
      expect(line, isNot(contains('http')));
    });

    test('playing never lands before the first frame, however far the playhead moved', () {
      var now = 0;
      final timing = TranscodeStartTiming(reason: 'start', clockMs: () => now);
      timing.markOpenIssued(startPosition: null, startTicksSent: false, preBuffer: const Duration(seconds: 4));
      now = 2000;
      timing.markFirstFrame();
      now = 2500;
      timing.markPlaying(movedFor: const Duration(seconds: 3));
      expect(timing.summaryLine(), contains('first frame→playing 0 ms'));
    });

    test('the settle line counts stalls and the time spent buffering after playback moved', () {
      var now = 0;
      final timing = TranscodeStartTiming(reason: 'start', clockMs: () => now);
      timing.onBuffering(true); // before playing: the pre-buffer, not a stall
      timing.markFirstFrame();
      timing.markPlaying();
      now = 1000;
      timing.onBuffering(true);
      now = 3100;
      timing.onBuffering(false);
      now = 5000;
      timing.onBuffering(true);
      now = 5500;
      expect(timing.stalls, 2);
      expect(
        timing.settleLine(),
        'Transcode start settle (start): 2 stalls, 2.6 s buffering in the first 30 s of play',
      );
    });
  });

  test('watch() logs once the playhead moves a second past the last restart, then settles after 30 s', () {
    fakeAsync((async) {
      final player = _TimingPlayer();
      final outcome = PlaybackOpenOutcome.armForTesting(player);
      var now = 0;
      final timing = TranscodeStartTiming(reason: 'start', clockMs: () => now);
      timing.markOpenIssued(
        startPosition: const Duration(minutes: 2),
        startTicksSent: true,
        preBuffer: const Duration(seconds: 4),
      );
      timing.watch(player: player, outcome: outcome);

      player.setPosition(const Duration(minutes: 2));
      player.emitFileStarted();
      now = 1500;
      player.emitPlaybackRestart();
      async.flushMicrotasks();

      // A display-matching frame step moves the playhead a little, then
      // rewinds with a seek (a restart): not playing yet.
      player.emitPlaying(true);
      player.movePosition(const Duration(minutes: 2, milliseconds: 420));
      async.flushMicrotasks();
      player.setPosition(const Duration(minutes: 2));
      player.emitPlaybackRestart();
      async.flushMicrotasks();
      expect(timing.summaryLine(), contains('not playing within'));

      now = 6000;
      player.movePosition(const Duration(minutes: 2, seconds: 1, milliseconds: 200));
      async.flushMicrotasks();
      expect(timing.summaryLine(), contains('first frame→playing 3300 ms'));

      player.emitBuffering(true);
      now = 7000;
      player.emitBuffering(false);
      async.elapse(const Duration(seconds: 31));
      expect(timing.isFinished, isTrue);
      expect(timing.stalls, 1);
      player.dispose();
    });
  });

  test('onMoving runs once, when playback counts as moving, and never after cancel', () {
    fakeAsync((async) {
      final player = _TimingPlayer();
      final outcome = PlaybackOpenOutcome.armForTesting(player);
      final timing = TranscodeStartTiming(reason: 'source switch', clockMs: () => 0);
      var moved = 0;
      timing.watch(player: player, outcome: outcome, onMoving: () => moved++);

      player.setPosition(const Duration(minutes: 2));
      player.emitFileStarted();
      player.emitPlaybackRestart();
      async.flushMicrotasks();
      player.emitPlaying(true);
      // The first frame and a short frame-step window are not moving yet.
      player.movePosition(const Duration(minutes: 2, milliseconds: 420));
      async.flushMicrotasks();
      expect(moved, 0);

      player.movePosition(const Duration(minutes: 2, seconds: 1, milliseconds: 100));
      player.movePosition(const Duration(minutes: 2, seconds: 2));
      async.flushMicrotasks();
      expect(moved, 1);

      final cancelled = _TimingPlayer();
      final cancelledOutcome = PlaybackOpenOutcome.armForTesting(cancelled);
      final superseded = TranscodeStartTiming(reason: 'source switch', clockMs: () => 0);
      var supersededMoved = 0;
      superseded.watch(player: cancelled, outcome: cancelledOutcome, onMoving: () => supersededMoved++);
      cancelled.emitFileStarted();
      cancelled.emitPlaybackRestart();
      async.flushMicrotasks();
      superseded.cancel();
      cancelled.emitPlaying(true);
      cancelled.movePosition(const Duration(seconds: 5));
      async.flushMicrotasks();
      expect(supersededMoved, 0);

      timing.cancel();
      player.dispose();
      cancelled.dispose();
    });
  });

  test('an open that never reaches a first frame stops without a line', () {
    fakeAsync((async) {
      final player = _TimingPlayer();
      final outcome = PlaybackOpenOutcome.armForTesting(player);
      final timing = TranscodeStartTiming(reason: 'start', clockMs: () => 0);
      timing.watch(player: player, outcome: outcome);
      outcome.abort('superseded');
      async.flushMicrotasks();
      expect(timing.isFinished, isTrue);
      player.dispose();
    });
  });
}

class _TimingPlayer extends FakeSyncPlayer {
  final _positionController = StreamController<Duration>.broadcast();
  // Open streams that stay open, as a live player's do: the open outcome
  // reads a closed one as the player going away.
  final _fileLoadedController = StreamController<void>.broadcast();
  final _fileLoadFailedController = StreamController<void>.broadcast();
  final _primaryMediaReadyController = StreamController<void>.broadcast();

  void movePosition(Duration position) {
    setPosition(position);
    _positionController.add(position);
  }

  @override
  PlayerStreams get streams {
    final base = super.streams;
    return PlayerStreams(
      playing: base.playing,
      completed: base.completed,
      buffering: base.buffering,
      position: _positionController.stream,
      duration: base.duration,
      seekable: base.seekable,
      buffer: base.buffer,
      volume: base.volume,
      rate: base.rate,
      tracks: base.tracks,
      track: base.track,
      log: base.log,
      error: base.error,
      audioDevice: base.audioDevice,
      audioDevices: base.audioDevices,
      bufferRanges: base.bufferRanges,
      playbackRestart: base.playbackRestart,
      fileStarted: base.fileStarted,
      fileLoaded: _fileLoadedController.stream,
      fileLoadFailed: _fileLoadFailedController.stream,
      primaryMediaReady: _primaryMediaReadyController.stream,
      backendSwitched: base.backendSwitched,
    );
  }

  @override
  Future<void> dispose({bool preserveDisplayMode = false}) async {
    await _positionController.close();
    await _fileLoadedController.close();
    await _fileLoadFailedController.close();
    await _primaryMediaReadyController.close();
    await super.dispose(preserveDisplayMode: preserveDisplayMode);
  }
}
