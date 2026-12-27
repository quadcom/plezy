import 'dart:async';

import '../../mpv/mpv.dart';
import '../../services/playback_open_outcome.dart';
import '../../services/transcode_start_position.dart';
import '../../utils/app_logger.dart';
import '../../utils/formatters.dart';

/// One converted (server-transcoded) start, timed from the playback request
/// to the picture moving (PLAN_SHA_115 step 4). It writes one log line when
/// playback starts moving and, [settleWindow] later, one line counting the
/// stalls since, so a start can be read next to the server's ffmpeg log and
/// the 2 s start pre-buffer (`cache-pause-wait`, step 3) can be judged later:
///
/// ```
/// Transcode start (source switch): resolve 412 ms, resolved→open 96 ms, open→loaded 1830 ms,
///   loaded→first frame 2210 ms, first frame→playing 3900 ms, total 8448 ms; start 1:31:40
///   (segment 1833), PlezyStartTicks sent; pre-buffer 2 s
/// Transcode start settle (source switch): 1 stall, 2.1 s buffering in the first 30 s of play
/// ```
///
/// The stream URL never appears: it carries the account's ApiKey.
class TranscodeStartTiming {
  TranscodeStartTiming({required this.reason, int Function()? clockMs}) : _clockMs = clockMs ?? _monotonicMs;

  static final Stopwatch _clock = Stopwatch()..start();
  static int _monotonicMs() => _clock.elapsedMilliseconds;

  /// How far the playhead must move past the last restart before playback
  /// counts as moving. Above the Android display-matching frame-step window
  /// (ten frames, at most ~420 ms at 24p), whose rewind is itself a restart.
  static const Duration movingThreshold = Duration(seconds: 1);

  /// How long after moving the stalls are counted.
  static const Duration settleWindow = Duration(seconds: 30);

  /// A start that has not moved this long after its first frame is logged
  /// as it stands.
  static const Duration playingCap = Duration(seconds: 60);

  /// What started it: `start`, `source switch`, `spurious EOF recovery`, …
  final String reason;
  final int Function() _clockMs;

  int? _resolveStartedMs;
  int? _resolvedMs;
  int? _openIssuedMs;
  int? _fileLoadedMs;
  int? _firstFrameMs;
  int? _playingMs;
  Duration? _startPosition;
  bool _startTicksSent = false;
  Duration? _preBuffer;

  int _stalls = 0;
  int _stallMs = 0;
  int? _stallStartedMs;

  bool _summaryLogged = false;
  bool _finished = false;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  Timer? _timer;
  void Function()? _onMoving;

  bool get isFinished => _finished;
  int get stalls => _stalls;

  void markResolveStarted() => _resolveStartedMs ??= _clockMs();
  void markResolved() => _resolvedMs ??= _clockMs();

  /// The player was handed the converted stream.
  void markOpenIssued({required Duration? startPosition, required bool startTicksSent, required Duration preBuffer}) {
    _openIssuedMs ??= _clockMs();
    _startPosition = startPosition;
    _startTicksSent = startTicksSent;
    _preBuffer = preBuffer;
  }

  void markFileLoaded() => _fileLoadedMs ??= _clockMs();
  void markFirstFrame() => _firstFrameMs ??= _clockMs();

  /// Playback started moving [movedFor] ago (the playhead's own advance, so
  /// the position stream's reporting cadence does not skew the time).
  void markPlaying({Duration movedFor = Duration.zero}) {
    if (_playingMs != null) return;
    final now = _clockMs();
    final floor = _firstFrameMs ?? _openIssuedMs ?? now;
    final at = now - movedFor.inMilliseconds;
    _playingMs = at < floor ? floor : at;
  }

  /// A buffering change after playback started moving: counts the stalls.
  void onBuffering(bool buffering) {
    if (_playingMs == null || _finished) return;
    final now = _clockMs();
    if (buffering) {
      if (_stallStartedMs != null) return;
      _stallStartedMs = now;
      _stalls++;
    } else {
      final started = _stallStartedMs;
      if (started == null) return;
      _stallMs += now - started;
      _stallStartedMs = null;
    }
  }

  static String _span(int? from, int? to) => from == null || to == null ? '?' : '${to - from} ms';

  /// The per-start line. Spans not reached read `?`.
  String summaryLine() {
    final start = _startPosition;
    final startText = start == null || start <= Duration.zero
        ? 'start 0:00'
        : 'start ${formatDurationTimestamp(start)} (segment ${transcodeSegmentIndex(start)})';
    final ticksText = _startTicksSent ? 'PlezyStartTicks sent' : 'no PlezyStartTicks';
    final preBuffer = _preBuffer;
    final playing = _playingMs == null
        ? 'not playing within ${playingCap.inSeconds} s'
        : _span(_firstFrameMs, _playingMs);
    return 'Transcode start ($reason): '
        'resolve ${_span(_resolveStartedMs, _resolvedMs)}, '
        'resolved→open ${_span(_resolvedMs, _openIssuedMs)}, '
        'open→loaded ${_span(_openIssuedMs, _fileLoadedMs)}, '
        'loaded→first frame ${_span(_fileLoadedMs, _firstFrameMs)}, '
        'first frame→playing $playing, '
        'total ${_span(_resolveStartedMs ?? _openIssuedMs, _playingMs)}; '
        '$startText, $ticksText'
        '${preBuffer == null ? '' : '; pre-buffer ${preBuffer.inSeconds} s'}';
  }

  /// The settle line: stalls and time spent buffering since playback moved.
  String settleLine() {
    var stallMs = _stallMs;
    final open = _stallStartedMs;
    if (open != null) stallMs += _clockMs() - open;
    final stallWord = _stalls == 1 ? 'stall' : 'stalls';
    return 'Transcode start settle ($reason): $_stalls $stallWord, '
        '${(stallMs / 1000).toStringAsFixed(1)} s buffering in the first ${settleWindow.inSeconds} s of play';
  }

  void _logSummary() {
    if (_summaryLogged) return;
    _summaryLogged = true;
    appLogger.i(summaryLine());
  }

  /// Follows [outcome] and [player] from the open to [settleWindow] after
  /// playback moved, then writes the lines. A failed or aborted open writes
  /// nothing (its failure has its own log); [cancel] stops it early.
  /// [onMoving] runs once, when playback counts as moving (the summary
  /// line's "playing"), and never after [cancel].
  void watch({required Player player, required PlaybackOpenOutcome outcome, void Function()? onMoving}) {
    _onMoving = onMoving;
    unawaited(
      outcome.fileLoaded.then((loaded) {
        if (loaded && !_finished) markFileLoaded();
      }),
    );
    unawaited(
      outcome.firstFrame.then((shown) {
        if (_finished) return;
        if (!shown) {
          appLogger.d('Transcode start ($reason): open did not reach a first frame; no timing line');
          cancel();
          return;
        }
        markFirstFrame();
        _followUntilMoving(player);
      }),
    );
  }

  void _followUntilMoving(Player player) {
    var baseline = player.state.position;
    _subscriptions.add(
      player.streams.playbackRestart.listen((_) {
        if (_playingMs == null) baseline = player.state.position;
      }),
    );
    _subscriptions.add(
      player.streams.position.listen((position) {
        if (_playingMs != null || _finished) return;
        final moved = position - baseline;
        if (moved < movingThreshold || player.state.buffering || !player.state.playing) return;
        markPlaying(movedFor: moved);
        _logSummary();
        final onMoving = _onMoving;
        _onMoving = null;
        onMoving?.call();
        _timer?.cancel();
        _timer = Timer(settleWindow, () {
          if (_finished) return;
          appLogger.i(settleLine());
          cancel();
        });
      }),
    );
    _subscriptions.add(player.streams.buffering.listen(onBuffering));
    _timer = Timer(playingCap, () {
      if (_finished || _playingMs != null) return;
      _logSummary();
      cancel();
    });
  }

  /// Stops following; nothing more is logged.
  void cancel() {
    if (_finished) return;
    _finished = true;
    _onMoving = null;
    _timer?.cancel();
    _timer = null;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }
}
