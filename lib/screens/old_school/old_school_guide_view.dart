import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../focus/dpad_navigator.dart';
import '../../focus/key_event_utils.dart';
import '../../i18n/strings.g.dart';
import '../../models/old_school.dart';
import '../../services/image_cache_service.dart';
import '../../services/old_school_reminders.dart';
import '../../theme/mono_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_icon.dart';
import 'old_school_controller.dart';
import 'old_school_layout.dart';
import 'old_school_programme_dialog.dart';

enum _Zone { exit, window, channel, grid }

/// The Old School guide: details of the picked programme, the corner window
/// (a hole the player's video shows through, or a placeholder before
/// anything plays) and the channel grid.
///
/// D-pad: up/down move between channels, left/right through time, OK tunes
/// a programme that's on now or shows a later one's details. Left past now
/// picks the channel cell (OK tunes it); Left again there, or Play/Pause
/// anywhere, goes back to the channel full screen. Back is left to the page (it shrinks the video or asks "Press Back again to leave").
class OldSchoolGuideView extends StatefulWidget {
  final OldSchoolController controller;
  final OldSchoolLayout layout;

  /// Whether a channel plays in the window (the player is up). Without it
  /// the window shows a placeholder and nothing is cut out.
  final bool videoActive;
  final ValueChanged<OldSchoolChannel> onTune;

  /// Picking the window: back to full screen.
  final VoidCallback onEnlarge;
  final VoidCallback onExit;

  /// Channel up (+1) / down (-1) from the remote's channel keys.
  final ValueChanged<int>? onChannelStep;
  final FocusNode? focusNode;

  const OldSchoolGuideView({
    super.key,
    required this.controller,
    required this.layout,
    required this.videoActive,
    required this.onTune,
    required this.onEnlarge,
    required this.onExit,
    this.onChannelStep,
    this.focusNode,
  });

  @override
  State<OldSchoolGuideView> createState() => _OldSchoolGuideViewState();
}

class _OldSchoolGuideViewState extends State<OldSchoolGuideView> {
  late final FocusNode _ownFocusNode = FocusNode(debugLabel: 'old_school_guide');
  FocusNode get _focusNode => widget.focusNode ?? _ownFocusNode;

  final ScrollController _rows = ScrollController();
  Timer? _clock;

  _Zone _zone = _Zone.grid;
  int _row = 0;
  OldSchoolEntry? _focused;
  DateTime? _viewStart;
  bool _placedInitialFocus = false;

  OldSchoolController get _c => widget.controller;
  OldSchoolLayout get _layout => widget.layout;
  OldSchoolReminderService get _reminders => OldSchoolReminderService.instance;

  @override
  void initState() {
    super.initState();
    _c.addListener(_onControllerChanged);
    _reminders.addListener(_onRemindersChanged);
    FocusManager.instance.addListener(_onPrimaryFocusChanged);
    _clock = Timer.periodic(const Duration(seconds: 30), (_) => _onClockTick());
    _onControllerChanged();
    // Autofocus is not enough when the video shrinks into the corner: the
    // player's controls still hold focus then, and the remote must land here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void didUpdateWidget(OldSchoolGuideView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
    if (!widget.videoActive && _zone == _Zone.window) _zone = _Zone.grid;
  }

  /// Focus can fall to nothing under the guide: a reminder notice's Switch
  /// lets go of focus, and a tune that fails or finds nothing on left the
  /// remote dead (local/plans/tv-focus-traps.md 3a). As the IPTV guide: while
  /// this screen is on top, the guide takes focus back whenever nothing real
  /// holds it (a dialog is its own route). Inside the player, the player's
  /// own reclaim does this.
  void _onPrimaryFocusChanged() {
    if (widget.videoActive) return;
    final primary = FocusManager.instance.primaryFocus;
    if (primary != null && primary is! FocusScopeNode) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.videoActive || _focusNode.hasFocus) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
      final now = FocusManager.instance.primaryFocus;
      if (now == null || now is FocusScopeNode) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onPrimaryFocusChanged);
    _c.removeListener(_onControllerChanged);
    _reminders.removeListener(_onRemindersChanged);
    _clock?.cancel();
    _rows.dispose();
    _ownFocusNode.dispose();
    super.dispose();
  }

  // --- Time ---------------------------------------------------------------

  static DateTime _floorHalfHour(DateTime t) => DateTime.utc(t.year, t.month, t.day, t.hour, t.minute >= 30 ? 30 : 0);

  /// The earliest the grid may start: the half hour now falls in. Past
  /// programmes can't be watched, so the guide never shows them.
  DateTime get _earliestStart => _floorHalfHour(_c.serverNow);

  DateTime get _start => _viewStart ?? _earliestStart;

  Duration get _visibleSpan => Duration(minutes: (_layout.visibleHours * 60).round());

  DateTime get _viewEnd => _start.add(_visibleSpan);

  double get _blocksWidth => _layout.gridRect.width - _layout.channelColumnWidth;

  double get _pixelsPerMinute => _blocksWidth / (_layout.visibleHours * 60);

  double _xFor(DateTime t) => t.difference(_start).inSeconds / 60 * _pixelsPerMinute;

  void _onClockTick() {
    if (!mounted) return;
    setState(() {
      if (_start.isBefore(_earliestStart)) _viewStart = _earliestStart;
      final focused = _focused;
      if (focused != null && !focused.end.isAfter(_c.serverNow)) {
        final channel = _channelAt(_row);
        _focused = channel == null ? null : _blockFor(channel, _c.currentOrNextProgramme(channel.id));
      }
    });
  }

  void _setViewStart(DateTime start) {
    final earliest = _earliestStart;
    final latest = (_c.guideEnd ?? start).subtract(_visibleSpan);
    var next = start.isBefore(earliest) ? earliest : start;
    if (next.isAfter(latest) && latest.isAfter(earliest)) next = latest;
    if (next == _viewStart) return;
    _viewStart = next;
    unawaited(_c.extendIfNeeded(next.add(_visibleSpan)));
  }

  /// Shift the grid so [entry] is in view, leaving half an hour of context.
  void _revealEntry(OldSchoolEntry entry) {
    final viewEnd = _viewEnd;
    if (entry.start.isBefore(_start) && entry.end.isAfter(_start)) return;
    if (!entry.start.isBefore(_start) && entry.start.isBefore(viewEnd.subtract(const Duration(minutes: 30)))) return;
    _setViewStart(_floorHalfHour(entry.start).subtract(const Duration(minutes: 30)));
  }

  // --- Focus --------------------------------------------------------------

  /// A reminder set or cleared: the bells change.
  void _onRemindersChanged() {
    if (mounted) setState(() {});
  }

  void _onControllerChanged() {
    if (!mounted) return;
    setState(() {
      final channels = _c.channels;
      if (channels.isEmpty) return;
      if (_row >= channels.length) _row = channels.length - 1;
      if (!_placedInitialFocus && _c.hasLoaded) {
        _placedInitialFocus = true;
        final tuned = _c.indexOfChannel(_c.tunedChannelId);
        _row = tuned >= 0 ? tuned : 0;
        _focused = _blockFor(channels[_row], _c.currentOrNextProgramme(channels[_row].id));
        if (widget.videoActive) _zone = _Zone.grid;
        WidgetsBinding.instance.addPostFrameCallback((_) => _revealRow(_row, animate: false));
      }
    });
  }

  /// The guide block holding [entry]: the music block a music video sits
  /// in, or [entry] itself when it is a block of its own.
  OldSchoolEntry? _blockFor(OldSchoolChannel channel, OldSchoolEntry? entry) {
    if (entry == null) return null;
    return _c.guideEntriesFor(channel.id).where((b) => b.isOnAt(entry.start)).firstOrNull ?? entry;
  }

  OldSchoolChannel? _channelAt(int index) {
    final channels = _c.channels;
    return index >= 0 && index < channels.length ? channels[index] : null;
  }

  /// Blocks with less than this left (from now, or from their start) are
  /// passed over by the remote: at the grid's scale they are slivers, and
  /// a stop on one looked like the highlight had gone (Adrian, 2026-10-14).
  static const _minStop = Duration(minutes: 5);

  /// Whether the remote stops on [p]: not over, and not a sliver.
  bool _isStop(OldSchoolEntry p) {
    final now = _c.serverNow;
    return p.end.difference(p.start.isAfter(now) ? p.start : now) >= _minStop;
  }

  /// The cell on [channel] closest to [focusTime] (never earlier than now):
  /// the stop airing then, else the next stop; failing both, whatever is on
  /// then or next.
  OldSchoolEntry? _programmeNear(OldSchoolChannel channel, DateTime focusTime) {
    final now = _c.serverNow;
    final at = focusTime.isBefore(now) ? now : focusTime;
    final live = _c.guideEntriesFor(channel.id).where((p) => p.end.isAfter(now)).toList(growable: false);
    return live.where((p) => _isStop(p) && p.isOnAt(at)).firstOrNull ??
        live.where((p) => _isStop(p) && p.start.isAfter(at)).firstOrNull ??
        live.where((p) => p.isOnAt(at) || p.start.isAfter(at)).firstOrNull;
  }

  void _moveRow(int delta) {
    final next = _row + delta;
    final channel = _channelAt(next);
    if (channel == null) return;
    final focusTime = _focused == null ? _c.serverNow : _focused!.start.add(const Duration(minutes: 1));
    setState(() {
      _row = next;
      _focused = _programmeNear(channel, focusTime);
    });
    _revealRow(next);
  }

  /// Move along the row; false when there is nowhere to go (left of what's
  /// on now, or past the guide's end).
  bool _moveTime(int delta) {
    final channel = _channelAt(_row);
    if (channel == null) return false;
    final programmes = _c.guideEntriesFor(channel.id);
    final focused = _focused;
    if (focused == null) {
      final first = _programmeNear(channel, _start);
      if (first == null) return false;
      setState(() => _focused = first);
      return true;
    }
    final index = programmes.indexWhere((p) => p.start == focused.start);
    if (index < 0) return false;
    // Step over slivers; never onto something already over.
    OldSchoolEntry? target;
    for (var i = index + delta; i >= 0 && i < programmes.length; i += delta) {
      final candidate = programmes[i];
      if (!candidate.end.isAfter(_c.serverNow)) break;
      if (_isStop(candidate)) {
        target = candidate;
        break;
      }
    }
    final picked = target;
    if (picked == null) return false;
    setState(() {
      _focused = picked;
      _revealEntry(picked);
    });
    return true;
  }

  void _revealRow(int index, {bool animate = true}) {
    if (!_rows.hasClients) return;
    final rowHeight = _layout.rowHeight;
    final viewport = _rows.position.viewportDimension;
    final top = index * rowHeight;
    var offset = _rows.offset;
    if (top < offset + rowHeight) offset = top - rowHeight;
    if (top + rowHeight > offset + viewport - rowHeight) offset = top + 2 * rowHeight - viewport;
    offset = offset.clamp(0.0, _rows.position.maxScrollExtent);
    if (offset == _rows.offset) return;
    if (animate) {
      unawaited(_rows.animateTo(offset, duration: const Duration(milliseconds: 160), curve: Curves.easeOut));
    } else {
      _rows.jumpTo(offset);
    }
  }

  void _activate(OldSchoolChannel channel, OldSchoolEntry? entry) {
    // Starting within [_minStop] counts as on now: the remote skips the
    // sliver before it, so OK on it tunes the channel as before.
    if (entry == null || entry.start.isBefore(_c.serverNow.add(_minStop))) {
      widget.onTune(channel);
      return;
    }
    unawaited(_showDetails(channel, entry));
  }

  /// The big line for a cell, as the web guide words it: a break reads
  /// "Intermission", standby "Back soon"; anything else keeps its own name.
  static String _entryTitle(OldSchoolEntry entry) => switch (entry.kind) {
    OldSchoolEntryKind.intermission => t.oldSchool.intermission,
    OldSchoolEntryKind.musicVideos => t.oldSchool.musicVideos,
    OldSchoolEntryKind.standby => t.oldSchool.backSoon,
    _ => entry.title,
  };

  /// The small line: "Coming attraction" for a trailer, "Music video" for a
  /// music video, "Programmes resume shortly" for standby, else season and
  /// episode or year and rating. A special reads "Special presentation",
  /// as the web guide words it (PLAN_PFN_119).
  static String _entrySubtitle(OldSchoolEntry entry) => entry.special
      ? t.oldSchool.specialPresentation
      : switch (entry.kind) {
          OldSchoolEntryKind.trailer => t.oldSchool.comingAttraction,
          OldSchoolEntryKind.music || OldSchoolEntryKind.musicVideo => t.oldSchool.musicVideo,
          OldSchoolEntryKind.standby => t.oldSchool.resumeShortly,
          OldSchoolEntryKind.intermission || OldSchoolEntryKind.musicVideos => '',
          _ => entry.subtitle,
        };

  /// The longer text under a selected entry: an intermission lists what it
  /// plays, a music block the videos still to come, one per line; anything
  /// else has its overview.
  String? _entryDetail(OldSchoolEntry entry) {
    final now = _c.serverNow;
    return switch (entry.kind) {
      OldSchoolEntryKind.intermission => entry.breakItemNames.join('\n'),
      OldSchoolEntryKind.musicVideos => _musicVideosAfter(
        entry,
        now,
      ).where((v) => !v.isOnAt(now)).map((v) => v.name).join('\n'),
      _ => entry.overview,
    };
  }

  /// A music block's videos not yet finished at [at], in order.
  static Iterable<OldSchoolEntry> _musicVideosAfter(OldSchoolEntry block, DateTime at) =>
      block.breakItems.where((p) => p.kind == OldSchoolEntryKind.musicVideo && p.end.isAfter(at));

  /// The time line for [entry]: "Until 10:45 PM" for an intermission (the
  /// next programme's start); for a music block the video playing now, or
  /// when the block starts; else its subtitle and time span.
  String _entryTimeLine(OldSchoolEntry entry, {required bool is24}) {
    final end = formatClockTime(entry.end.toLocal(), is24Hour: is24);
    if (entry.kind == OldSchoolEntryKind.intermission) return t.oldSchool.intermissionUntil(time: end);
    if (entry.kind == OldSchoolEntryKind.musicVideos) {
      final now = _c.serverNow;
      final playing = _musicVideosAfter(entry, now).where((v) => v.isOnAt(now)).firstOrNull;
      if (playing != null) return t.oldSchool.nowPlayingVideo(title: playing.name);
      return t.oldSchool.musicFrom(time: formatClockTime(entry.start.toLocal(), is24Hour: is24));
    }
    return [
      if (_entrySubtitle(entry).isNotEmpty) _entrySubtitle(entry),
      '${formatClockTime(entry.start.toLocal(), is24Hour: is24)} – $end',
    ].join(' · ');
  }

  /// A later programme's details, with its poster and Remind me
  /// (local/plans/old-school-future-details.md).
  Future<void> _showDetails(OldSchoolChannel channel, OldSchoolEntry entry) async {
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    await showOldSchoolProgrammeDialog(
      context,
      controller: _c,
      channel: channel,
      entry: entry,
      title: _entryTitle(entry),
      timeLine: _entryTimeLine(entry, is24: is24),
      detail: _entryDetail(entry),
    );
    // Focus back on the grid for the remote.
    if (mounted) _focusNode.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key.isBackKey) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.channelUp || key == LogicalKeyboardKey.channelDown) {
      if (event is KeyDownEvent) widget.onChannelStep?.call(key == LogicalKeyboardKey.channelUp ? 1 : -1);
      return KeyEventResult.handled;
    }
    if (key.isSelectKey) {
      if (SelectKeyUpSuppressor.consumeIfSuppressed(event)) return KeyEventResult.handled;
      return handleOneShotSelect(event, _activateZone);
    }
    // Play/Pause on the remote: straight back to the channel full screen,
    // wherever the guide's focus has wandered.
    if (widget.videoActive && (key == LogicalKeyboardKey.mediaPlayPause || key == LogicalKeyboardKey.mediaPlay)) {
      if (event is KeyDownEvent) widget.onEnlarge();
      return KeyEventResult.handled;
    }
    if (!event.isActionable) return KeyEventResult.ignored;
    switch (_zone) {
      case _Zone.exit:
        if (key.isRightKey && widget.videoActive && !_layout.isPortraitPhone) {
          setState(() => _zone = _Zone.window);
        } else if (key.isDownKey) {
          setState(() => _zone = _Zone.grid);
        }
      case _Zone.window:
        if (key.isLeftKey) {
          setState(() => _zone = _Zone.exit);
        } else if (key.isDownKey) {
          setState(() => _zone = _Zone.grid);
        }
      case _Zone.channel:
        if (key.isUpKey) {
          if (_row == 0) {
            setState(() => _zone = widget.videoActive && !_layout.isPortraitPhone ? _Zone.window : _Zone.exit);
          } else {
            _moveRow(-1);
          }
        } else if (key.isDownKey) {
          _moveRow(1);
        } else if (key.isRightKey) {
          setState(() => _zone = _Zone.grid);
        } else if (key.isLeftKey) {
          // Left from the channel cell goes back to the channel full screen
          // (Adrian, 2026-10-13). A held key's repeats don't count.
          if (event is KeyDownEvent && widget.videoActive) widget.onEnlarge();
          return KeyEventResult.handled;
        }
      case _Zone.grid:
        if (key.isUpKey) {
          if (_row == 0) {
            setState(() => _zone = widget.videoActive && !_layout.isPortraitPhone ? _Zone.window : _Zone.exit);
          } else {
            _moveRow(-1);
          }
        } else if (key.isDownKey) {
          _moveRow(1);
        } else if (key.isLeftKey) {
          // Already at now: Left picks the channel cell. Only a fresh press,
          // so holding Left through time stops at now.
          if (!_moveTime(-1) && event is KeyDownEvent) setState(() => _zone = _Zone.channel);
          return KeyEventResult.handled;
        } else if (key.isRightKey) {
          _moveTime(1);
        } else {
          return KeyEventResult.ignored;
        }
    }
    return key.isDpadDirection ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  void _activateZone() {
    switch (_zone) {
      case _Zone.exit:
        widget.onExit();
      case _Zone.window:
        if (widget.videoActive) widget.onEnlarge();
      case _Zone.channel:
        final channel = _channelAt(_row);
        if (channel != null) widget.onTune(channel);
      case _Zone.grid:
        final channel = _channelAt(_row);
        if (channel != null) _activate(channel, _focused);
    }
  }

  // --- Build --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final tk = tokens(context);
    final layout = _layout;
    final content = Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: tk.bg)),
        _buildBackdrop(context),
        Positioned.fromRect(rect: layout.infoRect, child: _buildInfo(context)),
        Positioned.fromRect(rect: layout.gridRect, child: _buildGrid(context)),
      ],
    );
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Stack(
        children: [
          // Always a ClipPath, cutting the hole only while video shows: swapping
          // the wrapper in and out rebuilt the whole guide and reset its
          // scroll position (local/plans/iptv-guide-scroll.md).
          Positioned.fill(
            child: ClipPath(
              clipper: widget.videoActive ? OldSchoolHoleClipper(layout.windowRect) : null,
              child: content,
            ),
          ),
          Positioned.fromRect(rect: layout.windowRect, child: _buildWindow(context)),
          _buildExit(context),
        ],
      ),
    );
  }

  /// The entry the details panel describes: the window's programme while
  /// the window has focus, else the focused grid cell.
  ({OldSchoolChannel channel, OldSchoolEntry? entry})? _described() {
    if (_zone == _Zone.window || (_layout.isPortraitPhone && _zone != _Zone.grid)) {
      final tuned = _c.tunedChannel;
      if (tuned != null) return (channel: tuned, entry: _c.programmeAt(tuned.id) ?? _c.tune?.now);
    }
    final channel = _channelAt(_row);
    if (channel == null) return null;
    return (channel: channel, entry: _focused);
  }

  String? _imageUrl(OldSchoolImage? image, String type, int width) {
    if (image == null) return null;
    return _c.client.thumbnailUrl(
      '/Items/${Uri.encodeComponent(image.itemId)}/Images/$type?tag=${Uri.encodeQueryComponent(image.tag)}',
      width: width,
    );
  }

  Widget _buildBackdrop(BuildContext context) {
    final described = _described();
    final entry = described?.entry;
    final layout = _layout;
    if (entry == null || layout.isPortraitPhone) return const SizedBox.shrink();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final url = _imageUrl(entry.backdrop, 'Backdrop', (layout.size.width * dpr).round());
    if (url == null) return const SizedBox.shrink();
    final tk = tokens(context);
    final top = layout.gridRect.top;
    // The fan art sits beside the window rather than mostly under it (web
    // PLAN_SHA_21a, 2026-10-11). The window is always shown now, even before
    // a channel is picked, so this holds whether or not one plays (2026-10-18).
    return Positioned(
      left: layout.size.width * 0.15,
      right: layout.size.width - layout.windowRect.left,
      top: 0,
      height: top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Inset a little from the fade's solid edge: the picture's own edge
          // showed as a thin seam on the desktop (2026-10-11).
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Image(
              key: ValueKey(url),
              image: CachedNetworkImageProvider(url, cacheManager: MediaImageCacheManager.instance),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tk.bg, tk.bg, tk.bg.withValues(alpha: 0.55), tk.bg.withValues(alpha: 0.15)],
                stops: const [0, 0.06, 0.4, 1],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [tk.bg.withValues(alpha: 0), tk.bg],
                stops: const [0.6, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    final theme = Theme.of(context);
    final tk = tokens(context);
    final layout = _layout;
    final described = _described();
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    if (described == null) return const SizedBox.shrink();
    final channel = described.channel;
    final entry = described.entry;
    final now = _c.serverNow;
    final onNow = entry != null && entry.isOnAt(now);
    final accent = const Color(0xFFF5B400);
    final label = ['${channel.number}', channel.name, if (onNow) t.oldSchool.onNow].join(' · ').toUpperCase();

    final timeLine = entry == null ? t.oldSchool.nothingOn : _entryTimeLine(entry, is24: is24);
    final detail = entry == null ? null : _entryDetail(entry);

    if (layout.isPortraitPhone) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(color: accent, fontWeight: .w800, letterSpacing: 1.2),
              maxLines: 1,
              overflow: .ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              entry == null ? channel.name : _entryTitle(entry),
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: .w800),
              maxLines: 1,
              overflow: .ellipsis,
            ),
            Text(
              timeLine,
              style: theme.textTheme.bodyMedium?.copyWith(color: tk.textMuted),
              maxLines: 1,
              overflow: .ellipsis,
            ),
          ],
        ),
      );
    }

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final logoHeight = (layout.infoRect.height * 0.2).clamp(36.0, 96.0);
    final logoUrl = entry == null ? null : _imageUrl(entry.logo, 'Logo', (logoHeight * 3 * dpr).round());
    final horizontal = layout.size.width * 0.029;
    // A film's own trailer runs inside its slot, so it counts (PLAN_SHA_46).
    final runTime = entry?.slotRunTime;
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal, layout.infoRect.height * 0.2, horizontal, 8),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(color: accent, fontWeight: .w800, letterSpacing: 2),
            maxLines: 1,
            overflow: .ellipsis,
          ),
          SizedBox(height: logoHeight * 0.2),
          SizedBox(
            height: logoHeight,
            child: logoUrl == null
                ? Align(alignment: Alignment.centerLeft, child: _titleText(theme, entry, channel))
                : Image(
                    key: ValueKey(logoUrl),
                    image: CachedNetworkImageProvider(logoUrl, cacheManager: MediaImageCacheManager.instance),
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Align(alignment: Alignment.centerLeft, child: _titleText(theme, entry, channel)),
                  ),
          ),
          SizedBox(height: logoHeight * 0.2),
          Text(
            timeLine,
            style: theme.textTheme.bodyLarge?.copyWith(color: tk.textMuted),
            maxLines: 1,
            overflow: .ellipsis,
          ),
          if (onNow && runTime != null && runTime > Duration.zero) ...[
            const SizedBox(height: 8),
            _progress(context, entry, runTime),
          ],
          if (detail != null && detail.isNotEmpty) ...[
            const SizedBox(height: 8),
            Flexible(child: _overviewText(context, detail)),
          ],
        ],
      ),
    );
  }

  /// Up to three lines of the overview, but only as many whole lines as the
  /// panel has room for, so a short TV panel ends on "..." rather than a
  /// line cut through the middle.
  Widget _overviewText(BuildContext context, String overview) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: 'Ag', style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final lineHeight = painter.height;
        painter.dispose();
        final lines = math.min(3, (constraints.maxHeight / lineHeight).floor());
        if (lines < 1) return const SizedBox.shrink();
        return Text(overview, style: style, maxLines: lines, overflow: .ellipsis);
      },
    );
  }

  Widget _titleText(ThemeData theme, OldSchoolEntry? entry, OldSchoolChannel channel) => Text(
    entry == null ? channel.name : _entryTitle(entry),
    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: .w800),
    maxLines: 1,
    overflow: .ellipsis,
  );

  Widget _progress(BuildContext context, OldSchoolEntry entry, Duration runTime) {
    final theme = Theme.of(context);
    final tk = tokens(context);
    final done = _c.serverNow.difference(entry.start);
    final fraction = (done.inSeconds / runTime.inSeconds).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 160,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 4,
              backgroundColor: tk.text.withValues(alpha: 0.2),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          t.oldSchool.minutesOf(done: '${math.min(done.inMinutes, runTime.inMinutes)}', total: '${runTime.inMinutes}'),
          style: theme.textTheme.bodySmall?.copyWith(color: tk.textMuted),
        ),
      ],
    );
  }

  Widget _buildWindow(BuildContext context) {
    final theme = Theme.of(context);
    final tk = tokens(context);
    final focused = _zone == _Zone.window && _focusNode.hasFocus;
    if (!widget.videoActive) {
      return ColoredBox(
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: .min,
              children: [
                const AppIcon(Symbols.live_tv_rounded, color: Colors.white54, size: 36),
                const SizedBox(height: 8),
                Text(
                  t.oldSchool.pickOnNow,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      );
    }
    // Nothing drawn over the picture (Adrian, 2026-10-11): no badge, arrows
    // or caption. A 2px line on the left and bottom, inside the box, in the
    // grey of the grid's on-now cells; a tap anywhere enlarges it.
    final edge = BorderSide(color: Color.alphaBlend(tk.text.withValues(alpha: 0.1), tk.surface), width: 2);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onEnlarge,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: focused
              ? Border.all(color: theme.colorScheme.primary, width: 3)
              : (_layout.isPortraitPhone ? null : Border(left: edge, bottom: edge)),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget _buildExit(BuildContext context) {
    final theme = Theme.of(context);
    final focused = _zone == _Zone.exit && _focusNode.hasFocus;
    final button = Material(
      color: focused ? theme.colorScheme.primary : Colors.black.withValues(alpha: 0.55),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        canRequestFocus: false,
        onTap: widget.onExit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
          child: Row(
            mainAxisSize: .min,
            children: [
              AppIcon(
                Symbols.chevron_left_rounded,
                size: 20,
                color: focused ? theme.colorScheme.onPrimary : Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                t.oldSchool.exit,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: focused ? theme.colorScheme.onPrimary : Colors.white,
                  fontWeight: .w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final padding = MediaQuery.paddingOf(context);
    return _layout.isPortraitPhone
        ? Positioned(top: padding.top + 12, right: 12, child: button)
        : Positioned(top: 16 + padding.top, left: 16 + padding.left, child: button);
  }

  Widget _buildGrid(BuildContext context) {
    final theme = Theme.of(context);
    final layout = _layout;
    if (!_c.hasLoaded) {
      if (_c.error != null) {
        return Center(
          child: Column(
            mainAxisSize: .min,
            children: [
              Text(t.oldSchool.loadFailed, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              FilledButton(autofocus: true, onPressed: () => unawaited(_c.load()), child: Text(t.common.retry)),
            ],
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    if (_c.channels.isEmpty) {
      return Center(
        child: Text(t.oldSchool.noChannels, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
      );
    }
    final now = _c.serverNow;
    final nowX = _xFor(now);
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        final minutes = -details.delta.dx / _pixelsPerMinute;
        setState(() => _setViewStart(_start.add(Duration(seconds: (minutes * 60).round()))));
      },
      child: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: layout.timeHeaderHeight, child: _buildTimeHeader(context)),
              Expanded(
                child: ListView.builder(
                  controller: _rows,
                  padding: const EdgeInsets.only(bottom: 16),
                  itemExtent: layout.rowHeight,
                  itemCount: _c.channels.length,
                  itemBuilder: (context, index) => _buildRow(context, index),
                ),
              ),
            ],
          ),
          // What has already aired since the half hour is shaded; the
          // remote no longer stops there.
          if (nowX > 6)
            Positioned(
              left: layout.channelColumnWidth + 6,
              width: math.min(nowX, _blocksWidth) - 6,
              top: layout.timeHeaderHeight,
              bottom: 0,
              child: IgnorePointer(child: ColoredBox(color: tokens(context).bg.withValues(alpha: 0.55))),
            ),
          if (nowX >= 0 && nowX <= _blocksWidth)
            Positioned(
              left: layout.channelColumnWidth + nowX - 1,
              top: layout.timeHeaderHeight - 6,
              bottom: 0,
              child: IgnorePointer(
                child: Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      transform: Matrix4.translationValues(-4, 0, 0),
                      decoration: const BoxDecoration(color: Color(0xFFE53935), shape: BoxShape.circle),
                    ),
                    Expanded(child: Container(width: 2, color: const Color(0xFFE53935))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeHeader(BuildContext context) {
    final theme = Theme.of(context);
    final tk = tokens(context);
    final layout = _layout;
    final is24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final startLocal = _start.toLocal();
    final today = DateUtils.isSameDay(startLocal, DateTime.now());
    // "Today · Sun 11 Oct" like the web guide; the narrow phone column keeps
    // just the day.
    final date = DateFormat('EEE d MMM').format(startLocal);
    final dayLabel = today
        ? (layout.isPortraitPhone ? t.oldSchool.today : '${t.oldSchool.today} · $date')
        : (layout.isPortraitPhone ? DateFormat('EEE d').format(startLocal) : date);
    final slots = <Widget>[];
    for (var slot = _start; slot.isBefore(_viewEnd); slot = slot.add(const Duration(minutes: 30))) {
      slots.add(
        Positioned(
          left: _xFor(slot) + 4,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              formatClockTime(slot.toLocal(), is24Hour: is24),
              style: theme.textTheme.bodyMedium?.copyWith(color: tk.textMuted),
            ),
          ),
        ),
      );
    }
    return Row(
      children: [
        SizedBox(
          width: layout.channelColumnWidth,
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                dayLabel,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: .w800),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
          ),
        ),
        Expanded(
          child: ClipRect(child: Stack(children: slots)),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, int index) {
    final channel = _c.channels[index];
    final layout = _layout;
    final start = _start;
    final end = _viewEnd;
    final selectedRow = _zone == _Zone.grid && index == _row && _focusNode.hasFocus;
    final programmes = _c
        .guideEntriesFor(channel.id)
        .where((p) => p.end.isAfter(start) && p.start.isBefore(end))
        .toList(growable: false);
    final isTuned = widget.videoActive && channel.id == _c.tunedChannelId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, right: 6),
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          SizedBox(
            width: layout.channelColumnWidth,
            child: _ChannelCell(
              controller: _c,
              channel: channel,
              compact: layout.isPortraitPhone,
              tuned: isTuned,
              focused: _zone == _Zone.channel && index == _row && _focusNode.hasFocus,
              onTap: () => widget.onTune(channel),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRect(
              child: Stack(
                // The focused block goes last so a thin one, widened to be
                // seen, sits over its neighbours.
                children: [
                  for (final p in programmes)
                    if (!(selectedRow && _isFocused(p))) _buildBlock(context, channel, p, index: index, focused: false),
                  for (final p in programmes)
                    if (selectedRow && _isFocused(p)) _buildBlock(context, channel, p, index: index, focused: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The narrowest a focused block is drawn.
  static const double _minFocusedWidth = 96;

  bool _isFocused(OldSchoolEntry p) {
    final focused = _focused;
    return focused != null && p.start == focused.start && p.itemId == focused.itemId;
  }

  Widget _buildBlock(
    BuildContext context,
    OldSchoolChannel channel,
    OldSchoolEntry p, {
    required int index,
    required bool focused,
  }) {
    final theme = Theme.of(context);
    final tk = tokens(context);
    var left = math.max(0.0, _xFor(p.start));
    final right = math.min(_blocksWidth, _xFor(p.end));
    var width = right - left - 6;
    // A block of a minute or two is a sliver; picked, it widens so the
    // highlight shows (Adrian, 2026-10-13), kept inside the row.
    if (focused && width < _minFocusedWidth) {
      width = math.min(_minFocusedWidth, _blocksWidth);
      left = math.min(left, _blocksWidth - width);
    }
    if (width <= 4) return const SizedBox.shrink();
    final continues = p.start.isBefore(_start);
    final onNow = p.isOnAt(_c.serverNow);
    final fill = focused
        ? theme.colorScheme.primary
        : onNow
        ? Color.alphaBlend(tk.text.withValues(alpha: 0.1), tk.surface)
        : tk.surface;
    final fg = focused ? theme.colorScheme.onPrimary : tk.text;
    final muted = focused ? theme.colorScheme.onPrimary.withValues(alpha: 0.75) : tk.textMuted;
    final radius = BorderRadius.circular(tk.radiusSm);
    // Intermissions are faded like the web's break cells (opacity 0.6); a
    // music block is solid like a programme. The focused cell stays solid so
    // the remote's place is clear.
    final faded = p.kind == OldSchoolEntryKind.intermission && !focused;
    return Positioned(
      left: left,
      width: width,
      top: 0,
      bottom: 0,
      child: Opacity(
        opacity: faded ? 0.6 : 1,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(borderRadius: radius),
          child: InkWell(
            borderRadius: radius,
            canRequestFocus: false,
            onTap: () {
              setState(() {
                _zone = _Zone.grid;
                _row = index;
                _focused = p;
              });
              _focusNode.requestFocus();
              _activate(channel, p);
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(continues ? 6 : 12, 4, 8, 4),
              child: Row(
                children: [
                  if (continues)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Text('‹', style: TextStyle(color: muted)),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .center,
                      children: [
                        Text(
                          _entryTitle(p),
                          style: theme.textTheme.bodyMedium?.copyWith(color: fg, fontWeight: .w700),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
                        if (_entrySubtitle(p).isNotEmpty)
                          Text(
                            _entrySubtitle(p),
                            style: theme.textTheme.labelSmall?.copyWith(color: muted),
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (_reminders.reminderFor(channel.id, p) != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: AppIcon(Symbols.notifications_active_rounded, fill: 1, size: 16, color: muted),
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

/// A channel's cell in the guide's left column: logo, number and name (two
/// lines on phones, "..." only past that).
class _ChannelCell extends StatelessWidget {
  final OldSchoolController controller;
  final OldSchoolChannel channel;
  final bool compact;
  final bool tuned;

  /// The remote's place is on this cell: filled like a focused block.
  final bool focused;
  final VoidCallback onTap;

  const _ChannelCell({
    required this.controller,
    required this.channel,
    required this.compact,
    required this.tuned,
    required this.focused,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tk = tokens(context);
    final radius = BorderRadius.circular(tk.radiusSm);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    const logoWidth = 56.0;
    final logo = channel.logoTag == null
        ? null
        : Image(
            image: CachedNetworkImageProvider(
              controller.client.oldSchoolLogoUrl(channel, width: (logoWidth * dpr).round()),
              cacheManager: MediaImageCacheManager.instance,
            ),
            width: logoWidth,
            height: 32,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox(width: logoWidth, height: 32),
          );
    final number = Text(
      '${channel.number}',
      style: (compact ? theme.textTheme.titleLarge : theme.textTheme.titleMedium)?.copyWith(
        fontWeight: .w800,
        color: focused ? theme.colorScheme.onPrimary.withValues(alpha: 0.75) : tk.textMuted,
      ),
    );
    final name = Text(
      channel.name,
      style: (compact ? theme.textTheme.labelMedium : theme.textTheme.bodyMedium)?.copyWith(
        fontWeight: .w700,
        color: focused ? theme.colorScheme.onPrimary : null,
      ),
      maxLines: 2,
      overflow: .ellipsis,
      textAlign: compact ? TextAlign.center : TextAlign.start,
    );
    return Material(
      color: focused ? theme.colorScheme.primary : tk.surface.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: tuned ? const BorderSide(color: Color(0xFFF5B400), width: 2) : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: radius,
        canRequestFocus: false,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: compact
              ? Column(
                  mainAxisAlignment: .center,
                  children: [
                    if (logo != null) SizedBox(height: 22, child: logo) else number,
                    Flexible(child: name),
                  ],
                )
              : Row(
                  children: [
                    if (logo != null) ...[logo, const SizedBox(width: 6)],
                    number,
                    const SizedBox(width: 8),
                    Expanded(child: name),
                  ],
                ),
        ),
      ),
    );
  }
}
