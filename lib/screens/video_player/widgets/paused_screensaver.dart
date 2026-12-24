import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../focus/dpad_navigator.dart';
import '../../../focus/key_event_utils.dart';
import '../../../focus/transport_keys.dart';
import '../../../i18n/strings.g.dart';
import '../../../media/ids.dart';
import '../../../media/media_item.dart';
import '../../../services/scrub_preview_source.dart';
import '../../../services/settings_service.dart' show EpisodePosterMode;
import '../../../utils/media_image_helper.dart';
import '../../../utils/platform_detector.dart';
import '../../../utils/provider_extensions.dart';
import '../../../widgets/optimized_media_image.dart';
import '../../../widgets/screensaver/screensaver_burn_in_guard.dart';
import '../../../widgets/screensaver/screensaver_frames.dart';
import '../../../widgets/screensaver/screensaver_info_card.dart';
import '../../../widgets/screensaver/screensaver_slideshow.dart';

/// The paused screensaver (PLAN_SHA_102): after a long pause, a slideshow of
/// the film's own frames from the part already watched (no spoilers; the
/// paused moment first), else its backdrops, else its poster; the info card
/// with Played, Left and Ends at; "Paused" and the clock in the corner.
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
  late final List<Duration> _frameTimes;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final frames = widget.frames;
    _frameTimes = frames != null && frames.isAvailable
        ? screensaverFrameTimes(from: Duration.zero, to: widget.progress.played, first: widget.progress.played)
        : const [];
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

  Widget _slide(BuildContext context, int index) {
    final frames = widget.frames;
    if (frames != null && _frameTimes.isNotEmpty) {
      final frame = frames.getFrame(_frameTimes[index]);
      return frame == null ? const SizedBox.expand() : trickplaySlide(frame);
    }
    final paths = _artPaths;
    return _ArtSlide(item: widget.item, path: paths[index % paths.length]);
  }

  /// Backdrops when there are no frames, else the poster.
  List<String> get _artPaths {
    final backdrops = widget.item.heroBackdropPaths;
    if (backdrops.isNotEmpty) return backdrops;
    final poster = widget.item.posterThumb(mode: EpisodePosterMode.seasonPoster);
    return poster == null ? const [] : [poster];
  }

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).width / 960).clamp(0.5, 3.0);
    final slideCount = _frameTimes.isNotEmpty ? _frameTimes.length : _artPaths.length;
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
                  slideCount: slideCount,
                  slideBuilder: _slide,
                  blur: _frameTimes.isNotEmpty ? 2.5 : 6,
                ),
                ScreensaverBurnInGuard(
                  child: Stack(
                    children: [
                      Positioned(
                        left: 48 * s,
                        bottom: 44 * s,
                        right: 48 * s,
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: ScreensaverInfoCard(item: widget.item, progress: widget.progress, clock: widget.clock),
                        ),
                      ),
                      Positioned(
                        top: 32 * s,
                        right: 44 * s,
                        child: ScreensaverCornerClock(label: t.screensaver.paused, clock: widget.clock),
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

class _ArtSlide extends StatelessWidget {
  const _ArtSlide({required this.item, required this.path});

  final MediaItem item;
  final String path;

  @override
  Widget build(BuildContext context) {
    final client = context.tryGetMediaClientForServer(serverIdOrNull(item.serverId));
    return OptimizedMediaImage(
      client: client,
      imagePath: path,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      imageType: ImageType.art,
      placeholder: (_, _) => const SizedBox.expand(),
      errorWidget: (_, _, _) => const SizedBox.expand(),
    );
  }
}
