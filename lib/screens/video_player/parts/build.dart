part of '../../video_player_screen.dart';

extension _VideoPlayerBuildMethods on VideoPlayerScreenState {
  static const double _videoLayoutSizeTolerance = 0.1;
  static const double _pinchZoomActivationThreshold = 0.06;
  static const int _pinchZoomActivationUpdateThreshold = 3;

  bool _isSameVideoLayoutSize(Size a, Size b) {
    return (a.width - b.width).abs() <= _videoLayoutSizeTolerance &&
        (a.height - b.height).abs() <= _videoLayoutSizeTolerance;
  }

  void _scheduleVideoLayoutUpdate(Size newSize) {
    final currentPlayer = player;
    if (currentPlayer == null) return;

    final lastSize = _lastVideoLayoutSize;
    if (_lastVideoLayoutPlayer == currentPlayer && lastSize != null && _isSameVideoLayoutSize(lastSize, newSize)) {
      return;
    }

    _pendingVideoLayoutSize = newSize;
    if (_videoLayoutUpdateScheduled) return;
    _videoLayoutUpdateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _videoLayoutUpdateScheduled = false;
      if (!mounted) return;

      final pendingSize = _pendingVideoLayoutSize;
      final currentPlayer = player;
      _pendingVideoLayoutSize = null;
      if (pendingSize == null || currentPlayer == null) return;

      final lastSize = _lastVideoLayoutSize;
      if (_lastVideoLayoutPlayer == currentPlayer &&
          lastSize != null &&
          _isSameVideoLayoutSize(lastSize, pendingSize)) {
        return;
      }

      _lastVideoLayoutSize = pendingSize;
      _lastVideoLayoutPlayer = currentPlayer;
      _videoFilterManager?.updatePlayerSize(pendingSize);
      _visualEffects.onResize(pendingSize);
      unawaited(currentPlayer.updateFrame());
    });
  }

  PlaybackSourceSubtitleChoice? _selectedSourceSubtitleChoiceForControls(List<MediaSubtitleTrack> tracks) {
    if (tracks.isEmpty) return null;
    if (widget.isLive) {
      // Live selection is owned by the session state, not a PlaybackSession.
      final selected = _live.selectedSubtitle;
      return selected == null
          ? const PlaybackSourceSubtitleChoice.off()
          : PlaybackSourceSubtitleChoice.source(selected.id);
    }
    final selection = _playbackSession?.subtitleSelection;
    if (selection != null) {
      if (selection.isOff) return const PlaybackSourceSubtitleChoice.off();
      final sourceId = selection.primarySourceStreamId;
      if (sourceId != null && tracks.any((track) => track.id == sourceId)) {
        return PlaybackSourceSubtitleChoice.source(sourceId);
      }
    }
    // No fallback to `MediaSubtitleTrack.selected`. That flag is the server's
    // *request* (Jellyfin `DefaultSubtitleStreamIndex`)
    // and feeds `TrackSelectionService.selectSubtitleTrack` Priority 2 as an
    // input; it is never a report of what the resolver settled on, and live
    // tune metadata can carry it stale. Reading it back here ticked rows that
    // were never selected.
    return const PlaybackSourceSubtitleChoice.off();
  }

  List<PlaybackSubtitleSidecar> _sourceSubtitleSidecarsForControls() =>
      _playbackSession?.context.result.subtitleSidecars ?? const <PlaybackSubtitleSidecar>[];

  List<MediaSubtitleTrack> _sourceSubtitleTracksForControls() {
    if (widget.isLive) {
      // The live session lists only server-deliverable (burnable) streams;
      // in-band captions stay in the native player track list.
      return _live.session?.subtitleTracks ?? const <MediaSubtitleTrack>[];
    }
    final sidecarSourceIds = {for (final sidecar in _sourceSubtitleSidecarsForControls()) ?sidecar.sourceStreamId};
    return selectableSourceSubtitleTracks(
      _currentMediaInfo?.subtitleTracks ?? const <MediaSubtitleTrack>[],
      isTranscoding: _isTranscoding,
      sidecarSourceIds: sidecarSourceIds,
    );
  }

  Widget _buildLoadingSpinner() {
    // Old School opening on the guide keeps the guide up while the player
    // starts, so the start-up channel never flashes a full black screen.
    if (widget.isOldSchool && !_os.fullScreen) return _buildOldSchoolLoading(context);
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: PlayerLoadingIndicator()),
    );
  }

  /// The screen's failure surface, shared by a core that failed to start and
  /// a media open that failed after it did. Retry is the primary action and
  /// takes focus explicitly: a child `autofocus` never fires here, because
  /// the screen-level [Focus] claims the scope while the loading spinner is
  /// up and Flutter drops a later autofocus request once the scope already
  /// has a focused child. See [VideoPlayerScreenState._initializationErrorFocusNode].
  Widget _buildPlaybackFailure(String message, {required VoidCallback onRetry}) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: .min,
              children: [
                const AppIcon(Symbols.error_rounded, color: Colors.white70, size: 44, fill: 1),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: .center,
                  children: [
                    FocusableButton(
                      focusNode: _initializationErrorFocusNode,
                      onPressed: onRetry,
                      child: FilledButton(onPressed: onRetry, child: Text(t.common.retry)),
                    ),
                    const SizedBox(width: 12),
                    FocusableButton(
                      onPressed: () => unawaited(_handleBackButton()),
                      child: OutlinedButton(
                        onPressed: () => unawaited(_handleBackButton()),
                        child: Text(t.common.back),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startMobileZoomGesture() {
    // Pinch-to-zoom is one of the optional touch gestures (#1810).
    if (!SettingsService.instance.read(SettingsService.gesturePinchToZoom)) return;
    final filterManager = _videoFilterManager;
    if (filterManager == null || _isPinchZooming) return;

    _isPinchZooming = true;
    _pinchZoomActivationUpdateCount = 0;
    _pinchZoomChanged = false;
    _pinchStartZoomScale = filterManager.zoomScale;
  }

  void _clearMobileZoomGesture() {
    _isPinchZooming = false;
    _pinchZoomActivationUpdateCount = 0;
    _pinchZoomChanged = false;
    _pinchStartZoomScale = null;
  }

  /// Whether the poster corner shows over what's playing (local/plans/
  /// playback-corner.md): a film or episode, not live TV; in Old School only
  /// over the main feature full screen, never over a break item or a film's
  /// own trailer.
  bool _posterCornerShows(BuildContext context) {
    if (widget.isLive || player == null) return false;
    if (widget.isOldSchool) {
      // Not under the "Now playing" card either, so the two never show
      // together when the controls come up (Adrian, 2026-10-18).
      if (!_os.fullScreen || _os.playingPreRoll || _os.startCardShowing != null) return false;
      final channelId = _osController.tunedChannelId;
      if (channelId == null) return false;
      final id = _currentMetadata.id;
      final feature = _osController
          .entriesFor(channelId)
          .any(
            (e) =>
                e.itemId == id &&
                (e.kind == OldSchoolEntryKind.movie || e.kind == OldSchoolEntryKind.episode || e.special),
          );
      if (!feature) return false;
    }
    return _cornerGate.shows(context, _currentMetadata);
  }

  /// The poster corner, coming and going with the controls.
  Widget _posterCorner() => ValueListenableBuilder<bool>(
    valueListenable: _chromeController,
    builder: (context, controlsVisible, _) => PlaybackCorner(
      metadata: _currentMetadata,
      player: player!,
      controlsVisible: controlsVisible,
      badges: _formatBadges(),
    ),
  );

  /// The playing file's resolution, HDR kind and audio track for the corner's
  /// format row: the chosen version's size, the source's display info, and
  /// the audio track picked (else the server's default, else the first).
  List<FormatBadge> _formatBadges() {
    final info = _currentMediaInfo;
    final versions = _availableVersions;
    final index = _effectiveSelectedMediaIndex;
    final version = index >= 0 && index < versions.length ? versions[index] : null;
    final tracks = info?.audioTracks ?? const <MediaAudioTrack>[];
    final audio =
        tracks.where((t) => t.id == _selectedAudioStreamId).firstOrNull ??
        tracks.where((t) => t.selected).firstOrNull ??
        tracks.firstOrNull;
    return formatBadges(
      width: version?.width,
      height: version?.resolutionHeight,
      display: info?.displayCriteria,
      audio: audio,
    );
  }

  Widget _buildVideoPlayer(BuildContext context) {
    // Cache platform detection to avoid multiple calls
    final isMobile = PlatformDetector.isMobile(context);
    final hideChromeOnMouseExit = !(isMobile && !PlatformDetector.isTV());
    final posterCorner = _posterCornerShows(context);

    // Back handling (sheet-close + player exit) is owned by the OverlaySheetHost
    // that wraps this widget — see video_player_screen.dart (canPop/onSystemBack).
    return Scaffold(
      // Use transparent background on macOS when native video layer is active
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent, // Allow taps to pass through to controls
        onScaleStart: (details) {
          if (!isMobile) return;
          if (details.pointerCount >= 2) _startMobileZoomGesture();
        },
        onScaleUpdate: (details) {
          if (!isMobile) return;
          if (details.pointerCount < 2) return;
          if (!_isPinchZooming) _startMobileZoomGesture();

          final startZoom = _pinchStartZoomScale;
          final filterManager = _videoFilterManager;
          if (!_isPinchZooming || startZoom == null || filterManager == null) return;
          // Snap through 100% so pinching back undoes a zoom exactly, which is
          // the touch path to an unzoomed picture (#1505).
          final nextZoomScale = VideoFilterManager.normalizeZoomScale(
            VideoFilterManager.snapPinchZoomScale(startZoom * details.scale),
          );

          if (!_pinchZoomChanged) {
            if ((details.scale - 1.0).abs() <= _pinchZoomActivationThreshold) {
              _pinchZoomActivationUpdateCount = 0;
              return;
            }

            _pinchZoomActivationUpdateCount++;
            if (_pinchZoomActivationUpdateCount < _pinchZoomActivationUpdateThreshold) return;
            if (nextZoomScale == filterManager.zoomScale) return;

            _pinchZoomChanged = true;
            _ambientLightingService?.disable();
          }

          filterManager.setZoomScale(nextZoomScale);
        },
        onScaleEnd: (details) {
          if (!isMobile) return;
          if (!_isPinchZooming) return;
          if (!_pinchZoomChanged) {
            _clearMobileZoomGesture();
            return;
          }

          final zoomScale = _videoFilterManager?.zoomScale ?? 1.0;
          _visualEffects.showZoomToast(zoomScale);
          _clearMobileZoomGesture();
          _setPlayerState(() {});
        },
        child: PlayerChromeInteractionRegion(
          controller: _chromeController,
          hideOnExit: hideChromeOnMouseExit,
          // Clicks, touches and mouse moves while paused restart the paused
          // screensaver's wait (PLAN_SHA_102); never consumed.
          child: Listener(
            onPointerDown: (_) => _pausedScreensaver.noteActivity(),
            onPointerHover: (_) => _pausedScreensaver.noteActivity(),
            child: Stack(
              children: [
                // Everything under the paused screensaver stops animating while
                // it shows (PLAN_SHA_103 fix); the paused video is still anyway. A plain
                // (not positioned) child, so the layers size exactly as before.
                ScreensaverCover(
                  covering: _pausedScreensaver,
                  offstage: false,
                  child: Stack(
                    children: [
                      // macOS PiP placeholder — video is in PiP window, show background with icon
                      // Placed before Video so controls render on top
                      if (Platform.isMacOS) const VideoPlayerMacPipPlaceholder(),
                      _wrapOldSchool(
                        context,
                        Center(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final newSize = Size(constraints.maxWidth, constraints.maxHeight);
                              _scheduleVideoLayoutUpdate(newSize);

                              var authority = (canControlPlayback: true, canNavigateMediaItems: true);
                              try {
                                authority = context
                                    .select<
                                      WatchTogetherProvider,
                                      ({bool canControlPlayback, bool canNavigateMediaItems})
                                    >(
                                      (wt) => (
                                        canControlPlayback: !wt.isInSession || wt.canControl(),
                                        canNavigateMediaItems: !wt.isInSession || wt.isHost,
                                      ),
                                    );
                              } catch (_) {
                                // Watch Together is optional outside the main app shell.
                              }
                              if (_lastMediaControlAuthority != authority) {
                                _lastMediaControlAuthority = authority;
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  if (mounted) unawaited(_mediaControls.syncAvailability());
                                });
                              }

                              // The screen answers next/previous once for every entry
                              // point; the buttons add only the in-flight and room
                              // authority gates so a control cannot look live while it
                              // does nothing. Live TV is never room-bound, and its zap
                              // debounces itself through the transition gate.
                              // Old School never skips to another item (PLAN_SHA_21).
                              final canNavigateItems =
                                  !widget.isOldSchool && (widget.isLive || authority.canNavigateMediaItems);
                              final onNext = _hasNextItem && !_episode.isLoadingNext && canNavigateItems
                                  ? _navigateToNextItem
                                  : null;
                              final onPrevious = _hasPreviousItem && canNavigateItems ? _navigateToPreviousItem : null;
                              // IPTV draws its own banner over the picture.
                              final showControls = !widget.isIptv && (!widget.isOldSchool || _os.fullScreen);

                              final sourceAudioTracks = _currentMediaInfo?.audioTracks ?? const <MediaAudioTrack>[];
                              final sourceSubtitleSidecars = _sourceSubtitleSidecarsForControls();
                              final sourceSubtitleTracks = _sourceSubtitleTracksForControls();

                              return Video(
                                player: player!,
                                hasFirstFrame: _firstFrame.uiReady,
                                controls: !showControls
                                    ? null
                                    : (context) => PlayerVideoControls(
                                        player: player!,
                                        volumeController: _volumeController!,
                                        metadata: _currentMetadata,
                                        onNext: onNext,
                                        onPrevious: onPrevious,
                                        availableVersions: _availableVersions,
                                        selectedMediaIndex: _effectiveSelectedMediaIndex,
                                        selectedQualityPreset: _selectedQualityPreset,
                                        serverSupportsTranscoding: _serverSupportsTranscoding,
                                        isTranscoding: _isTranscoding,
                                        serverConversion: _playbackSession?.context.result.serverConversion,
                                        isOfflinePlayback: _isOfflinePlayback,
                                        sourceAudioTracks: sourceAudioTracks,
                                        selectedAudioStreamId: _selectedAudioStreamId,
                                        sourceSubtitleTracks: sourceSubtitleTracks,
                                        selectedSubtitleChoice: _selectedSourceSubtitleChoiceForControls(
                                          sourceSubtitleTracks,
                                        ),
                                        selectedSecondarySubtitleStreamId:
                                            _playbackSession?.subtitleSelection.secondarySourceStreamId,
                                        sourceSubtitleSidecars: sourceSubtitleSidecars,
                                        sourcePartId: _currentMediaInfo?.partId,
                                        onPlaybackSourceChanged: _switchPlaybackSource,
                                        onTogglePIPMode: _togglePIPMode,
                                        boxFitMode: _videoFilterManager?.boxFitMode ?? 0,
                                        videoZoomScale: _videoFilterManager?.zoomScale ?? 1.0,
                                        onCycleBoxFitMode: _visualEffects.cycleBoxFitMode,
                                        onVideoZoomChanged: _visualEffects.setZoom,
                                        onZoomIn: _visualEffects.zoomIn,
                                        onZoomOut: _visualEffects.zoomOut,
                                        onResetVideoZoom: _visualEffects.resetZoom,
                                        onCycleAudioTrack: _cycleAudioTrack,
                                        onCycleSubtitleTrack: _cycleSubtitleTrack,
                                        onAudioTrackChanged: _onAudioTrackChanged,
                                        onSubtitleTrackChanged: _onSubtitleTrackChanged,
                                        onSecondarySubtitleTrackChanged: _onSecondarySubtitleTrackChanged,
                                        onSeekRequested: _seekPlayback,
                                        onRateRequested: _setPlaybackRate,
                                        onPlayPauseRequested: _handleControlsTransport,
                                        onBack: widget.isOldSchool ? _oldSchoolHeaderBack : _handleBackButton,
                                        onCreditsStartChanged: (start) => _creditsStart = start,
                                        onReachedEnd: ({skipAutoPlayCountdown = false}) =>
                                            _onVideoCompleted(true, skipAutoPlayCountdown: skipAutoPlayCountdown),
                                        canControl: authority.canControlPlayback,
                                        canNavigateMediaItems: authority.canNavigateMediaItems && !widget.isOldSchool,
                                        hasFirstFrame: _firstFrame.uiReady,
                                        playNextFocusNode: _episode.showPlayNextDialog
                                            ? _playNextConfirmFocusNode
                                            : null,
                                        playbackPromptOpen: _showStillWatchingPrompt,
                                        chromeController: _chromeController,
                                        shaderService: _shaderService,
                                        // ignore: no-empty-block - state update triggers rebuild to reflect shader change
                                        onShaderChanged: () => _setPlayerState(() {}),
                                        thumbnailDataBuilder: _scrubPreviewSource?.isAvailable == true
                                            ? _getThumbnailData
                                            : null,
                                        isLive: widget.isLive,
                                        liveChannelName: _live.channelName,
                                        captureBuffer: _live.captureBuffer,
                                        isAtLiveEdge: _live.atLiveEdge,
                                        liveEpochForPosition: widget.isLive ? _liveEpochForPosition : null,
                                        onLiveSeek: _live.captureBuffer != null ? _seekLiveToEpoch : null,
                                        onLiveSeekBy: _live.captureBuffer != null ? _liveSeek.seekBy : null,
                                        onJumpToLive: _live.captureBuffer != null && !_live.atLiveEdge
                                            ? _jumpToLiveEdge
                                            : null,
                                        isAmbientLightingEnabled: _ambientLightingService?.isEnabled ?? false,
                                        onToggleAmbientLighting: _ambientLightingService?.isSupported == true
                                            ? _visualEffects.toggleAmbientLighting
                                            : null,
                                        toastController: _toastController,
                                        oldSchool: widget.isOldSchool ? _oldSchoolControls : null,
                                        posterCorner: posterCorner,
                                      ),
                              );
                            },
                          ),
                        ),
                      ),
                      // The poster corner over a film or episode; Old School puts its
                      // own in the page.
                      if (posterCorner && !widget.isOldSchool) _posterCorner(),
                      // Netflix-style auto-play overlay (hidden in PiP mode)
                      VideoPlayerPlayNextOverlay(
                        visible: _episode.showPlayNextDialog,
                        nextEpisode: _episode.next,
                        autoPlayCountdown: _episode.autoPlayCountdown,
                        cancelFocusNode: _playNextCancelFocusNode,
                        confirmFocusNode: _playNextConfirmFocusNode,
                        chromeController: _chromeController,
                        onCancel: _cancelAutoPlay,
                        onPlayNext: _playNext,
                      ),
                      // "Still watching?" overlay (hidden in PiP mode)
                      VideoPlayerStillWatchingOverlay(
                        visible: _showStillWatchingPrompt,
                        countdown: _stillWatchingCountdown,
                        pauseFocusNode: _stillWatchingPauseFocusNode,
                        continueFocusNode: _stillWatchingContinueFocusNode,
                        chromeController: _chromeController,
                        onPause: _onStillWatchingPause,
                        onContinue: _onStillWatchingContinue,
                      ),
                      // Fork: "Upgrade Ready" with Switch now (local/plans/new-copy-toast.md).
                      VideoPlayerUpgradeReadyOverlay(
                        message: _upgradeNotice,
                        notNowFocusNode: _upgradeNotNowFocusNode,
                        switchFocusNode: _upgradeSwitchFocusNode,
                        chromeController: _chromeController,
                        onNotNow: _hideUpgradeNotice,
                        onSwitch: () => unawaited(_switchToUpgradedCopy()),
                      ),
                      // Buffering indicator (also shows during initial load, but not when exiting)
                      // Hidden in PiP mode
                      // IPTV in the corner shows its own, inside the window.
                      if (!widget.isIptv || _iptv.fullScreen)
                        VideoPlayerBufferingOverlay(
                          isBuffering: _isBuffering,
                          hasFirstFrame: _firstFrame.uiReady,
                          isExiting: _isExiting,
                        ),
                      // Watch Together overlays (isolated from video surface repaints)
                      const VideoPlayerWatchTogetherOverlays(),
                    ],
                  ),
                ),
                // After a long pause: title, poster, times over a slideshow of
                // what was watched (PLAN_SHA_102).
                if (_pausedScreensaver.value && player != null) _buildPausedScreensaver(),
                // The setting a remote (Home Assistant) is changing, in the
                // bottom-right corner; never takes focus (PLAN_SHA_104).
                const PictureTuningReadoutOverlay(),
                // Black overlay during exit (no spinner - just covers transparency)
                VideoPlayerExitOverlay(isExiting: _isExiting),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
