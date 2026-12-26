import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../focus/dpad_navigator.dart';
import '../../focus/key_event_utils.dart';
import '../../i18n/strings.g.dart';
import '../../services/calibration/calibration_math.dart';
import '../../services/calibration/calibration_remote.dart';
import 'calibration_widgets.dart';

/// The Sony VPL-XW5000ES menu paths the checklist names, from Sony's own Help
/// Guide (helpguide.sony.net/vpl/xw5000). Menu names are the projector's own
/// words, so they are not translated.
abstract final class SonyMenuPaths {
  static const calibPreset = 'Picture › Calib. Preset';
  static const dynamicControl = 'Picture › Cinema Black Pro › Laser Light Setting › Dynamic Control › Off';
  static const enhancers =
      'Picture › Cinema Black Pro › Dynamic HDR Enhancer › Off; Picture › Motionflow › Off; '
      'Picture › Reality Creation › Off; Picture › Expert Setting › NR › Off; '
      'Picture › Expert Setting › Smooth Gradation › Off';
  static const colourTemp = 'Picture › Color Temp. › D65';
  static const colourSpace = 'Picture › Expert Setting › Color Space; Picture › Expert Setting › Gamma Correction';
}

/// The items of the checklist, in order.
enum CalibrationChecklistItem {
  meter,
  tripod,
  warm,
  preset,
  dynamicControl,
  enhancers,
  colourTemp,
  colourSpace,
  dark,
  hdr,
}

/// The calibration's first page (auto-calibration.md Amendment 1): what to set
/// on the meter, the projector and in the room before measuring. OK ticks an
/// item; Continue moves on whatever is ticked. Once finished, later runs open
/// with every item ticked and Continue focused.
class CalibrationChecklist extends StatefulWidget {
  const CalibrationChecklist({
    super.key,
    required this.meterStatus,
    required this.meterFound,
    required this.checkingMeter,
    required this.onCheckMeter,
    required this.primaries,
    required this.gamma,
    required this.hdrOutput,
    required this.doneBefore,
    required this.onContinue,
    required this.onCancel,
    this.projectorStatus,
    this.homeAssistantConnected = false,
    this.projectorMode,
    this.projectorOff = false,
    this.extraActions = const [],
    this.projectorOnFor,
  });

  /// How long the projector has been on, from Home Assistant (ha-plezy
  /// PLAN_PLZ_04 `poweredOnAt`); null when unknown. 30 minutes or more ticks
  /// "Projector on for at least 30 minutes" by itself.
  final Duration? projectorOnFor;

  /// The warm-up the Sony needs before readings hold still.
  static const warmUp = Duration(minutes: 30);

  /// More buttons after Cancel: Clear calibration (PLAN_SHA_109 Amendment 1,
  /// on this first page so a calibration can be cleared without the steps).
  final List<Widget> extraActions;

  /// Home Assistant says the projector is off (PLAN_SHA_105).
  final bool projectorOff;

  /// A paired remote is connected: Home Assistant will turn laser dimming off
  /// when Continue is pressed (Amendment 9a, in PLAN_SHA_105).
  final bool homeAssistantConnected;

  /// The picture mode Home Assistant reports, shown under "Pick the picture
  /// mode" (PLAN_SHA_105); null when unknown.
  final String? projectorMode;

  /// What Home Assistant says about laser dimming (Amendment 9); defaults to
  /// [CalibrationRemote.instance]'s.
  final ValueListenable<CalibrationProjectorStatus>? projectorStatus;

  /// One line about the meter: found (its name), not found, or what Check
  /// again will do first.
  final String meterStatus;
  final bool meterFound;
  final bool checkingMeter;
  final VoidCallback onCheckMeter;

  /// The target last used, so the colour space item names the Sony values.
  final CalibrationPrimaries primaries;
  final CalibrationGamma gamma;

  /// Plezy's HDR output setting (Settings > Video playback).
  final bool hdrOutput;

  final bool doneBefore;
  final VoidCallback onContinue;
  final VoidCallback onCancel;

  /// The Sony's Gamma Correction value for a target gamma: it has 2.2 and 2.4,
  /// and no BT.1886, whose nearest is 2.4.
  static String sonyGamma(CalibrationGamma gamma) => gamma == CalibrationGamma.gamma22 ? '2.2' : '2.4';

  static String sonyColourSpace(CalibrationPrimaries primaries) =>
      primaries == CalibrationPrimaries.bt2020 ? 'BT.2020' : 'BT.709';

  @override
  State<CalibrationChecklist> createState() => CalibrationChecklistState();
}

@visibleForTesting
class CalibrationChecklistState extends State<CalibrationChecklist> {
  late final Set<CalibrationChecklistItem> _ticked = widget.doneBefore
      ? {...CalibrationChecklistItem.values}
      : {if (widget.meterFound) CalibrationChecklistItem.meter};

  @visibleForTesting
  Set<CalibrationChecklistItem> get ticked => _ticked;

  late ValueListenable<CalibrationProjectorStatus> _projector =
      widget.projectorStatus ?? CalibrationRemote.instance.status;

  @override
  void initState() {
    super.initState();
    _projector.addListener(_onProjector);
    _applyProjector(_projector.value);
    _applyWarm();
  }

  /// Home Assistant's on-time ticks the warm-up item once it reaches 30 minutes,
  /// and unticks it when it says the projector came on more recently.
  void _applyWarm() {
    final on = widget.projectorOnFor;
    if (on == null) return;
    if (on >= CalibrationChecklist.warmUp) {
      _ticked.add(CalibrationChecklistItem.warm);
    } else {
      _ticked.remove(CalibrationChecklistItem.warm);
    }
  }

  @override
  void dispose() {
    _projector.removeListener(_onProjector);
    super.dispose();
  }

  void _onProjector() {
    if (mounted) setState(() => _applyProjector(_projector.value));
  }

  /// Home Assistant's answer ticks "Laser dimming off" by itself, and unticks
  /// it when it says dimming is still on. No answer leaves the tick to OK.
  void _applyProjector(CalibrationProjectorStatus status) {
    switch (status.kind) {
      case CalibrationProjectorKind.off:
        _ticked.add(CalibrationChecklistItem.dynamicControl);
      case CalibrationProjectorKind.notOff:
        _ticked.remove(CalibrationChecklistItem.dynamicControl);
      case CalibrationProjectorKind.notConnected:
      case CalibrationProjectorKind.waiting:
      case CalibrationProjectorKind.noAnswer:
        break;
    }
  }

  /// The status line under "Laser dimming off", or null when no remote is
  /// connected (the item is a manual tick, as before).
  (String, bool)? _projectorLine(CalibrationProjectorStatus status) {
    final c = t.calibration.checklist;
    return switch (status.kind) {
      // Before Continue nothing has been asked yet (Amendment 9a).
      CalibrationProjectorKind.notConnected => widget.homeAssistantConnected ? (c.dynamicHaOnContinue, false) : null,
      CalibrationProjectorKind.waiting => (c.dynamicHaWaiting, false),
      CalibrationProjectorKind.off => (c.dynamicHaOff, false),
      CalibrationProjectorKind.notOff => (c.dynamicHaNotOff(value: status.dynamicControl ?? '?'), true),
      CalibrationProjectorKind.noAnswer => (c.dynamicHaNoAnswer, true),
    };
  }

  @override
  void didUpdateWidget(CalibrationChecklist oldWidget) {
    super.didUpdateWidget(oldWidget);
    final projector = widget.projectorStatus ?? CalibrationRemote.instance.status;
    if (!identical(projector, _projector)) {
      _projector.removeListener(_onProjector);
      _projector = projector..addListener(_onProjector);
      _applyProjector(projector.value);
    }
    // A meter that turns up after Check again ticks its own item.
    if (widget.meterFound && !oldWidget.meterFound) {
      setState(() => _ticked.add(CalibrationChecklistItem.meter));
    }
    if (oldWidget.projectorOnFor != widget.projectorOnFor) _applyWarm();
  }

  void _toggle(CalibrationChecklistItem item) {
    setState(() {
      if (!_ticked.remove(item)) _ticked.add(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = t.calibration.checklist;
    final projectorLine = _projectorLine(_projector.value);
    String sony(String path) => c.sonyMenu(path: path);
    Widget item(
      CalibrationChecklistItem key,
      String title,
      String why, {
      String? path,
      String? status,
      bool statusWarn = false,
      Widget? action,
      bool autofocus = false,
    }) => _ChecklistRow(
      autofocus: autofocus,
      key: ValueKey('calibration-checklist-${key.name}'),
      title: title,
      why: why,
      path: path,
      status: status,
      statusWarn: statusWarn,
      ticked: _ticked.contains(key),
      onToggle: () => _toggle(key),
      action: action,
    );

    // The list scrolls; the count and the buttons stay in a bar at the foot,
    // so Continue is always on screen.
    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(80, 64, 80, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.calibration.beforeYouStart,
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600, color: calText),
                  ),
                  const SizedBox(height: 8),
                  Text(c.subtitle, style: const TextStyle(fontSize: 20, color: calDim)),
                  const SizedBox(height: 20),
                  _Heading(t.calibration.meter),
                  item(
                    CalibrationChecklistItem.meter,
                    c.meterTitle,
                    c.meterWhy,
                    status: widget.meterStatus,
                    statusWarn: !widget.meterFound,
                    autofocus: !widget.doneBefore,
                    action: CalibrationButton(
                      label: widget.checkingMeter ? t.calibration.meterSearching : c.checkAgain,
                      onPressed: widget.checkingMeter ? null : widget.onCheckMeter,
                    ),
                  ),
                  item(CalibrationChecklistItem.tripod, t.calibration.tipTripod, c.tripodWhy),
                  _Heading(c.groupProjector),
                  item(
                    CalibrationChecklistItem.warm,
                    t.calibration.tipWarm,
                    c.warmWhy,
                    status: switch (widget.projectorOnFor) {
                      final on? => c.projectorOnFor(minutes: on.inMinutes),
                      null => null,
                    },
                    statusWarn: (widget.projectorOnFor ?? CalibrationChecklist.warmUp) < CalibrationChecklist.warmUp,
                  ),
                  item(
                    CalibrationChecklistItem.preset,
                    c.presetTitle,
                    c.presetWhy,
                    path: sony(SonyMenuPaths.calibPreset),
                    status: widget.projectorOff
                        ? t.calibration.modes.projectorOff
                        : switch (widget.projectorMode) {
                            final mode? => t.calibration.modes.projectorSays(mode: mode),
                            null => null,
                          },
                    statusWarn: widget.projectorOff,
                  ),
                  item(
                    CalibrationChecklistItem.dynamicControl,
                    c.dynamicTitle,
                    c.dynamicWhy,
                    path: sony(SonyMenuPaths.dynamicControl),
                    status: projectorLine?.$1,
                    statusWarn: projectorLine?.$2 ?? false,
                  ),
                  item(
                    CalibrationChecklistItem.enhancers,
                    c.enhancersTitle,
                    c.enhancersWhy,
                    path: sony(SonyMenuPaths.enhancers),
                  ),
                  item(
                    CalibrationChecklistItem.colourTemp,
                    c.colourTempTitle,
                    c.colourTempWhy,
                    path: sony(SonyMenuPaths.colourTemp),
                  ),
                  item(
                    CalibrationChecklistItem.colourSpace,
                    c.spaceTitle(
                      space: CalibrationChecklist.sonyColourSpace(widget.primaries),
                      gamma: CalibrationChecklist.sonyGamma(widget.gamma),
                    ),
                    c.spaceWhy,
                    path: sony(SonyMenuPaths.colourSpace),
                  ),
                  _Heading(c.groupRoom),
                  item(CalibrationChecklistItem.dark, t.calibration.tipDark, c.darkWhy),
                  item(
                    CalibrationChecklistItem.hdr,
                    c.hdrTitle(state: widget.hdrOutput ? c.hdrOn : c.hdrOff),
                    c.hdrWhy,
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(80, 16, 80, 28),
            decoration: const BoxDecoration(
              color: calPanel,
              border: Border(top: BorderSide(color: calLine)),
            ),
            child: Row(
              children: [
                CalibrationButton(autofocus: widget.doneBefore, label: c.continueAction, onPressed: widget.onContinue),
                const SizedBox(width: 12),
                CalibrationButton(label: t.calibration.cancel, onPressed: widget.onCancel),
                for (final action in widget.extraActions) ...[const SizedBox(width: 12), action],
                const SizedBox(width: 28),
                Text(
                  c.ticked(done: _ticked.length, count: CalibrationChecklistItem.values.length),
                  style: const TextStyle(fontSize: 18, color: calDim),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 6),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(fontSize: 15, letterSpacing: 1.2, color: calDim, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// One checklist item: a box OK ticks, the title, why it matters, and the
/// Sony menu path or a status line.
class _ChecklistRow extends StatefulWidget {
  const _ChecklistRow({
    super.key,
    required this.title,
    required this.why,
    required this.ticked,
    required this.onToggle,
    this.path,
    this.status,
    this.statusWarn = false,
    this.action,
    this.autofocus = false,
  });

  final String title;
  final String why;
  final bool ticked;
  final VoidCallback onToggle;
  final String? path;
  final String? status;
  final bool statusWarn;
  final Widget? action;
  final bool autofocus;

  @override
  State<_ChecklistRow> createState() => _ChecklistRowState();
}

class _ChecklistRowState extends State<_ChecklistRow> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event.logicalKey.isSelectKey) return handleOneShotSelect(event, widget.onToggle);
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final row = Focus(
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onToggle,
        child: Container(
          padding: EdgeInsets.fromLTRB(_focused ? 16 : 0, 12, 12, 12),
          decoration: BoxDecoration(
            color: _focused ? const Color(0x1FFFFFFF) : null,
            border: Border(
              left: BorderSide(color: _focused ? Colors.white : Colors.transparent, width: 4),
              bottom: const BorderSide(color: calLine),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                margin: const EdgeInsets.only(right: 16, top: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.ticked ? calGood : null,
                  border: Border.all(color: widget.ticked ? calGood : calDim, width: 2),
                ),
                child: widget.ticked
                    ? const Text(
                        '✓',
                        style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.w700),
                      )
                    : null,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: TextStyle(fontSize: 21, color: _focused ? Colors.white : calText)),
                    const SizedBox(height: 4),
                    Text(widget.why, style: const TextStyle(fontSize: 17, color: calDim, height: 1.35)),
                    if (widget.path case final path?) ...[
                      const SizedBox(height: 4),
                      Text(path, style: const TextStyle(fontSize: 16, color: calAmber, height: 1.35)),
                    ],
                    if (widget.status case final status?) ...[
                      const SizedBox(height: 4),
                      Text(status, style: TextStyle(fontSize: 17, color: widget.statusWarn ? calAmber : calGood)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final action = widget.action;
    if (action == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row,
        Padding(padding: const EdgeInsets.only(left: 44, top: 10, bottom: 6), child: action),
      ],
    );
  }
}
