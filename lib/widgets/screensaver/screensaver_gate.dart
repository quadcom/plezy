import 'package:flutter/foundation.dart';

/// Whether a screensaver is on screen right now (PLAN_SHA_102). Global key
/// handlers that act regardless of focus (the player controls' desktop
/// shortcuts) stand down while it shows, so a key press only closes the
/// screensaver instead of also seeking or changing a setting. Play/Pause is
/// the exception: it still acts, and resuming closes the screensaver.
abstract final class ScreensaverGate {
  static final ValueNotifier<bool> showing = ValueNotifier<bool>(false);

  static bool get isShowing => showing.value;
}
