import 'package:flutter/material.dart';

import '../../focus/dpad_navigator.dart';
import '../../focus/key_event_utils.dart';
import '../../i18n/strings.g.dart';
import '../../services/calibration/calibration_math.dart';
import '../../services/projector/projector_link.dart';
import 'calibration_checklist_checks.dart';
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
/// on the meter, the projector and in the room before measuring.
///
/// Continue works only once every item is green (Amendment 15). Every run
/// starts unticked: OK ticks the items only a person can check; the meter is
/// green only while one is found; items Home Assistant can see are set from
/// the live projector state and can't be ticked by hand while it reports a
/// value. Laser dimming and the enhancers are green when Home Assistant
/// handles them, since it turns them off for the run and back on afterwards
/// (Amendment 15 change).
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
    this.homeAssistantConnected = false,
    this.projectorState,
    this.projectorMode,
    this.projectorOff = false,
    this.extraActions = const [],
    this.projectorOnFor,
    this.manualTicks,
  });

  /// How long the projector has been on, from Home Assistant (ha-plezy
  /// PLAN_PLZ_04 `poweredOnAt`); null when unknown. 30 minutes or more turns
  /// "Projector on for at least 30 minutes" green.
  final Duration? projectorOnFor;

  /// The warm-up the Sony needs before readings hold still.
  static const warmUp = Duration(minutes: 30);

  /// More buttons after Cancel: Clear calibration (PLAN_SHA_109 Amendment 1,
  /// on this first page so a calibration can be cleared without the steps).
  final List<Widget> extraActions;

  /// Home Assistant's live projector state (companion type 46), or null when
  /// no Home Assistant reports one. Its fields set the items it can see.
  final ProjectorState? projectorState;

  /// The last-known projector is off (PLAN_SHA_105), shown under the picture
  /// mode item even when Home Assistant has gone away.
  final bool projectorOff;

  /// A paired remote is connected: Home Assistant turns laser dimming off when
  /// Continue is pressed (Amendment 9a, in PLAN_SHA_105) and back afterwards.
  final bool homeAssistantConnected;

  /// The picture mode last reported, shown under "Pick the picture mode"
  /// (PLAN_SHA_105); null when unknown.
  final String? projectorMode;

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

  /// The checklist was finished before: Continue takes the focus once every
  /// item is green. It never ticks anything (Amendment 15).
  final bool doneBefore;
  final VoidCallback onContinue;
  final VoidCallback onCancel;

  /// The items ticked by hand, kept by the screen so Back from set-up doesn't
  /// lose them within one visit; a fresh set when null.
  final Set<CalibrationChecklistItem>? manualTicks;

  /// The Sony's Gamma Correction value for a target gamma: it has 2.2 and 2.4,
  /// and no BT.1886, whose nearest is 2.4.
  static String sonyGamma(CalibrationGamma gamma) => gamma == CalibrationGamma.gamma22 ? '2.2' : '2.4';

  static String sonyColourSpace(CalibrationPrimaries primaries) =>
      primaries == CalibrationPrimaries.bt2020 ? 'BT.2020' : 'BT.709';

  @override
  State<CalibrationChecklist> createState() => CalibrationChecklistState();
}

/// One item's state: green or not, the line under it, and whether OK may
/// tick it ([locked] when the meter or Home Assistant decides).
@immutable
class _Check {
  const _Check({required this.green, this.status, this.warn = false, this.bad = false, this.locked = false});

  final bool green;
  final String? status;

  /// Not green yet, said in amber (searching, warming up).
  final bool warn;

  /// Home Assistant says it is wrong (red).
  final bool bad;
  final bool locked;
}

@visibleForTesting
class CalibrationChecklistState extends State<CalibrationChecklist> {
  late final Set<CalibrationChecklistItem> _manual = widget.manualTicks ?? <CalibrationChecklistItem>{};
  final FocusNode _continueFocus = FocusNode(debugLabel: 'calibration-checklist-continue');

  @override
  void dispose() {
    _continueFocus.dispose();
    super.dispose();
  }

  bool get _allGreen => CalibrationChecklistItem.values.every((item) => _check(item).green);

  /// The items that are green now.
  @visibleForTesting
  Set<CalibrationChecklistItem> get ticked => {
    for (final item in CalibrationChecklistItem.values)
      if (_check(item).green) item,
  };

  /// Whether OK can tick [item] now (false while the meter or Home Assistant
  /// decides it).
  @visibleForTesting
  bool canTick(CalibrationChecklistItem item) => !_check(item).locked;

  _Check _check(CalibrationChecklistItem item) {
    final c = t.calibration.checklist;
    final state = widget.projectorState;
    // Home Assistant is there but can't reach the projector: everything it
    // would check is red until the projector is on.
    final off = state != null && !state.connected;
    _Check manual({String? status, bool warn = false}) =>
        _Check(green: _manual.contains(item), status: status, warn: warn);
    _Check ha({required bool green, required String status}) =>
        _Check(green: green, status: status, bad: !green, locked: true);
    _Check projectorOff([String? status]) =>
        _Check(green: false, status: status ?? c.projectorOffItem, bad: true, locked: true);

    switch (item) {
      case CalibrationChecklistItem.meter:
        return _Check(green: widget.meterFound, status: widget.meterStatus, warn: !widget.meterFound, locked: true);
      case CalibrationChecklistItem.tripod:
      case CalibrationChecklistItem.dark:
      case CalibrationChecklistItem.hdr:
        return manual();
      case CalibrationChecklistItem.warm:
        if (off) return projectorOff();
        final on = widget.projectorOnFor;
        if (on == null) return manual();
        final warm = on >= CalibrationChecklist.warmUp;
        return _Check(
          green: warm,
          status: c.projectorOnFor(minutes: on.inMinutes),
          warn: !warm,
          locked: true,
        );
      case CalibrationChecklistItem.preset:
        if (off) return projectorOff(t.calibration.modes.projectorOff);
        if (state?.pictureMode case final mode?) {
          return ha(green: true, status: t.calibration.modes.projectorSays(mode: mode));
        }
        if (widget.projectorOff) return manual(status: t.calibration.modes.projectorOff, warn: true);
        return manual(
          status: widget.projectorMode == null ? null : t.calibration.modes.projectorSays(mode: widget.projectorMode!),
        );
      case CalibrationChecklistItem.dynamicControl:
        if (off) return projectorOff();
        if (!widget.homeAssistantConnected) return manual();
        final now = state?.dynamicControl;
        return ha(green: true, status: now == null ? c.haHandles : c.haHandlesNow(value: now));
      case CalibrationChecklistItem.enhancers:
        if (off) return projectorOff();
        final enhancers = state?.enhancers;
        if (enhancers == null) return manual();
        final on = ChecklistChecks.enhancersOn(enhancers);
        return ha(
          green: true,
          status: on.isEmpty ? c.enhancersHaHandles : c.enhancersHaHandlesNow(names: on.join(', ')),
        );
      case CalibrationChecklistItem.colourTemp:
        if (off) return projectorOff();
        final value = state?.colourTemperature;
        if (value == null) return manual();
        final ok = ChecklistChecks.colourTempOk(value);
        return ha(
          green: ok,
          status: ok ? c.haSays(value: value) : c.haSaysChange(value: value),
        );
      case CalibrationChecklistItem.colourSpace:
        if (off) return projectorOff();
        final space = state?.colourSpace;
        final gamma = state?.gamma;
        if (space == null && gamma == null) return manual();
        final spaceOk = space == null ? null : ChecklistChecks.colourSpaceOk(space, widget.primaries);
        final gammaOk = gamma == null
            ? null
            : ChecklistChecks.gammaOk(gamma, CalibrationChecklist.sonyGamma(widget.gamma));
        if (spaceOk == false || gammaOk == false) {
          return ha(
            green: false,
            status: c.spaceSaysChange(space: space ?? '?', gamma: gamma ?? '?'),
          );
        }
        final says = c.spaceSays(space: space ?? '?', gamma: gamma ?? '?');
        // Only one of the two sent and it matches: the other is still a tick.
        if (spaceOk == null || gammaOk == null) return manual(status: says);
        return ha(green: true, status: says);
    }
  }

  void _toggle(CalibrationChecklistItem item) {
    if (_check(item).locked) return;
    final wasGreen = _allGreen;
    setState(() {
      if (!_manual.remove(item)) _manual.add(item);
    });
    // The OK that turns the last item green moves the focus to Continue, so
    // one more OK carries on (on a TV the list would otherwise need scrolling).
    if (!wasGreen && _allGreen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _allGreen) _continueFocus.requestFocus();
      });
    }
  }

  String _shortName(CalibrationChecklistItem item) {
    final s = t.calibration.checklist.short;
    return switch (item) {
      CalibrationChecklistItem.meter => s.meter,
      CalibrationChecklistItem.tripod => s.tripod,
      CalibrationChecklistItem.warm => s.warm,
      CalibrationChecklistItem.preset => s.preset,
      CalibrationChecklistItem.dynamicControl => s.dynamicControl,
      CalibrationChecklistItem.enhancers => s.enhancers,
      CalibrationChecklistItem.colourTemp => s.colourTemp,
      CalibrationChecklistItem.colourSpace => s.colourSpace,
      CalibrationChecklistItem.dark => s.dark,
      CalibrationChecklistItem.hdr => s.hdr,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = t.calibration.checklist;
    final checks = {for (final item in CalibrationChecklistItem.values) item: _check(item)};
    final open = [
      for (final e in checks.entries)
        if (!e.value.green) e.key,
    ];
    final allGreen = open.isEmpty;
    // The focus starts on the first item that isn't green, so OK works on it
    // at once; with everything green, on Continue (once finished before) or
    // the top of the list. A disabled Continue never takes the focus.
    final CalibrationChecklistItem? focusItem = allGreen
        ? (widget.doneBefore ? null : CalibrationChecklistItem.meter)
        : open.first;
    String sony(String path) => c.sonyMenu(path: path);
    Widget item(CalibrationChecklistItem key, String title, String why, {String? path, Widget? action}) {
      final check = checks[key]!;
      return _ChecklistRow(
        autofocus: key == focusItem,
        key: ValueKey('calibration-checklist-${key.name}'),
        title: title,
        why: why,
        path: path,
        status: check.status,
        statusWarn: check.warn,
        bad: check.bad,
        ticked: check.green,
        onToggle: () => _toggle(key),
        action: action,
      );
    }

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
                  Text(c.subtitleGreen, style: const TextStyle(fontSize: 20, color: calDim)),
                  const SizedBox(height: 20),
                  _Heading(t.calibration.meter),
                  item(
                    CalibrationChecklistItem.meter,
                    c.meterTitle,
                    c.meterWhy,
                    action: CalibrationButton(
                      label: widget.checkingMeter ? t.calibration.meterSearching : c.checkAgain,
                      onPressed: widget.checkingMeter ? null : widget.onCheckMeter,
                    ),
                  ),
                  item(CalibrationChecklistItem.tripod, t.calibration.tipTripod, c.tripodWhy),
                  _Heading(c.groupProjector),
                  item(CalibrationChecklistItem.warm, t.calibration.tipWarm, c.warmWhy),
                  item(
                    CalibrationChecklistItem.preset,
                    c.presetTitle,
                    c.presetWhy,
                    path: sony(SonyMenuPaths.calibPreset),
                  ),
                  item(
                    CalibrationChecklistItem.dynamicControl,
                    c.dynamicTitle,
                    c.dynamicWhy,
                    path: sony(SonyMenuPaths.dynamicControl),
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
                CalibrationButton(
                  key: const ValueKey('calibration-checklist-continue'),
                  focusNode: _continueFocus,
                  autofocus: allGreen && widget.doneBefore,
                  label: c.continueAction,
                  onPressed: allGreen ? widget.onContinue : null,
                ),
                const SizedBox(width: 12),
                CalibrationButton(label: t.calibration.cancel, onPressed: widget.onCancel),
                for (final action in widget.extraActions) ...[const SizedBox(width: 12), action],
                const SizedBox(width: 28),
                Expanded(
                  child: Text(
                    allGreen
                        ? c.allGreen
                        : '${c.ticked(done: checks.length - open.length, count: checks.length)}  ·  '
                              '${c.notGreen(items: open.map(_shortName).join(', '))}',
                    key: const ValueKey('calibration-checklist-summary'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 18, color: allGreen ? calGood : calDim),
                  ),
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
    this.bad = false,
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

  /// Home Assistant says this is wrong: a red box and line.
  final bool bad;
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
                  border: Border.all(
                    color: widget.ticked
                        ? calGood
                        : widget.bad
                        ? calBefore
                        : calDim,
                    width: 2,
                  ),
                ),
                child: widget.ticked
                    ? const Text(
                        '✓',
                        style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.w700),
                      )
                    : widget.bad
                    ? const Text(
                        '✕',
                        style: TextStyle(fontSize: 18, color: calBefore, fontWeight: FontWeight.w700),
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
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 17,
                          color: widget.bad
                              ? calBefore
                              : widget.statusWarn
                              ? calAmber
                              : calGood,
                        ),
                      ),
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
