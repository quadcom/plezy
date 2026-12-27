import 'dart:async';

/// What a first-frame display negotiation was made for: the item, the frame
/// rate its source declares, and the matching settings in force. A later
/// open of the same item with an equal key presents what the display was
/// already matched to.
typedef DisplayNegotiationKey = ({String item, double? sourceFps, bool matchRate, bool matchResolution});

/// Per-screen state for display matching: the retry counter for backends
/// that detect fps only after rendering, whether a switch was already applied
/// for the current item, the MediaSession pause-suppression window armed
/// around HDMI renegotiations, and the hold that keeps the first frame behind
/// the loading UI while the display is negotiated from it.
///
/// One instance lives on the player screen; the open/reload pipelines call
/// [resetForNewItem] before each open and the display-matching paths flip
/// [applied]/[retries] as they negotiate.
class FrameRateMatcher {
  /// Retries left for late fps detection (ExoPlayer reports container fps
  /// only after ~8 rendered frames).
  int retries = 0;

  /// Whether a display switch was already applied for the current item —
  /// the post-first-frame path bails instead of switching twice.
  bool applied = false;

  Timer? _mediaPauseSuppressionTimer;
  Completer<bool>? _displayNegotiation;
  DisplayNegotiationKey? _negotiatedFor;

  /// A first-frame negotiation for [key] finished (the display switched, or
  /// already ran at the presented rate). Kept across [resetForNewItem], which
  /// runs before every open, reloads included.
  void recordNegotiatedDisplay(DisplayNegotiationKey key) => _negotiatedFor = key;

  /// The display may no longer be what the last negotiation left: it timed
  /// out or failed, another item opened, or the mode was handed back.
  void forgetNegotiatedDisplay() => _negotiatedFor = null;

  /// Whether a reload of the same item in this screen may open without the
  /// first-frame hold: the display was negotiated for exactly [key] earlier.
  /// First opens, other items and changed settings or source rates still
  /// negotiate.
  bool skipsFirstFrameHold({required bool sameItemReload, required DisplayNegotiationKey? key}) =>
      sameItemReload && key != null && _negotiatedFor == key;

  /// While non-null, the first frame must stay behind the loading UI: the
  /// open is negotiating the display from what mpv presents, and revealing
  /// the frame first would freeze it on screen through the HDMI blank (and
  /// the Apple TV mode-switch wait) instead of the spinner the pre-load
  /// switch used to hide it behind. Resolves true when the negotiation
  /// settled and the frame may show; false when a newer open or disposal
  /// abandoned it, in which case the waiter must not reveal anything — the
  /// newer item reveals its own first frame.
  Future<bool>? get displayNegotiation => _displayNegotiation?.future;

  /// A first-frame display negotiation is about to start for the item. The
  /// returned token identifies it: only [endDisplayNegotiation] with that
  /// token settles it, so a negotiation that outlives a reload cannot
  /// release the reload's own hold.
  Object beginDisplayNegotiation() {
    _abandonDisplayNegotiation();
    final negotiation = Completer<bool>();
    _displayNegotiation = negotiation;
    return negotiation;
  }

  /// The negotiation identified by [token] settled: release the first frame.
  void endDisplayNegotiation(Object? token) {
    final negotiation = _displayNegotiation;
    if (negotiation == null || !identical(negotiation, token)) return;
    _displayNegotiation = null;
    if (!negotiation.isCompleted) negotiation.complete(true);
  }

  void _abandonDisplayNegotiation() {
    final negotiation = _displayNegotiation;
    _displayNegotiation = null;
    if (negotiation != null && !negotiation.isCompleted) negotiation.complete(false);
  }

  /// Whether a MediaSession PauseEvent should be ignored right now because
  /// the display is (or may still be) renegotiating HDMI. Fire Stick (and
  /// similar Android TV devices) send onPause() through the MediaSession
  /// callback when the display mode changes for frame rate matching.
  bool get suppressesMediaPause => _mediaPauseSuppressionTimer?.isActive ?? false;

  /// Arm the pause-suppression window around an HDMI renegotiation. The
  /// window outlasts the switch by a safety margin on top of the user's
  /// configured extra delay.
  void beginSuppressWindow(int delaySec) {
    _mediaPauseSuppressionTimer?.cancel();
    _mediaPauseSuppressionTimer = Timer(Duration(seconds: 2 + delaySec + 1), () {
      _mediaPauseSuppressionTimer = null;
    });
  }

  /// Reset the per-item negotiation state before opening new media.
  void resetForNewItem() {
    retries = 0;
    applied = false;
    _abandonDisplayNegotiation();
  }

  /// Cancel any active suppression window when the owning screen is disposed.
  void dispose() {
    _mediaPauseSuppressionTimer?.cancel();
    _mediaPauseSuppressionTimer = null;
    _abandonDisplayNegotiation();
  }
}
