import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Puts the page under a screensaver to sleep while the screensaver covers it
/// (PLAN_SHA_103 fix, 2026-12-24): its animations stop ([TickerMode] off) and,
/// with [offstage], it isn't painted either, so banner motion, moving art and
/// focus effects can't keep the CPU busy behind an opaque screensaver.
///
/// The child keeps its state (same element, only the ticker mode and offstage
/// flag change), so it is back exactly as it was when the screensaver closes.
class ScreensaverCover extends StatelessWidget {
  const ScreensaverCover({super.key, required this.covering, required this.child, this.offstage = true});

  /// True while an opaque screensaver is on top of [child].
  final ValueListenable<bool> covering;

  /// Also skip painting [child] while covered.
  final bool offstage;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: covering,
      child: child,
      builder: (context, covered, child) => TickerMode(
        enabled: !covered,
        child: Offstage(offstage: offstage && covered, child: child),
      ),
    );
  }
}
