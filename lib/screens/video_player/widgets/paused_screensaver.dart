import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../focus/dpad_navigator.dart';
import '../../../focus/key_event_utils.dart';
import '../../../focus/transport_keys.dart';
import '../../../i18n/strings.g.dart';
import '../../../media/media_item.dart';
import '../../../services/scrub_preview_source.dart';
import '../../../utils/platform_detector.dart';
import '../../../widgets/screensaver/screensaver_burn_in_guard.dart';
import '../../../widgets/screensaver/screensaver_frames.dart';
import '../../../widgets/screensaver/screensaver_info_card.dart';
import '../../../widgets/screensaver/screensaver_pictures.dart';
import '../../../widgets/screensaver/screensaver_slideshow.dart';

/// The paused screensaver (PLAN_SHA_102, layout A from PLAN_SHA_106): after a
/// long pause, a full-screen slideshow of the film's own frames from the part
/// already watched (no spoilers; the paused moment first), else its backdrops,
/// else its poster; the title, details and Played / Left / Ends at in the
/// bottom-right corner over a soft fade; "Paused" top-left, the clock
/// top-right.
///
/// It takes focus while it shows. The first key, click or touch only closes
/// it ([onDismiss]); Play or Play/Pause on a remote closes it and resumes
/// ([onResume]). Focus goes back where it was.
class PausedScreensaver extends StatefulWidget {
  const PausedScreensaver({
    super.key,
    required this.item,
    required this.progress,
    required this.onDismiss,
    required this.onResume,
    this.frames,
    this.clock = DateTime.now,
  });

  final MediaItem item;
  final ScreensaverProgress progress;

  /// Trick-play frames for this file; null or unavailable -> backdrops.
  final ScrubPreviewSource? frames;
  final VoidCallback onDismiss;
  final ValueChanged<TransportCommand> onResume;
  final DateTime Function() clock;

  @override
  State<PausedScreensaver> createState() => _PausedScreensaverState();
}

class _PausedScreensaverState extends State<PausedScreensaver> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'paused_screensaver');
  FocusNode? _previousFocus;
  late final ScreensaverPictures _pictures;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final frames = widget.frames;
    // PLAN_SHA_106: PlezyFin's stills will come first here (not built yet).
    _pictures = firstScreensaverPictures([
      if (frames != null && frames.isAvailable)
        TrickplayScreensaverPictures(
          frames,
          screensaverFrameTimes(from: Duration.zero, to: widget.progress.played, first: widget.progress.played),
        ),
      artScreensaverPictures(widget.item),
    ]);
    _previousFocus = FocusManager.instance.primaryFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    final previous = _previousFocus;
    final hadFocus = _focusNode.hasFocus;
    _focusNode.dispose();
    if (hadFocus && previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (previous.context != null && previous.canRequestFocus) previous.requestFocus();
      });
    }
    super.dispose();
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    widget.onDismiss();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent && !_closed) {
      final command = classifyTransportKey(event.logicalKey);
      if (command == TransportCommand.play || command == TransportCommand.toggle) {
        _closed = true;
        widget.onResume(command!);
      } else {
        final key = event.logicalKey;
        if (PlatformDetector.isTV() && (key.isBackKey || key == LogicalKeyboardKey.escape)) {
          // Android delivers Back as a key and then a route pop; the pop must
          // not also leave the player.
          BackKeyCoordinator.markHandled();
        }
        _close();
      }
    }
    // Every key is ours while showing: nothing leaks to the player below.
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).width / 960).clamp(0.5, 3.0);
    return Positioned.fill(
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _close(),
        onPointerSignal: (e) {
          if (e is PointerScrollEvent) _close();
        },
        onPointerHover: (e) {
          // A resting mouse sends nothing; a nudge of a few pixels closes it.
          if (e.delta.distance > 2) _close();
        },
        child: Focus(
          focusNode: _focusNode,
          onKeyEvent: _onKey,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 1),
            curve: Curves.easeOut,
            builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ScreensaverSlideshow(
                  slideCount: _pictures.count,
                  slideBuilder: _pictures.build,
                  blur: _pictures.blur,
                  dim: 0,
                ),
                const ScreensaverCornerFade(),
                ScreensaverBurnInGuard(
                  child: Stack(
                    children: [
                      Positioned(
                        right: 36 * s,
                        bottom: 32 * s,
                        child: ScreensaverInfoCard(item: widget.item, progress: widget.progress, clock: widget.clock),
                      ),
                      Positioned(top: 25 * s, left: 32 * s, child: ScreensaverCornerLabel(t.screensaver.paused)),
                      Positioned(
                        top: 20 * s,
                        right: 32 * s,
                        child: ScreensaverCornerClock(clock: widget.clock),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
