import 'package:flutter/widgets.dart';

/// Screens that the idle screensaver (PLAN_SHA_103) must never cover: the
/// player (it has its own paused screensaver), calibration (the meter is
/// reading the screen), the Old School guide. While any holder is live the
/// idle wait doesn't run.
abstract final class IdleScreensaverInhibitor {
  static final ValueNotifier<int> holders = ValueNotifier<int>(0);

  static bool get isInhibited => holders.value > 0;

  /// Starts holding; call [release] exactly once later.
  static void acquire() => holders.value = holders.value + 1;

  static void release() {
    if (holders.value > 0) holders.value = holders.value - 1;
  }
}

/// Holds [IdleScreensaverInhibitor] while this widget is mounted.
class IdleScreensaverInhibit extends StatefulWidget {
  const IdleScreensaverInhibit({super.key, required this.child});

  final Widget child;

  @override
  State<IdleScreensaverInhibit> createState() => _IdleScreensaverInhibitState();
}

class _IdleScreensaverInhibitState extends State<IdleScreensaverInhibit> {
  @override
  void initState() {
    super.initState();
    IdleScreensaverInhibitor.acquire();
  }

  @override
  void dispose() {
    IdleScreensaverInhibitor.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
