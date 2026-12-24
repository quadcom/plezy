import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Where a drifting screensaver layer sits after [elapsed]: a point on a
/// circle of radius [maxOffset], one lap per [lap], starting at the right.
Offset screensaverDriftAt(Duration elapsed, {required double maxOffset, required Duration lap}) {
  if (lap <= Duration.zero || maxOffset <= 0) return Offset.zero;
  final angle = 2 * math.pi * (elapsed.inMilliseconds % lap.inMilliseconds) / lap.inMilliseconds;
  return Offset(math.cos(angle) * maxOffset, math.sin(angle) * maxOffset);
}

/// Burn-in care for screensavers on projectors and OLED panels (PLAN_SHA_102,
/// reused by PLAN_SHA_103): [child] drifts slowly around a small circle (up to
/// [maxOffset] logical pixels, one lap per [lap]), and after [dimAfter] the
/// whole layer fades darker by [extraDim].
class ScreensaverBurnInGuard extends StatefulWidget {
  const ScreensaverBurnInGuard({
    super.key,
    required this.child,
    this.maxOffset = 24,
    this.lap = const Duration(minutes: 20),
    this.dimAfter = const Duration(minutes: 30),
    this.extraDim = 0.5,
    this.step = const Duration(seconds: 20),
  });

  final Widget child;
  final double maxOffset;
  final Duration lap;
  final Duration dimAfter;
  final double extraDim;

  /// How often the drift moves (each move eases over a few seconds).
  final Duration step;

  @override
  State<ScreensaverBurnInGuard> createState() => _ScreensaverBurnInGuardState();
}

class _ScreensaverBurnInGuardState extends State<ScreensaverBurnInGuard> {
  final Stopwatch _since = Stopwatch()..start();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.step, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = _since.elapsed;
    final offset = screensaverDriftAt(elapsed, maxOffset: widget.maxOffset, lap: widget.lap);
    final dimmed = elapsed >= widget.dimAfter;
    return Stack(
      fit: StackFit.expand,
      children: [
        TweenAnimationBuilder<Offset>(
          tween: Tween(end: offset),
          duration: const Duration(seconds: 4),
          curve: Curves.easeInOut,
          builder: (context, value, child) => Transform.translate(offset: value, child: child),
          child: widget.child,
        ),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: dimmed ? widget.extraDim.clamp(0.0, 1.0) : 0,
            duration: const Duration(seconds: 6),
            child: const ColoredBox(color: Colors.black),
          ),
        ),
      ],
    );
  }
}
