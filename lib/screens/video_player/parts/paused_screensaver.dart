part of '../../video_player_screen.dart';

/// The paused screensaver's wiring in the player (PLAN_SHA_102). The widget is
/// `widgets/paused_screensaver.dart`, the timing `paused_screensaver_controller.dart`.
extension _VideoPlayerPausedScreensaverMethods on VideoPlayerScreenState {
  /// The wait before it shows, from Settings > Playback; null = off.
  Duration? _pausedScreensaverDelay() {
    final settings = SettingsService.instanceOrNull;
    if (settings == null) return null;
    return settings
        .read(SettingsService.pausedScreensaverDelay)
        .resolve(bigScreen: PlatformDetector.isTV() || PlatformDetector.isDesktopOS());
  }

  /// Never over live TV, Old School, IPTV, trailers and extras, the corner
  /// mini player or picture-in-picture, a prompt, a menu or a dialog, or a
  /// player that hasn't shown its first frame.
  bool _pausedScreensaverBlocked() {
    if (!mounted || _mini || _shuttingDown) return true;
    if (widget.isLive || widget.isOldSchool || widget.isIptv || widget.isTrailer) return true;
    if (_currentMetadata.kind == MediaKind.clip) return true;
    if (!_isPlayerInitialized || player == null || !_firstFrame.uiReady.value) return true;
    if (PipService().isPipActive.value) return true;
    if (_showStillWatchingPrompt || _episode.showPlayNextDialog || _upgradeNotice != null) return true;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return true;
    final sheetContext = _overlayChildKey.currentContext;
    if (sheetContext != null && (OverlaySheetController.maybeOf(sheetContext)?.isOpen ?? false)) return true;
    return false;
  }

  /// Every key press while paused restarts the wait. Never consumes the key.
  bool _pausedScreensaverKeyActivity(KeyEvent event) {
    if (event is KeyDownEvent) _pausedScreensaver.noteActivity();
    return false;
  }

  void _onPausedScreensaverChanged() {
    if (mounted) _setPlayerState(() {});
  }

  /// Larger trick-play frames for the screensaver, made alongside the scrub
  /// bar's (no network until a frame is drawn).
  void _queueScreensaverFramesLoad({
    required MediaItem metadata,
    required MediaSourceInfo mediaInfo,
    required MediaServerClient mediaClient,
  }) {
    unawaited(
      mediaClient
          .createScrubPreviewSource(item: metadata, mediaSource: mediaInfo, targetWidth: 480)
          .then((source) {
            if (source == null) return;
            if (mounted &&
                _currentMetadata.globalKey == metadata.globalKey &&
                _currentMediaInfo?.partId == mediaInfo.partId) {
              _screensaverFrames?.dispose();
              _screensaverFrames = source;
            } else {
              source.dispose();
            }
          })
          .catchError((Object e, StackTrace st) {
            appLogger.d('Paused screensaver frames unavailable', error: e, stackTrace: st);
          }),
    );
  }

  void _dropScreensaverFrames() {
    _pausedScreensaver.stop();
    final frames = _screensaverFrames;
    _screensaverFrames = null;
    frames?.dispose();
  }

  Widget _buildPausedScreensaver() {
    final state = player!.state;
    final item = _currentMetadata;
    final client = context.tryGetMediaClientForServer(serverIdOrNull(item.serverId));
    final stillsClient = client is JellyfinClient ? client : null;
    return PausedScreensaver(
      key: ValueKey('paused_screensaver_${item.globalKey}'),
      item: item,
      progress: ScreensaverProgress(position: state.position, duration: state.duration, rate: state.rate),
      frames: DevicePerformance.isReduced ? null : (_screensaverFrames ?? _scrubPreviewSource),
      // PlezyFin's sharp stills (PLAN_SHA_106 step 2), when the server makes them.
      loadStills: stillsClient == null ? null : () => stillsClient.fetchScreensaverStills(item.id),
      stillPath: stillsClient == null ? null : (still) => stillsClient.screensaverStillPath(item.id, still),
      onDismiss: _pausedScreensaver.dismiss,
      onResume: (_) {
        _pausedScreensaver.dismiss();
        unawaited(_remoteTransport(TransportCommand.play, source: 'Paused screensaver'));
      },
    );
  }
}
