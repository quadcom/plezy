import 'dart:async';

import 'package:flutter/foundation.dart';

import 'screensaver_gate.dart';

/// When the idle screensaver shows (PLAN_SHA_103). Its value is true while it
/// is on screen; [black] turns true once it has run for [blackAfter].
///
/// - [start] begins the wait ([delay], read each time so a settings change
///   applies at the next wait). Any input ([noteActivity]) restarts it.
/// - When the wait ends but [blocked] says no (the player, a dialog, a text
///   field, calibration, no server), it looks again every [recheck].
/// - [dismiss] closes it (the first key or click) and starts the wait again.
class IdleScreensaverController extends ValueNotifier<bool> {
  IdleScreensaverController({
    required this.delay,
    required this.blocked,
    required this.blackAfter,
    this.recheck = const Duration(seconds: 30),
  }) : super(false);

  /// The wait before showing, or null when the screensaver is off.
  final Duration? Function() delay;

  /// True while something on screen must not be covered.
  final bool Function() blocked;

  /// How long it runs before going black, or null for never.
  final Duration? Function() blackAfter;

  final Duration recheck;

  /// True once the screensaver has faded to black (nothing more is fetched).
  final ValueNotifier<bool> black = ValueNotifier<bool>(false);

  Timer? _wait;
  Timer? _blackTimer;
  bool _started = false;

  void start() {
    _started = true;
    if (!value) _arm();
  }

  /// A key, click or touch. Restarts the wait; does nothing while showing (the
  /// screensaver's own handler closes it).
  void noteActivity() {
    if (!_started || value) return;
    _arm();
  }

  void dismiss() {
    if (!value) return;
    _setShowing(false);
    if (_started) _arm();
  }

  void stop() {
    _started = false;
    _cancel();
    _setShowing(false);
  }

  void _arm() {
    _cancel();
    final wait = delay();
    if (wait == null) return;
    _wait = Timer(wait, _fire);
  }

  void _fire() {
    _wait = null;
    if (!_started) return;
    if (blocked()) {
      _wait = Timer(recheck, _fire);
      return;
    }
    _setShowing(true);
  }

  void _cancel() {
    _wait?.cancel();
    _wait = null;
  }

  void _setShowing(bool showing) {
    if (value == showing) return;
    _blackTimer?.cancel();
    _blackTimer = null;
    black.value = false;
    if (showing) {
      final after = blackAfter();
      if (after != null) _blackTimer = Timer(after, () => black.value = true);
    }
    value = showing;
    ScreensaverGate.showing.value = showing;
  }

  @override
  void dispose() {
    _cancel();
    _blackTimer?.cancel();
    if (value) ScreensaverGate.showing.value = false;
    black.dispose();
    super.dispose();
  }
}
