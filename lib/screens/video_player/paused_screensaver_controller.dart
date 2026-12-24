import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../widgets/screensaver/screensaver_gate.dart';

/// When the paused screensaver shows (PLAN_SHA_102). Its value is true while
/// it is on screen.
///
/// - Pausing starts the wait ([delay], read each time so a settings change
///   applies at the next pause); playing again cancels it and closes it.
/// - Any input while paused ([noteActivity]) restarts the wait, like a desktop
///   screensaver.
/// - When the wait ends but [blocked] says no (a menu, dialog or prompt is
///   open, picture-in-picture, still loading), it looks again every
///   [recheck] instead of giving up.
/// - [dismiss] closes it (the first key or click); the wait starts again, so a
///   long pause brings it back.
class PausedScreensaverController extends ValueNotifier<bool> {
  PausedScreensaverController({required this.delay, required this.blocked, this.recheck = const Duration(seconds: 30)})
    : super(false);

  /// The wait before showing, or null when the screensaver is off.
  final Duration? Function() delay;

  /// True while something else on screen must not be covered.
  final bool Function() blocked;

  final Duration recheck;

  Timer? _timer;
  bool _paused = false;

  bool get isWaiting => _timer != null;

  void onPlayingChanged(bool playing) {
    if (playing) {
      _paused = false;
      _cancel();
      _setShowing(false);
    } else if (!_paused) {
      _paused = true;
      _arm();
    }
  }

  /// A key, click or touch: restarts the wait while paused. Does nothing while
  /// showing; the screensaver's own handler closes it.
  void noteActivity() {
    if (value || !_paused) return;
    _arm();
  }

  void dismiss() {
    if (!value) return;
    _setShowing(false);
    if (_paused) _arm();
  }

  /// The item changed or the player is closing: forget the pause.
  void stop() {
    _paused = false;
    _cancel();
    _setShowing(false);
  }

  void _arm() {
    _cancel();
    final wait = delay();
    if (wait == null) return;
    _timer = Timer(wait, _fire);
  }

  void _fire() {
    _timer = null;
    if (!_paused) return;
    if (blocked()) {
      _timer = Timer(recheck, _fire);
      return;
    }
    _setShowing(true);
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void _setShowing(bool showing) {
    if (value == showing) return;
    value = showing;
    ScreensaverGate.showing.value = showing;
  }

  @override
  void dispose() {
    _cancel();
    if (value) ScreensaverGate.showing.value = false;
    super.dispose();
  }
}
