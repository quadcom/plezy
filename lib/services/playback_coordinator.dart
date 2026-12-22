import 'dart:async';

import '../utils/app_logger.dart';

/// Tracks the screen that owns video playback, and the corner-box video.
///
/// The video core is owned by its screen and may finish retiring after the
/// route is removed. The video screen calls [claimVideo] at the very start of
/// its player initialization so a video still playing in the corner box is
/// stopped first.
class PlaybackCoordinator {
  PlaybackCoordinator._();

  static final PlaybackCoordinator instance = PlaybackCoordinator._();

  Future<void> Function()? _shutdownVideoSession;
  Future<bool> Function()? _exitVideoSession;
  final Set<Future<void>> _videoRetirements = {};

  bool get hasVideoSession => _shutdownVideoSession != null || _videoRetirements.isNotEmpty;

  /// Explicit user/agent stop, unlike shutdown, also leaves the player route.
  /// False means the owner requires a confirmation or cannot leave its route.
  Future<bool> stopVideoAndExit() async {
    var exited = _shutdownVideoSession == null;
    await Future.wait<void>([
      ..._videoRetirements,
      if (_exitVideoSession case final exit?)
        Future<bool>.sync(exit).then<void>((value) {
          exited = value;
        }),
    ]);
    return exited;
  }

  /// Register the screen that owns video, before its asynchronous startup.
  void registerVideoSession({required Future<void> Function() shutdown, Future<bool> Function()? stopAndExit}) {
    _shutdownVideoSession = shutdown;
    _exitVideoSession = stopAndExit;
  }

  /// A replaced screen must not release its successor's registration.
  /// Retirement remains owned independently until cleanup settles.
  void unregisterVideoSession(Future<void> Function() shutdown, {Future<void>? retirement}) {
    if (_shutdownVideoSession == shutdown) {
      _shutdownVideoSession = null;
      _exitVideoSession = null;
    }
    if (retirement == null || !_videoRetirements.add(retirement)) return;
    unawaited(
      retirement.then<void>(
        (_) {
          _videoRetirements.remove(retirement);
        },
        onError: (Object error, StackTrace stackTrace) {
          _videoRetirements.remove(retirement);
          appLogger.w('PlaybackCoordinator: video retirement failed', error: error, stackTrace: stackTrace);
        },
      ),
    );
  }

  /// Quiesce video and await its native stop, final report and pending retirements.
  /// The owner coalesces repeated calls; the application owns the deadline.
  Future<void> shutdownVideo() async {
    await Future.wait<void>([
      ..._videoRetirements,
      if (_shutdownVideoSession case final shutdown?) Future<void>.sync(shutdown),
    ]);
  }

  Future<void> Function()? _stopMiniVideo;

  /// A video moved into the corner box registers how to stop it.
  void registerMiniVideo({required Future<void> Function() stop}) => _stopMiniVideo = stop;

  void unregisterMiniVideo(Future<void> Function() stop) {
    if (_stopMiniVideo == stop) _stopMiniVideo = null;
  }

  /// Video playback is about to construct its native core: stop the corner
  /// box's video first.
  Future<void> claimVideo() async {
    // A video still playing in the corner box goes first: one player owns the
    // native video at a time (local/plans/video-mini-player.md).
    final mini = _stopMiniVideo;
    if (mini != null) {
      try {
        await mini();
      } catch (e, st) {
        appLogger.w('PlaybackCoordinator: mini player stop failed', error: e, stackTrace: st);
      }
    }
  }
}
