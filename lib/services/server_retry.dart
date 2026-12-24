import 'dart:async';

import 'package:flutter/foundation.dart';

import '../utils/app_logger.dart';

/// Start-without-the-server retries (PLAN_SHA_101).
///
/// The splash waits through these before giving up and opening the offline
/// shell: about 30 s in all, cut short when the network comes back.
const List<Duration> startupServerRetryDelays = [
  Duration(seconds: 2),
  Duration(seconds: 4),
  Duration(seconds: 8),
  Duration(seconds: 15),
];

/// How long the offline shell waits before its next background retry:
/// 30 s, then 45 s, then every 60 s.
Duration offlineServerRetryDelay(int attemptsSoFar) {
  if (attemptsSoFar <= 0) return const Duration(seconds: 30);
  if (attemptsSoFar == 1) return const Duration(seconds: 45);
  return const Duration(seconds: 60);
}

/// Waits [delay], or less when [wakeUp] fires first (for example the network
/// coming back). Returns true when [wakeUp] cut the wait short.
Future<bool> waitOrWake(Duration delay, Stream<Object?>? wakeUp) async {
  final completer = Completer<bool>();
  final timer = Timer(delay, () {
    if (!completer.isCompleted) completer.complete(false);
  });
  final sub = wakeUp?.listen((_) {
    if (!completer.isCompleted) completer.complete(true);
  });
  final woke = await completer.future;
  timer.cancel();
  unawaited(sub?.cancel());
  return woke;
}

/// Background reconnects for the offline shell (PLAN_SHA_101 Stage 1).
///
/// Runs [attempt] on a back-off timer ([offlineServerRetryDelay]) while
/// started, and at once on [tryNow] (network change, window focus, app
/// resume, the Try now button). One attempt at a time; a [tryNow] during an
/// attempt is ignored. Counts the seconds to the next try for the
/// "Trying again in 12 s" countdown, and logs one line per attempt.
class ServerRetryController extends ChangeNotifier {
  ServerRetryController({required this.attempt, Duration Function(int attemptsSoFar)? delayFor})
    : _delayFor = delayFor ?? offlineServerRetryDelay;

  /// One reconnect pass; true when a server is back.
  final Future<bool> Function() attempt;
  final Duration Function(int attemptsSoFar) _delayFor;

  Timer? _retryTimer;
  Timer? _tickTimer;
  bool _running = false;
  bool _inFlight = false;
  bool _disposed = false;
  int _attempts = 0;
  int _secondsLeft = 0;

  bool get isRunning => _running;

  /// True while a reconnect pass is running.
  bool get isRetrying => _inFlight;

  /// Background attempts made since [start].
  int get attempts => _attempts;

  /// Whole seconds until the next background try (0 while retrying or stopped).
  int get secondsLeft => _secondsLeft;

  void start() {
    if (_running || _disposed) return;
    _running = true;
    _attempts = 0;
    _schedule();
  }

  void stop() {
    _running = false;
    _retryTimer?.cancel();
    _tickTimer?.cancel();
    _retryTimer = null;
    _tickTimer = null;
    _secondsLeft = 0;
    _notify();
  }

  /// Try at once. [why] goes into the log line.
  Future<void> tryNow({String why = 'now'}) => _run(why);

  void _schedule() {
    _retryTimer?.cancel();
    _tickTimer?.cancel();
    if (!_running) return;
    final delay = _delayFor(_attempts);
    _secondsLeft = delay.inSeconds;
    _retryTimer = Timer(delay, () => unawaited(_run('timer')));
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 0) return;
      _secondsLeft--;
      _notify();
    });
    _notify();
  }

  Future<void> _run(String why) async {
    if (_inFlight || _disposed) return;
    _inFlight = true;
    _retryTimer?.cancel();
    _tickTimer?.cancel();
    _secondsLeft = 0;
    _attempts++;
    _notify();
    var connected = false;
    try {
      connected = await attempt();
    } catch (e, st) {
      appLogger.w('Server retry: attempt failed', error: e, stackTrace: st);
    } finally {
      _inFlight = false;
    }
    if (_disposed) return;
    appLogger.i('Server retry #$_attempts ($why): ${connected ? 'connected' : 'still offline'}');
    if (connected) {
      stop();
    } else {
      _schedule();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _tickTimer?.cancel();
    super.dispose();
  }
}
