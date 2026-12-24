import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../focus/dpad_navigator.dart';
import '../../focus/key_event_utils.dart';
import '../../i18n/strings.g.dart';
import '../../media/ids.dart';
import '../../media/media_item.dart';
import '../../services/idle_screensaver_pool.dart';
import '../../services/scrub_preview_source.dart';
import '../../services/settings_service.dart' show EpisodePosterMode;
import '../../utils/media_image_helper.dart';
import '../../utils/platform_detector.dart';
import '../../utils/provider_extensions.dart';
import '../optimized_media_image.dart';
import 'screensaver_burn_in_guard.dart';
import 'screensaver_frames.dart';
import 'screensaver_info_card.dart';
import 'screensaver_slideshow.dart';

/// One film on the idle screensaver (PLAN_SHA_103): what to show and the
/// frames to show it with.
class IdleScreensaverFilm {
  const IdleScreensaverFilm({required this.item, this.frames});

  final MediaItem item;

  /// Trick-play frames for the film; null or unavailable -> its backdrops.
  final ScrubPreviewSource? frames;
}

/// The idle screensaver (PLAN_SHA_103): films cycling, each with a slideshow
/// of its own frames from the first quarter (no spoilers; else its backdrops)
/// and the info card with poster, details, genres and plot. A clock in the
/// corner; [black] fades everything to black after a long run.
///
/// It takes focus while it shows. OK / Enter / Select opens the film on screen
/// ([onOpen]); any other key, click or touch only closes it ([onDismiss]).
class IdleScreensaver extends StatefulWidget {
  const IdleScreensaver({
    super.key,
    required this.film,
    required this.onDismiss,
    required this.onOpen,
    this.black = false,
    this.clock = DateTime.now,
  });

  /// The film on screen now; null while the first one loads (plain dark).
  final IdleScreensaverFilm? film;
  final VoidCallback onDismiss;
  final ValueChanged<MediaItem> onOpen;
  final bool black;
  final DateTime Function() clock;

  @override
  State<IdleScreensaver> createState() => _IdleScreensaverState();
}

class _IdleScreensaverState extends State<IdleScreensaver> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'idle_screensaver');
  FocusNode? _previousFocus;
  bool _closed = false;

  /// The fade to black has finished: everything under it is dropped, so nothing
  /// animates or draws behind a black screen (slideshow, card, clock, drift).
  bool _fullyBlack = false;

  @override
  void initState() {
    super.initState();
    _previousFocus = FocusManager.instance.primaryFocus;
    // Shown already black (no fade to wait for).
    _fullyBlack = widget.black;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void didUpdateWidget(IdleScreensaver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.black) _fullyBlack = false;
  }

  void _onBlackFadeEnd() {
    if (mounted && widget.black && !_fullyBlack) setState(() => _fullyBlack = true);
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
      final key = event.logicalKey;
      final film = widget.film;
      if (key.isSelectKey && film != null && !widget.black) {
        _closed = true;
        widget.onOpen(film.item);
      } else {
        if (PlatformDetector.isTV() && (key.isBackKey || key == LogicalKeyboardKey.escape)) {
          // Android delivers Back as a key and then a route pop; the pop must
          // not also leave the page under the screensaver.
          BackKeyCoordinator.markHandled();
        }
        _close();
      }
    }
    // Every key is ours while showing: nothing leaks to the page below.
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).width / 960).clamp(0.5, 3.0);
    final film = widget.film;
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
          // Once fully black only a plain black box is left (same Focus, so the
          // keys still close it).
          child: _fullyBlack
              ? const ColoredBox(key: ValueKey('idle_screensaver_black'), color: Colors.black, child: SizedBox.expand())
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(seconds: 1),
                  curve: Curves.easeOut,
                  builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
                  child: ColoredBox(
                    color: Colors.black,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 1600),
                          child: film == null
                              ? const SizedBox.expand(key: ValueKey('idle_screensaver_empty'))
                              : _FilmView(key: ValueKey('idle_film_${film.item.globalKey}'), film: film, scale: s),
                        ),
                        Positioned(
                          top: 32 * s,
                          right: 44 * s,
                          child: ScreensaverCornerClock(clock: widget.clock),
                        ),
                        // The long-run fade to black covers everything, clock too.
                        IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: widget.black ? 1 : 0,
                            duration: const Duration(seconds: 8),
                            onEnd: _onBlackFadeEnd,
                            child: const ColoredBox(color: Colors.black),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _FilmView extends StatefulWidget {
  const _FilmView({super.key, required this.film, required this.scale});

  final IdleScreensaverFilm film;
  final double scale;

  @override
  State<_FilmView> createState() => _FilmViewState();
}

class _FilmViewState extends State<_FilmView> {
  late final List<Duration> _frameTimes;

  @override
  void initState() {
    super.initState();
    final frames = widget.film.frames;
    final duration = Duration(milliseconds: widget.film.item.durationMs ?? 0);
    if (frames != null && frames.isAvailable && duration > Duration.zero) {
      final window = idleScreensaverFrameWindow(duration: duration, firstSheetSpan: frames.firstSheetSpan);
      _frameTimes = screensaverFrameTimes(from: Duration.zero, to: window, count: 6);
    } else {
      _frameTimes = const [];
    }
  }

  List<String> get _artPaths {
    final item = widget.film.item;
    final backdrops = item.heroBackdropPaths;
    if (backdrops.isNotEmpty) return backdrops;
    final poster = item.posterThumb(mode: EpisodePosterMode.seasonPoster);
    return poster == null ? const [] : [poster];
  }

  Widget _slide(BuildContext context, int index) {
    final frames = widget.film.frames;
    if (frames != null && _frameTimes.isNotEmpty) {
      final frame = frames.getFrame(_frameTimes[index]);
      return frame == null ? const SizedBox.expand() : trickplaySlide(frame);
    }
    final paths = _artPaths;
    if (paths.isEmpty) return const SizedBox.expand();
    return _ArtSlide(item: widget.film.item, path: paths[index % paths.length]);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final item = widget.film.item;
    final slideCount = _frameTimes.isNotEmpty ? _frameTimes.length : _artPaths.length;
    final offset = item.viewOffsetMs ?? 0;
    final duration = item.durationMs ?? 0;
    String? note;
    if (offset > 0 && duration > offset) {
      final left = Duration(milliseconds: duration - offset);
      note = t.screensaver.minutesLeft(minutes: '${(left.inSeconds / 60).ceil()}');
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ScreensaverSlideshow(slideCount: slideCount, slideBuilder: _slide, blur: _frameTimes.isNotEmpty ? 2.5 : 6),
        ScreensaverBurnInGuard(
          child: Stack(
            children: [
              Positioned(
                left: 48 * s,
                bottom: 44 * s,
                right: 48 * s,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: ScreensaverInfoCard(
                    item: item,
                    showGenres: true,
                    showPlot: true,
                    note: note,
                    hint: t.screensaver.openHint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
