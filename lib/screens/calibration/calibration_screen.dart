import 'dart:async';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../dev/agent_bridges.dart';
import '../../focus/dpad_navigator.dart';
import '../../i18n/strings.g.dart';
import '../../services/calibration/calibration_clear.dart';
import '../../services/calibration/calibration_colour_map.dart';
import '../../services/calibration/calibration_math.dart';
import '../../services/calibration/calibration_meter.dart';
import '../../services/calibration/calibration_patches.dart';
import '../../services/calibration/calibration_remote.dart';
import '../../services/calibration/calibration_report.dart';
import '../../services/calibration/calibration_run.dart';
import '../../services/calibration/calibration_migration.dart';
import '../../services/calibration/calibration_store.dart';
import '../../services/projector/projector_link.dart';
import '../../services/settings_service.dart';
import '../../utils/app_logger.dart';
import '../../utils/dialogs.dart';
import '../../utils/snackbar_helper.dart';
import 'calibration_checklist.dart';
import 'calibration_checklist_checks.dart';
import 'calibration_environment.dart';
import 'calibration_widgets.dart';
import '../../widgets/screensaver/idle_screensaver_inhibit.dart';

enum _Stage { checklist, setup, running, result, summary }

/// Which picture modes a run covers (PLAN_SHA_105).
enum _ModeChoice { thisMode, all, picked }

/// One picture mode's outcome in a several-mode run (PLAN_SHA_105 Stage 3).
class _ModeResult {
  _ModeResult({
    required this.mode,
    this.error,
    this.model,
    this.lutPath,
    this.target = const CalibrationTarget(),
    this.before,
    this.after,
    this.readings = const {},
    this.warnings = const [],
    this.reportPath,
    this.meterName = '',
    this.settleNote,
  });

  final String mode;
  final String? error;
  final DisplayModel? model;
  final String? lutPath;
  final CalibrationTarget target;
  final CalibrationReport? before;
  final CalibrationReport? after;
  final Map<String, Xyz> readings;
  final List<CalibrationWarning> warnings;
  final String? reportPath;
  final String meterName;

  /// How long the projector took to settle after switching to this mode.
  final String? settleNote;
  bool used = false;

  bool get measured => error == null && model != null && lutPath != null && before != null;
  bool get passed => measured && after != null && !warnings.any((w) => w.severe);
}

enum _Phase { install, aim, measure, verify }

/// Home Assistant didn't get the projector ready for measuring (Amendment 15
/// change); the message is shown as the run's stop reason.
class _ProjectorNotReady implements Exception {
  const _ProjectorNotReady(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Projector calibration (local/plans/auto-calibration.md, PLAN_SHA_95): set-up,
/// measuring and result, built to the unreviewed 2026-12-21 mock-up. Windows,
/// from the picture tuner's Calibrate button or Settings > Video playback.
///
/// Nothing is written to a preset until "Use this calibration" is pressed.
class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({
    super.key,
    this.environment,
    this.allowSimulated,
    this.remote,
    this.projector,
    this.modeSettle = const Duration(seconds: 60),
    this.freshStateWait = const Duration(seconds: 35),
  });

  final CalibrationEnvironment? environment;

  /// The projector's picture modes from Home Assistant (PLAN_SHA_105); tests
  /// inject one.
  final ProjectorLink? projector;

  /// The fallback wait after a picture-mode change, used only when the meter
  /// can't tell when the picture has settled (HAOS: the projector can't say).
  final Duration modeSettle;

  /// How long to wait after a mode change for Home Assistant's next push with
  /// fresh values (it refreshes the rest only on its next poll).
  final Duration freshStateWait;

  /// The calibration's talk with Home Assistant (Amendment 9); tests inject one.
  final CalibrationRemote? remote;

  /// Offer the simulated meter; null = only when "Save log to file" (the
  /// developer switch) is on.
  final bool? allowSimulated;

  static Route<void> route() => MaterialPageRoute(builder: (_) => const CalibrationScreen());

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> implements CalibrationAgentControl {
  late final CalibrationEnvironment _env = widget.environment ?? AppCalibrationEnvironment();
  late final CalibrationRemote _remote = widget.remote ?? CalibrationRemote.instance;
  late final ProjectorLink _realProjector = widget.projector ?? ProjectorLink.instance;

  /// Developer mode without Home Assistant: a pretend projector, used only
  /// with the simulated meter, so a several-mode run can be tried. It never
  /// touches the app's own projector state.
  ProjectorLink? _simProjector;

  ProjectorLink get _projector {
    final sim = _simProjector;
    return sim != null && _simulatedChosen ? sim : _realProjector;
  }

  // Picture modes (PLAN_SHA_105).
  _ModeChoice _modeChoice = _ModeChoice.thisMode;
  Set<String> _pickedModes = const {};

  /// The mode a run is measuring; a different one reported mid-run stops it.
  String? _expectedMode;
  bool _modeChangedByHand = false;
  bool _batchCancelled = false;
  String? _batchLabel;
  String? _batchStep;
  List<_ModeResult> _batchResults = const [];

  /// The picture mode a single run measured, kept so Use can check it is still
  /// the mode on (a change with the Sony remote reaches Home Assistant up to
  /// 30 s late).
  String? _runMode;

  /// The report line about settling after a mode change, for this mode's run.
  String? _settleNote;
  bool _settling = false;

  _Stage _stage = _Stage.checklist;

  /// The checklist items ticked by hand on this visit; each visit starts with
  /// none (auto-calibration.md Amendment 15).
  final Set<CalibrationChecklistItem> _checklistTicks = {};
  bool _checkingMeter = false;
  _Phase _phase = _Phase.measure;

  // Set-up choices.
  List<SpotreadPort> _meters = const [];
  bool _searching = false;
  int _meterIndex = 0;
  CalibrationPrimaries _primaries = CalibrationPrimaries.bt709;

  /// Black around the patch window instead of the constant-light grey: the
  /// default for a projector (auto-calibration.md Amendment 10).
  bool _blackSurround = false;

  /// Correct greys only (Amendment 11); the default for a projector.
  bool _greysOnly = false;

  /// What the correction on screen was built as, and whether it fell back to
  /// greys only because colours got worse (Amendment 11).
  _LutKind _lutKind = _LutKind.matrix;
  bool _fellBack = false;
  List<CalibrationPatch> _runPatches = const [];
  CalibrationGamma _gamma = CalibrationGamma.gamma24;
  PatchSet _set = PatchSet.quick;

  bool? _toolReady;
  double? _installProgress;
  String? _error;

  // Running.
  PatchStage? _patchStage;
  CalibrationRunner? _runner;
  CalibrationProgress? _progress;
  AimResult? _aim;

  // Result.
  DateTime? _started;
  Duration _runTime = Duration.zero;
  CalibrationTarget _target = const CalibrationTarget();
  DisplayModel? _model;
  String? _lutPath;
  CalibrationReport? _before;
  CalibrationReport? _after;
  int _patchCount = 0;
  String _meterName = '';
  SpotreadPort? _meterPort;
  Map<String, Xyz> _readings = const {};
  Map<String, Xyz> _afterReadings = const {};
  String? _reportPath;

  bool get _simulatedAllowed => widget.allowSimulated ?? SettingsService.instance.read(SettingsService.devLogToFile);

  /// Real meters, plus the simulated one at the end when allowed.
  List<String> get _meterChoices => [
    for (final m in _meters) m.name,
    if (_simulatedAllowed) t.calibration.meterSimulated,
  ];

  bool get _simulatedChosen => _simulatedAllowed && _meterIndex == _meterChoices.length - 1;

  @override
  void initState() {
    super.initState();
    // Developer actions drive the wizard through this (PLAN_SHA_113).
    CalibrationAgentBridge.current = this;
    final last = SettingsService.instance.read(SettingsService.lastCalibration);
    if (last != null) {
      final parts = last.target.split('|');
      _primaries = CalibrationPrimaries.tryParse(parts.first) ?? _primaries;
      if (parts.length > 1) _gamma = CalibrationGamma.tryParse(parts[1]) ?? _gamma;
    }
    // A BT.2020 screen (PLAN_SHA_110 Amendment 1): calibrate in BT.2020, or the
    // calibration would put films back to BT.709 colour. Projectors read the
    // patch on black (Amendment 10).
    final wide = SettingsService.instance.read(SettingsService.wideColorDisplay);
    if (wide) _primaries = CalibrationPrimaries.bt2020;
    _blackSurround = wide || _projector.known;
    // Home Assistant turns the projector's laser dimming off once Continue is
    // pressed (the picture mode is chosen by then: Amendment 9a, folded into
    // PLAN_SHA_105) and puts it back when this screen closes.
    unawaited(ensureCalibrationMigrated(SettingsService.instance));
    if (_simulatedAllowed && !_realProjector.known) {
      _simProjector = ProjectorLink(readLastMode: () => null, writeLastMode: (_) async {})
        ..simulate(const ['Reference', 'Cinema Film 1', 'Bright Cinema'], current: 'Bright Cinema');
      _simProjector!.state.addListener(_onProjectorChanged);
    }
    _realProjector.state.addListener(_onProjectorChanged);
    unawaited(_refreshTool());
  }

  /// A picture mode other than the one being measured stops the run: its
  /// readings would belong to neither mode (HAOS caution, 2026-12-23).
  void _onProjectorChanged() {
    final expected = _expectedMode;
    final now = _projector.state.value?.pictureMode;
    if (expected != null && now != null && now != expected && !_modeChangedByHand) {
      appLogger.w('Calibration: picture mode changed to $now while measuring $expected; stopping');
      _modeChangedByHand = true;
      _runner?.cancel();
    }
    if (mounted && (_stage == _Stage.setup || _stage == _Stage.checklist)) setState(() {});
  }

  @override
  void dispose() {
    if (identical(CalibrationAgentBridge.current, this)) CalibrationAgentBridge.current = null;
    _realProjector.state.removeListener(_onProjectorChanged);
    _simProjector?.state.removeListener(_onProjectorChanged);
    _remote.end();
    _runningFocus.dispose();
    _runner?.cancel();
    final stage = _patchStage;
    if (stage != null) unawaited(stage.close());
    super.dispose();
  }

  Future<void> _refreshTool() async {
    final ready = await _env.toolInstalled();
    if (!mounted) return;
    setState(() => _toolReady = ready);
    if (ready) await _findMeters();
  }

  Future<void> _findMeters() async {
    setState(() => _searching = true);
    List<SpotreadPort> meters;
    try {
      meters = await _env.findMeters();
    } catch (e) {
      appLogger.w('Calibration: meter search failed', error: e);
      meters = const [];
    }
    if (!mounted) return;
    setState(() {
      _meters = meters;
      _searching = false;
      _meterIndex = 0;
    });
  }

  /// The checklist's Check again: downloads ArgyllCMS first when it isn't
  /// there yet, then looks for meters.
  Future<void> _checkMeter() async {
    if (_checkingMeter) return;
    setState(() {
      _checkingMeter = true;
      _error = null;
    });
    try {
      if (_toolReady != true) {
        await _env.installTool((progress) {
          if (mounted) setState(() => _installProgress = progress);
        });
        if (!mounted) return;
        setState(() {
          _toolReady = true;
          _installProgress = null;
        });
      }
      await _findMeters();
    } catch (e) {
      appLogger.w('Calibration: meter check failed', error: e);
      if (mounted) setState(() => _error = t.calibration.stopped(error: e.toString()));
    } finally {
      if (mounted) {
        setState(() {
          _checkingMeter = false;
          _installProgress = null;
        });
      }
    }
  }

  bool get _meterFound => _meters.isNotEmpty || _simulatedAllowed;

  String get _meterStatus {
    final c = t.calibration.checklist;
    if (_error case final error?) return error;
    final progress = _installProgress;
    if (progress != null) return t.calibration.toolDownloading(percent: (progress * 100).round());
    if (_searching || _toolReady == null) return t.calibration.meterSearching;
    if (_meters.isNotEmpty) return c.meterFound(name: _meters.first.name);
    if (_simulatedAllowed) return c.meterFound(name: t.calibration.meterSimulated);
    if (_toolReady == false) return c.meterToolFirst(mb: ArgyllRelease.megabytes);
    return t.calibration.meterNone;
  }

  Future<void> _finishChecklist() async {
    await SettingsService.instance.write(SettingsService.calibrationChecklistDone, true);
    if (!mounted) return;
    // Amendment 9a: only now, with the picture mode chosen, ask Home Assistant
    // to turn laser dimming off.
    if (_remote.runId == null) _remote.begin();
    setState(() => _stage = _Stage.setup);
  }

  /// Back from set-up: the picture mode may change now, so Home Assistant puts
  /// dimming back until Continue is pressed again.
  void _backToChecklist() {
    _remote.end();
    setState(() => _stage = _Stage.checklist);
  }

  /// The mode to save a single run under: the projector's when Home Assistant
  /// reports it, else unnamed (applies only while no mode is known).
  String get _currentModeKey => _projector.known ? (_projector.pictureMode ?? unnamedPictureMode) : unnamedPictureMode;

  /// The modes this run covers, in the projector's order.
  List<String> get _modesToRun {
    final modes = _projector.pictureModes;
    final current = _projector.pictureMode;
    if (modes.isEmpty || !_projector.known) return const [];
    return switch (_modeChoice) {
      _ModeChoice.thisMode => [?current],
      _ModeChoice.all => modes,
      _ModeChoice.picked => [
        for (final m in modes)
          if (_pickedModes.contains(m)) m,
      ],
    };
  }

  /// True when the run must switch modes (several modes, or one other than now).
  bool get _isBatch {
    final modes = _modesToRun;
    return modes.length > 1 || (modes.length == 1 && modes.single != _projector.pictureMode);
  }

  Duration get _modeSettle => _simulatedChosen ? Duration.zero : widget.modeSettle;

  // ---- running ----

  Future<void> _start() async {
    if (_isBatch) return _runBatch(_modesToRun);
    final choices = _meterChoices;
    if (choices.isEmpty && _toolReady == true) {
      setState(() => _error = t.calibration.meterNone);
      return;
    }
    _resetRun();
    try {
      await _prepareMeter();
      if (!mounted) return;
      _expectedMode = _projector.known ? _projector.pictureMode : null;
      _runMode = _currentModeKey;
      _settleNote = null;
      _modeChangedByHand = false;
      await _measureOnce();
      if (!mounted) return;
      setState(() => _stage = _Stage.result);
      // Verify runs by default (Amendment 4): the result then shows what the
      // correction really does before "Use" is offered.
      await _verify();
    } on CalibrationCancelled {
      await _closeStage();
      if (mounted) {
        setState(() {
          _stage = _Stage.setup;
          if (_modeChangedByHand) _error = t.calibration.modes.changedByHand(mode: _expectedMode ?? '');
        });
      }
    } catch (e) {
      appLogger.w('Calibration stopped', error: e);
      await _closeStage();
      if (mounted) {
        setState(() {
          _stage = _Stage.setup;
          _installProgress = null;
          _error = t.calibration.stopped(error: e.toString());
        });
      }
    } finally {
      _expectedMode = null;
    }
  }

  void _resetRun() {
    setState(() {
      _error = null;
      _stage = _Stage.running;
      _progress = null;
      _aim = null;
      _before = null;
      _after = null;
      _afterReadings = const {};
      _batchLabel = null;
      _batchStep = null;
    });
  }

  /// Downloads ArgyllCMS when needed and picks the meter and target.
  Future<void> _prepareMeter() async {
    final simulated = _simulatedChosen;
    if (!simulated && _toolReady != true) {
      setState(() => _phase = _Phase.install);
      await _env.installTool((progress) {
        if (mounted) setState(() => _installProgress = progress);
      });
      if (!mounted) return;
      _toolReady = true;
      _installProgress = null;
      await _findMeters();
      if (!mounted) return;
      if (_meters.isEmpty) throw MeterException(t.calibration.meterNone);
    }
    final port = _simulatedChosen ? null : _meters[_meterIndex];
    _meterPort = port;
    _meterName = port?.name ?? t.calibration.meterSimulated;
    _target = CalibrationTarget(primaries: _primaries, gamma: _gamma);
  }

  /// Measures the patches, fits the display and writes the LUT (fields set,
  /// stage left to the caller). Throws on cancel or failure.
  Future<void> _measureOnce({bool settleFirst = false}) async {
    final port = _meterPort;
    final meter = port == null ? SimulatedMeter() : _env.meter(port);
    try {
      await _measureWith(meter, settleFirst: settleFirst);
    } finally {
      // Ends spotread's long-running session (Amendment 18) on success, error
      // or cancel, so the next pass can open the meter.
      await meter.close();
    }
  }

  Future<void> _measureWith(CalibrationMeter meter, {required bool settleFirst}) async {
    _started = DateTime.now();
    setState(() {
      _stage = _Stage.running;
      _phase = _Phase.aim;
      _progress = null;
      _aim = null;
      _after = null;
      _afterReadings = const {};
    });
    // Wait for Home Assistant's answer about laser dimming (at most 10 s)
    // and let the laser settle before the first reading (Amendment 9).
    _remote.update(CalibrationRemoteState.measuring);
    await _remote.readyToMeasure();
    if (!mounted) return;
    if (_modeChangedByHand || _batchCancelled && _batchLabel != null) throw const CalibrationCancelled();
    await _requireProjectorReady();
    if (!mounted) return;

    final stage = _simulatedChosen ? FlutterPatchStage() : await _env.openStage(_target, blackSurround: _blackSurround);
    if (!mounted) {
      await stage.close();
      return;
    }
    final runner = CalibrationRunner(
      meter: meter,
      display: stage,
      log: appLogger.d,
      settle: _blackSurround ? CalibrationRunner.projectorSettle : const Duration(milliseconds: 1200),
      singleReadGrid: true,
    );
    setState(() {
      _patchStage = stage;
      _runner = runner;
      _phase = _Phase.aim;
    });

    // After a picture-mode change the meter watches a white patch until the
    // picture stops moving (PLAN_SHA_105; the projector can't report it). A
    // fixed wait is only the fallback when the meter can't read.
    if (settleFirst) {
      final m = t.calibration.modes;
      // Said in the corner, never over the middle the meter reads.
      setState(() => _settling = true);
      try {
        final settle = await runner.waitUntilSteady(25);
        final seconds = settle.elapsed.inSeconds;
        _settleNote = settle.settled ? m.settled(seconds: seconds) : m.notSettled(seconds: seconds);
      } on CalibrationCancelled {
        rethrow;
      } catch (e) {
        appLogger.w('Calibration: settle check failed; waiting a fixed time', error: e);
        final wait = _modeSettle;
        await Future<void>.delayed(wait);
        _settleNote = m.settleFixed(seconds: wait.inSeconds);
      }
      if (!mounted) return;
      appLogger.i('Calibration: ${_expectedMode ?? ''} ${_settleNote ?? ''}');
      setState(() => _settling = false);
    }

    final aim = await runner.aimCheck();
    if (!mounted) return;
    setState(() {
      _aim = aim;
      _phase = _Phase.measure;
    });

    final window = aim.windowPercent.toDouble();
    void onProgress(CalibrationProgress progress) {
      if (mounted) setState(() => _progress = progress);
    }

    // The fine colour map reads the primaries' ramps first and picks its
    // grid levels from them (auto-calibration.md Amendment 18); the other
    // sets read everything in one go.
    var patches = _set.firstPatches;
    var readings = await runner.measure(patches, window, onProgress: onProgress, total: _set.patches.length);
    final levels = _set.isMap ? _gridLevelsFor(patches, readings) : null;
    if (_set.choosesLevels && levels != null && mounted) {
      final grid = gridPatchesNotIn(patches, levels);
      final more = await runner.measure(
        grid,
        window,
        onProgress: onProgress,
        done: patches.length,
        total: patches.length + grid.length,
      );
      patches = [...patches, ...grid];
      readings = {...readings, ...more};
    }
    await _closeStage();
    if (!mounted) return;

    final model = fitDisplay(patches, readings);
    final before = CalibrationReport.evaluate(patches, readings, _target);
    if (model == null || before == null) throw MeterException(t.calibration.noModel);
    final stamp = DateTime.now().toIso8601String().replaceAll(RegExp(r'[^0-9]'), '').substring(0, 12);
    // The picture mode goes in the name, so several modes measured in one
    // minute never share a file (PLAN_SHA_105).
    final modeTag = switch (_expectedMode) {
      final mode? => '-${mode.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').toLowerCase()}',
      null => '',
    };
    final kind = _greysOnly
        ? _LutKind.greysOnly
        : _set.isMap
        ? _LutKind.colourMap
        : _LutKind.matrix;
    final built = await _buildLut(model, patches, readings, kind, stamp, levels: levels);
    final lutPath = await _env.saveLut(
      'calibration-${_target.primaries.name}-${_target.gamma.name}-$stamp$modeTag.cube',
      built.text,
    );
    if (!mounted) return;
    setState(() {
      _lutKind = built.kind;
      _fellBack = false;
      _runPatches = patches;
      _model = model;
      _lutPath = lutPath;
      _before = before;
      _readings = readings;
      _reportPath = null;
      _patchCount = patches.length + aimWindowSizes.length + 3;
      _runTime = DateTime.now().difference(_started!);
      _runner = null;
    });
  }

  /// Home Assistant turns laser dimming and the picture enhancers off for the
  /// run and back on afterwards (Amendment 9a; auto-calibration.md Amendment 15
  /// change). Measuring starts only once it confirmed dimming is off and every
  /// enhancer it reports reads off (waiting up to the remote's answer time for
  /// them); otherwise the run stops with a red line on set-up. Without Home
  /// Assistant the checklist's ticks stand.
  Future<void> _requireProjectorReady() async {
    if (!_remote.connected || _remote.runId == null) return;
    final c = t.calibration.checklist;
    final status = _remote.status.value;
    switch (status.kind) {
      case CalibrationProjectorKind.off:
        break;
      case CalibrationProjectorKind.notOff:
        throw _ProjectorNotReady(c.dynamicHaNotOff(value: status.dynamicControl ?? '?'));
      case CalibrationProjectorKind.notConnected:
      case CalibrationProjectorKind.waiting:
      case CalibrationProjectorKind.noAnswer:
        throw _ProjectorNotReady(c.dynamicHaNoAnswer);
    }
    final link = _realProjector;
    List<String> stillOn() => link.known ? ChecklistChecks.enhancersOn(link.state.value?.enhancers) : const [];
    if (stillOn().isNotEmpty) {
      final done = Completer<void>();
      void listener() {
        if (stillOn().isEmpty && !done.isCompleted) done.complete();
      }

      link.state.addListener(listener);
      final timer = Timer(_remote.answerTimeout, () {
        if (!done.isCompleted) done.complete();
      });
      try {
        await done.future;
      } finally {
        timer.cancel();
        link.state.removeListener(listener);
      }
    }
    final on = stillOn();
    if (on.isNotEmpty) {
      appLogger.w('Calibration: enhancers still on after the hand-off: $on');
      throw _ProjectorNotReady(c.enhancersStillOn(names: on.join(', ')));
    }
  }

  // ---- several picture modes (PLAN_SHA_105 Stage 3) ----

  /// Measures each of [modes] in turn without anyone at the screen: Home
  /// Assistant switches the mode, Plezy waits for the projector to settle,
  /// Home Assistant turns dimming off (a calibration run per mode, so it puts
  /// that mode's dimming back), Plezy measures and verifies and saves a report.
  /// Then the projector goes back to the mode it was in. Nothing is used until
  /// the summary's Use.
  Future<void> _runBatch(List<String> modes) async {
    final choices = _meterChoices;
    if (choices.isEmpty && _toolReady == true) {
      setState(() => _error = t.calibration.meterNone);
      return;
    }
    _resetRun();
    _batchCancelled = false;
    final original = _projector.pictureMode;
    final results = <_ModeResult>[];
    // The checklist's run covered the mode on screen; each mode opens its own.
    _remote.end();
    try {
      await _prepareMeter();
      for (var i = 0; i < modes.length && !_batchCancelled && mounted; i++) {
        final mode = modes[i];
        var switched = false;
        setState(() {
          _batchLabel = t.calibration.modes.runOf(index: i + 1, total: modes.length, mode: mode);
          _phase = _Phase.aim;
          _progress = null;
          _aim = null;
        });
        if (_projector.pictureMode != mode) {
          setState(() => _batchStep = t.calibration.modes.switching(mode: mode));
          // Counted before the request: HA's "accepted" push can land before
          // setPictureMode returns, and the read-back is the one that counts.
          final pushesBefore = _projector.pushCount;
          final ok = await _projector.setPictureMode(mode);
          if (!mounted || _batchCancelled) break;
          if (!ok) {
            results.add(
              _ModeResult(
                mode: mode,
                error: t.calibration.modes.switchFailed(mode: mode),
              ),
            );
            continue;
          }
          // Home Assistant's other values are stale until its next refresh:
          // wait for its read-back push (the second after the request) before
          // going on (HAOS, 2026-12-23/24).
          final fresh = await _projector.waitForFreshState(after: pushesBefore, timeout: widget.freshStateWait);
          if (!fresh) appLogger.i('Calibration: no fresh projector state after switching to $mode; going on');
          if (!mounted || _batchCancelled) break;
          switched = true;
        }
        setState(() => _batchStep = null);
        _expectedMode = mode;
        _settleNote = null;
        _modeChangedByHand = false;
        _remote.begin();
        try {
          await _measureOnce(settleFirst: switched);
          if (!mounted) break;
          await _verifyCore();
          // A change made with the Sony remote reaches Home Assistant up to
          // 30 s late: check the mode once more before keeping the result.
          if (_projector.known && _projector.pictureMode != mode) {
            _modeChangedByHand = true;
            throw const CalibrationCancelled();
          }
        } on CalibrationCancelled {
          await _closeStage();
          final lut = _lutPath;
          if (lut != null && _model != null) await _env.deleteLut(lut);
          _lutPath = null;
          if (_modeChangedByHand) {
            results.add(
              _ModeResult(
                mode: mode,
                error: t.calibration.modes.changedByHand(mode: mode),
              ),
            );
          } else {
            _batchCancelled = true;
          }
          break;
        } finally {
          _remote.end();
          _expectedMode = null;
        }
        if (!mounted) break;
        final reportPath = await _saveReportQuietly(mode);
        results.add(
          _ModeResult(
            mode: mode,
            model: _model,
            lutPath: _lutPath,
            target: _target,
            before: _before,
            after: _after,
            readings: _readings,
            warnings: _warnings,
            reportPath: reportPath,
            meterName: _meterName,
            settleNote: _settleNote,
          ),
        );
        _lutPath = null;
      }
    } catch (e) {
      appLogger.w('Calibration (several modes) stopped', error: e);
      await _closeStage();
      if (mounted) setState(() => _error = t.calibration.stopped(error: e.toString()));
    } finally {
      if (original != null && _projector.canSet && _projector.pictureMode != original) {
        if (mounted) setState(() => _batchStep = t.calibration.modes.backTo(mode: original));
        await _projector.setPictureMode(original);
      }
    }
    if (!mounted) return;
    setState(() {
      _batchLabel = null;
      _batchStep = null;
      if (results.isEmpty) {
        _stage = _Stage.setup;
      } else {
        _batchResults = results;
        _stage = _Stage.summary;
      }
    });
  }

  /// Saves the report of the mode just measured; null when it couldn't.
  Future<String?> _saveReportQuietly(String mode) async {
    if (_before == null) return null;
    final stamp = (_started ?? DateTime.now()).toIso8601String().replaceAll(RegExp(r'[^0-9]'), '').substring(0, 12);
    final safe = mode.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').toLowerCase();
    try {
      final data = _reportData();
      final path = await _env.saveReport('calibration-report-$stamp-$safe.html', buildCalibrationReportHtml(data));
      await _env.saveReport('calibration-readings-$stamp-$safe.csv', buildCalibrationReadingsCsv(data));
      return path;
    } catch (e) {
      appLogger.w('Calibration: report for $mode not saved', error: e);
      return null;
    }
  }

  /// Uses [result]'s calibration for its picture mode.
  Future<void> _useResult(_ModeResult result) async {
    final model = result.model;
    final lut = result.lutPath;
    final before = result.before;
    if (model == null || lut == null || before == null || result.used) return;
    await _storeForMode(
      mode: result.mode,
      model: model,
      lut: lut,
      target: result.target,
      averageError: (result.after ?? before).averageGreyError,
      meter: result.meterName,
      reportPath: result.reportPath,
    );
    if (mounted) setState(() => result.used = true);
  }

  Future<void> _useAllThatPassed() async {
    for (final result in _batchResults) {
      if (result.passed) await _useResult(result);
    }
    if (mounted) showSuccessSnackBar(context, t.calibration.modes.usedAll);
  }

  /// Leaves the summary: LUTs of modes not used are deleted.
  Future<void> _finishSummary() async {
    for (final result in _batchResults) {
      final lut = result.lutPath;
      if (!result.used && lut != null) await _env.deleteLut(lut);
    }
    if (mounted) Navigator.of(context).pop();
  }

  /// Writes a calibration for [mode] (and the "Last calibration" line).
  Future<void> _storeForMode({
    required String mode,
    required DisplayModel model,
    required String lut,
    required CalibrationTarget target,
    required double averageError,
    required String meter,
    String? reportPath,
  }) async {
    final settings = SettingsService.instance;
    final white = model.maxD65White;
    final summary = CalibrationSummary(
      date: DateTime.now(),
      meter: meter,
      target: '${target.primaries.name}|${target.gamma.name}',
      white: white,
      black: model.black.y,
      averageError: averageError,
      lutPath: lut,
      preset: mode,
    );
    await settings.write(
      SettingsService.calibrationsByMode,
      settings
          .read(SettingsService.calibrationsByMode)
          .withMode(
            ModeCalibration(
              mode: mode,
              summary: summary,
              values: calibrationValues(target: target, white: white, black: model.black.y, lutPath: lut),
              reportPath: reportPath,
            ),
          ),
    );
    await settings.write(SettingsService.lastCalibration, summary);
  }

  Future<void> _verify() async {
    final expected = _projector.known ? _projector.pictureMode : null;
    _expectedMode = expected;
    _modeChangedByHand = false;
    try {
      await _verifyCore();
    } on CalibrationCancelled {
      await _closeStage();
      if (mounted) {
        setState(() => _stage = _Stage.result);
        if (_modeChangedByHand) showErrorSnackBar(context, t.calibration.modes.changedByHand(mode: expected ?? ''));
      }
    } catch (e) {
      appLogger.w('Calibration verify stopped', error: e);
      await _closeStage();
      if (mounted) {
        setState(() => _stage = _Stage.result);
        showErrorSnackBar(context, t.calibration.stopped(error: e.toString()));
      }
    } finally {
      _expectedMode = null;
    }
  }

  /// Measures the verify patches through the correction; throws on cancel.
  Future<void> _verifyCore() async {
    final model = _model;
    final lut = _lutPath;
    if (model == null || lut == null) return;
    final port = _meterPort;
    final simulated = port == null;
    _remote.update(CalibrationRemoteState.verifying);
    setState(() {
      _stage = _Stage.running;
      _phase = _Phase.verify;
      _progress = null;
      _error = null;
    });
    final meter = port == null ? SimulatedMeter() : _env.meter(port);
    final stage = simulated
        ? FlutterPatchStage()
        : await _env.openStage(_target, lutPath: lut, blackSurround: _blackSurround);
    if (!mounted) {
      await stage.close();
      return;
    }
    final white = model.maxD65White;
    final runner = CalibrationRunner(
      meter: meter,
      display: stage,
      log: appLogger.d,
      settle: _blackSurround ? CalibrationRunner.projectorSettle : const Duration(milliseconds: 1200),
    )..appliedCorrection = simulated ? (rgb) => correctSignal(model, _target, rgb, white: white) : null;
    setState(() {
      _patchStage = stage;
      _runner = runner;
    });
    final patches = PatchSet.verify.patches;
    final Map<String, Xyz> readings;
    try {
      readings = await runner.measure(
        patches,
        (_aim?.windowPercent ?? 25).toDouble(),
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
    } finally {
      // Before the greys-only re-check below opens its own meter.
      await meter.close();
    }
    await _closeStage();
    if (!mounted) return;
    final after = CalibrationReport.evaluate(patches, readings, _target);
    final before = _before;
    // Amendment 11: colours worse with the correction -> rebuild greys only
    // and check again (once).
    if (after != null &&
        before != null &&
        _lutKind != _LutKind.greysOnly &&
        after.averageColourError > before.averageColourError + CalibrationLimits.afterWorseBy) {
      appLogger.i(
        'Calibration: colours ${before.averageColourError.toStringAsFixed(1)} -> '
        '${after.averageColourError.toStringAsFixed(1)} with the ${_lutKind.name} correction; rebuilding greys only',
      );
      final built = await _buildLut(model, _runPatches, _readings, _LutKind.greysOnly, 'greys');
      final path = await _env.saveLut(p.basename(lut).replaceAll('.cube', '-greys.cube'), built.text);
      await _env.deleteLut(lut);
      if (!mounted) return;
      setState(() {
        _lutPath = path;
        _lutKind = _LutKind.greysOnly;
        _fellBack = true;
      });
      return _verifyCore();
    }
    setState(() {
      _after = after;
      _afterReadings = readings;
      _reportPath = null;
      // A several-mode run carries on to the next mode instead.
      if (_batchLabel == null) _stage = _Stage.result;
      _runner = null;
    });
  }

  /// The colour map's grid levels per channel: the set's own, or for the
  /// fine set the ones picked from the first pass's primary ramps
  /// (Amendment 18 item 2; the set's defaults when the first pass can't be
  /// fitted).
  List<List<int>> _gridLevelsFor(List<CalibrationPatch> first, Map<String, Xyz> readings) {
    final fixed = [_set.gridLevels, _set.gridLevels, _set.gridLevels];
    if (!_set.choosesLevels) return fixed;
    final model = fitDisplay(first, readings);
    if (model == null) return fixed;
    final choice = chooseGridLevels(model, first, readings);
    const names = ['red', 'green', 'blue'];
    for (var c = 0; c < 3; c++) {
      final costs = choice[c].costs.entries.map((e) => '${e.key}: ${e.value.toStringAsFixed(2)}').join(', ');
      appLogger.i('Calibration: ${names[c]} grid levels ${choice[c].levels.join(' ')} (drop cost ΔE $costs)');
    }
    return [for (final c in choice) c.levels];
  }

  /// The correction's .cube text for [kind]; a colour map that can't be built
  /// (grid readings missing) falls back to the matrix. [levels]: the colour
  /// map's grid codes per channel (the set's own when not given).
  Future<({String text, _LutKind kind})> _buildLut(
    DisplayModel model,
    List<CalibrationPatch> patches,
    Map<String, Xyz> readings,
    _LutKind requested,
    String stamp, {
    List<List<int>>? levels,
  }) async {
    var kind = requested;
    final target = _target;
    final title = 'Plezy calibration $stamp';
    if (kind == _LutKind.colourMap) {
      final grid = levels ?? [_set.gridLevels, _set.gridLevels, _set.gridLevels];
      final map = ColourMap.fromReadingsAt(model, patches, readings, grid);
      if (map != null) {
        // A few seconds of searching: off the UI thread.
        final text = await Isolate.run(() => buildColourMapLut(map, target, title: title));
        return (text: text, kind: _LutKind.colourMap);
      }
      appLogger.w('Calibration: colour map grid incomplete; using the matrix correction');
      kind = _LutKind.matrix;
    }
    return (text: buildCubeLut(model, target, title: title, greysOnly: kind == _LutKind.greysOnly), kind: kind);
  }

  Future<void> _closeStage() async {
    final stage = _patchStage;
    _patchStage = null;
    if (stage != null) await stage.close();
  }

  void _cancelRun() {
    _batchCancelled = true;
    _runner?.cancel();
  }

  /// True when it was saved (the screen then closes).
  Future<bool> _use() async {
    final model = _model;
    final lut = _lutPath;
    final before = _before;
    if (model == null || lut == null || before == null) return false;
    // Saved for the picture mode the run measured (PLAN_SHA_105); without Home
    // Assistant, as the unnamed mode. If the projector is in another mode now
    // (changed with its own remote, which reaches Home Assistant late), the
    // run can't be trusted for either.
    final mode = _runMode ?? _currentModeKey;
    if (_projector.known && mode.isNotEmpty && _projector.pictureMode != mode) {
      showErrorSnackBar(context, t.calibration.modes.changedByHand(mode: mode));
      return false;
    }
    await _storeForMode(
      mode: mode,
      model: model,
      lut: lut,
      target: _target,
      averageError: (_after ?? before).averageGreyError,
      meter: _meterName,
      reportPath: _reportPath,
    );
    if (!mounted) return true;
    showSuccessSnackBar(context, t.calibration.modes.savedFor(mode: mode.isEmpty ? t.calibration.modes.unnamed : mode));
    Navigator.of(context).pop();
    return true;
  }

  List<CalibrationWarning> get _warnings {
    final before = _before;
    if (before == null) return const [];
    return checkCalibration(before: before, after: _after, readings: _readings);
  }

  String _warningText(CalibrationWarning warning) {
    final before = _before!;
    final c = t.calibration.checks;
    switch (warning) {
      case CalibrationWarning.afterWorse:
        return c.afterWorse(
          before: before.averageGreyError.toStringAsFixed(1),
          after: (_after?.averageGreyError ?? 0).toStringAsFixed(1),
        );
      case CalibrationWarning.afterHigh:
        return c.afterHigh(value: (_after?.averageGreyError ?? 0).toStringAsFixed(1));
      case CalibrationWarning.blackHigh:
        return c.blackHigh(
          black: before.black.toStringAsFixed(2),
          contrast: before.contrast.isFinite ? before.contrast.round().toString() : '∞',
        );
      case CalibrationWarning.greysNotRising:
        return c.greysNotRising;
      case CalibrationWarning.primaryOutside:
        return c.primaryOutside;
      case CalibrationWarning.notVerified:
        return c.notVerified;
      case CalibrationWarning.whiteOff:
        final white = _readings['grey100'];
        return c.whiteOff(kelvin: white == null ? '-' : colourTemperature(xyOf(white)).round().toString());
      case CalibrationWarning.coloursWorse:
        return c.coloursWorse(
          before: before.averageColourError.toStringAsFixed(1),
          after: (_after?.averageColourError ?? 0).toStringAsFixed(1),
        );
    }
  }

  CalibrationReportData _reportData() {
    final r = t.calibration.report;
    final white = _readings['grey100'];
    return CalibrationReportData(
      date: _started ?? DateTime.now(),
      meter: _meterName,
      target: _target.label,
      before: _before!,
      after: _after,
      gamut: measuredGamut(_readings),
      white: white == null ? null : xyOf(white),
      warnings: [for (final w in _warnings) _warningText(w)],
      readings: _readings,
      afterReadings: _afterReadings,
      notes: [if (_expectedMode case final mode?) '${t.pictureTuning.projector.pictureMode}: $mode', ?_settleNote],
      labels: {
        'title': t.calibration.resultTitle,
        'gamut': r.gamutTitle,
        'numbers': t.calibration.measured,
        'before': t.calibration.before,
        'after': t.calibration.after,
        'white': t.calibration.white,
        'black': t.calibration.black,
        'contrast': t.calibration.contrast,
        'whitePoint': r.whitePoint,
        'offD65': r.offD65,
        'avgGreys': t.calibration.avgGreys,
        'avgColours': t.calibration.avgColours,
        'maxError': t.calibration.maxError,
        'greys': r.greySteps,
        'legend': r.deltaLegend,
        'readings': r.readings,
      },
    );
  }

  /// Returns the report's path, or null when it couldn't be saved.
  Future<String?> _saveReport() async {
    if (_before == null) return null;
    final stamp = (_started ?? DateTime.now()).toIso8601String().replaceAll(RegExp(r'[^0-9]'), '').substring(0, 12);
    try {
      final data = _reportData();
      final path = await _env.saveReport('calibration-report-$stamp.html', buildCalibrationReportHtml(data));
      await _env.saveReport('calibration-readings-$stamp.csv', buildCalibrationReadingsCsv(data));
      if (!mounted) return path;
      setState(() => _reportPath = path);
      showSuccessSnackBar(context, t.calibration.report.saved(path: path));
      return path;
    } catch (e) {
      appLogger.w('Calibration: report not saved', error: e);
      if (mounted) showErrorSnackBar(context, t.calibration.stopped(error: e.toString()));
      return null;
    }
  }

  Future<void> _discard() async {
    final lut = _lutPath;
    if (lut != null) await _env.deleteLut(lut);
    if (mounted) Navigator.of(context).pop();
  }

  /// Back on set-up returns to the checklist. Only a press that began here
  /// counts: the release of the Back that cancelled a run lands here too.
  bool _setupBackArmed = false;

  KeyEventResult _onSetupKey(FocusNode _, KeyEvent event) {
    if (!event.logicalKey.isBackKey) return KeyEventResult.ignored;
    if (event is KeyDownEvent) {
      _setupBackArmed = true;
    } else if (event is KeyUpEvent && _setupBackArmed) {
      _setupBackArmed = false;
      _backToChecklist();
    }
    return KeyEventResult.handled;
  }

  // ---- developer actions (PLAN_SHA_113) ----

  void _requireStage(Set<_Stage> stages, String what) {
    if (!stages.contains(_stage)) {
      final where = stages.map((s) => s.name).join(' or ');
      throw StateError('$what only works on $where; the wizard is on ${_stage.name}.');
    }
  }

  Map<String, dynamic> get _agentSettings => {
    'meter': _meterChoices.isEmpty ? null : _meterChoices[_meterIndex.clamp(0, _meterChoices.length - 1)],
    'primaries': _primaries.name,
    'gamma': _gamma.name,
    'surround': _blackSurround ? 'black' : 'grey',
    'patch_set': _set.name,
    'patches': _set.patches.length,
    'estimate_minutes': _set.estimate.inMinutes,
    'greys_only': _greysOnly,
    if (_modesKnown) 'modes': _modeChoice.name,
  };

  static Map<String, dynamic>? _agentReport(CalibrationReport? report) => report == null
      ? null
      : {
          'avg_greys': _round(report.averageGreyError),
          'avg_colours': _round(report.averageColourError),
          'max': _round(report.maxError),
        };

  static double? _round(double v, [int digits = 2]) => v.isFinite ? double.parse(v.toStringAsFixed(digits)) : null;

  @override
  String get agentStage => _stage.name;

  @override
  Map<String, dynamic> agentStatus() {
    final progress = _progress;
    final reading = progress?.lastReading;
    return {
      'stage': _stage.name,
      if (_stage == _Stage.checklist) 'meter_status': _meterStatus,
      if (_stage == _Stage.setup || _stage == _Stage.checklist) 'settings': _agentSettings,
      if (_stage == _Stage.running) ...{
        'phase': _phase.name,
        'settling': _settling,
        'mode_run': ?_batchLabel,
        'mode_step': ?_batchStep,
        if (_installProgress case final p?) 'download_percent': (p * 100).round(),
        if (_aim case final aim?) 'aim': {'window_percent': aim.windowPercent, 'steady': aim.steady, 'dim': aim.tooDim},
        if (progress != null) ...{
          'patch_index': progress.index + 1,
          'patch_count': progress.count,
          'patch_id': progress.patch.id,
          'patch_name': _patchName(progress.patch),
          'time_left_seconds': ?progress.timeLeft?.inSeconds,
        },
        if (reading != null) 'last_reading': {'Y': reading.y, 'x': _round(reading.cx, 4), 'y': _round(reading.cy, 4)},
      },
      'error': _error,
    };
  }

  @override
  Future<void> agentSkipChecklist() async {
    _requireStage({_Stage.checklist}, 'Skipping the checklist');
    // An agent skips the hand ticks, never what Home Assistant reports
    // (Amendment 15): a red item stops it as it stops Continue.
    final red = _agentRedItems();
    if (red.isNotEmpty) throw StateError('The checklist is not green: ${red.join('; ')}.');
    await _finishChecklist();
  }

  /// The checklist items Home Assistant reports as not ready (Amendment 15).
  List<String> _agentRedItems() {
    final state = _realProjector.known ? _realProjector.state.value : null;
    if (state == null) return const [];
    if (!state.connected) return const ['the projector is off'];
    final red = <String>[];
    final on = state.onFor(DateTime.now());
    if (on != null && on < CalibrationChecklist.warmUp) red.add('projector on for only ${on.inMinutes} min');
    final temp = state.colourTemperature;
    if (temp != null && !ChecklistChecks.colourTempOk(temp)) red.add('Color Temp. is $temp, not D65');
    final space = state.colourSpace;
    if (space != null && !ChecklistChecks.colourSpaceOk(space, _primaries)) red.add('Color Space is $space');
    final gamma = state.gamma;
    if (gamma != null && !ChecklistChecks.gammaOk(gamma, CalibrationChecklist.sonyGamma(_gamma))) {
      red.add('Gamma Correction is $gamma');
    }
    return red;
  }

  @override
  Map<String, dynamic> agentSetup({
    String? primaries,
    String? gamma,
    bool? blackSurround,
    String? patchSet,
    bool? greysOnly,
  }) {
    _requireStage({_Stage.setup}, 'calibration.setup');
    T pick<T extends Enum>(List<T> values, String name, String what) => values.firstWhere(
      (v) => v.name == name,
      orElse: () => throw ArgumentError('$what must be one of ${values.map((v) => v.name).join(', ')}.'),
    );
    setState(() {
      if (primaries != null) _primaries = pick(CalibrationPrimaries.values, primaries, 'primaries');
      if (gamma != null) _gamma = pick(CalibrationGamma.values, gamma, 'gamma');
      if (blackSurround != null) _blackSurround = blackSurround;
      if (patchSet != null) _set = pick(PatchSet.offered, patchSet, 'patch_set');
      if (greysOnly != null) _greysOnly = greysOnly;
    });
    return _agentSettings;
  }

  @override
  void agentStart() {
    _requireStage({_Stage.setup}, 'calibration.start');
    unawaited(_start());
  }

  @override
  Map<String, dynamic> agentResult() {
    _requireStage({_Stage.result, _Stage.summary}, 'calibration.result');
    if (_stage == _Stage.summary) {
      return {
        'stage': 'summary',
        'modes': [
          for (final r in _batchResults)
            {
              'mode': r.mode,
              'error': r.error,
              'before': _agentReport(r.before),
              'after': _agentReport(r.after),
              'warnings': [for (final w in r.warnings) w.name],
              'passed': r.passed,
              'used': r.used,
              'lut_path': r.lutPath,
              'report_path': r.reportPath,
            },
        ],
      };
    }
    final before = _before!;
    final warnings = _warnings;
    return {
      'stage': 'result',
      'meter': _meterName,
      'target': _target.label,
      'mode': _runMode,
      'before': _agentReport(before),
      'after': _agentReport(_after),
      'white': _round(before.white, 1),
      'black': _round(before.black, 4),
      'contrast': before.contrast.isFinite ? before.contrast.round() : null,
      'warnings': [for (final w in warnings) w.name],
      'warnings_text': [for (final w in warnings) _warningText(w)],
      'severe': warnings.any((w) => w.severe),
      'correction': _lutKind.name,
      'fell_back_to_greys': _fellBack,
      'lut_path': _lutPath,
      'report_path': _reportPath,
      'patches': _patchCount,
      'run_seconds': _runTime.inSeconds,
    };
  }

  @override
  Future<Map<String, dynamic>> agentUse() async {
    _requireStage({_Stage.result, _Stage.summary}, 'calibration.use');
    if (_stage == _Stage.summary) {
      await _useAllThatPassed();
      return {
        'used': [
          for (final r in _batchResults)
            if (r.used) r.mode,
        ],
      };
    }
    final mode = _runMode ?? _currentModeKey;
    final saved = await _use();
    if (!saved) throw StateError('Not saved: the projector is no longer in "$mode", or there is no correction.');
    return {'used': true, 'mode': mode};
  }

  @override
  Future<Map<String, dynamic>> agentDiscard() async {
    _requireStage({_Stage.result, _Stage.summary}, 'calibration.discard');
    if (_stage == _Stage.summary) {
      final deleted = [
        for (final r in _batchResults)
          if (!r.used && r.lutPath != null) r.lutPath!,
      ];
      await _finishSummary();
      return {'deleted': deleted};
    }
    final lut = _lutPath;
    await _discard();
    return {
      'deleted': [?lut],
    };
  }

  @override
  Future<String?> agentSaveReport() async {
    _requireStage({_Stage.result}, 'calibration.save_report');
    final path = await _saveReport();
    if (path == null) throw StateError('The report could not be saved (see log.tail).');
    return path;
  }

  @override
  void agentRefresh() {
    if (mounted) setState(() {});
  }

  // ---- views ----

  /// Holds focus while measuring, so Back reaches the cancel handler however
  /// the run was started (a tap leaves nothing focused).
  final FocusNode _runningFocus = FocusNode(debugLabel: 'CalibrationRunning');
  _Stage? _builtStage;

  @override
  Widget build(BuildContext context) {
    final running = _stage == _Stage.running;
    if (running && _builtStage != _Stage.running) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _stage == _Stage.running) _runningFocus.requestFocus();
      });
    }
    _builtStage = _stage;
    // The meter reads the screen: the idle screensaver never covers it (PLAN_SHA_103).
    return IdleScreensaverInhibit(
      child: PopScope(
        // Back on set-up returns to the checklist; while measuring it cancels.
        canPop: _stage == _Stage.checklist || _stage == _Stage.result,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (running) {
            _cancelRun();
          } else if (_stage == _Stage.setup) {
            _backToChecklist();
          } else if (_stage == _Stage.summary) {
            unawaited(_finishSummary());
          }
        },
        child: Scaffold(
          // While measuring, the patch is mpv's native video, which sits BELOW
          // Flutter's UI layer on Windows (mpv_player.cpp: child of the view,
          // under the engine's topmost DComp visual). An opaque Scaffold hid it:
          // the meter read the black UI, not the patch (theater PC, 2026-12-22).
          // The player screen leaves its Scaffold transparent for the same
          // reason; the Video widget paints black until its first frame.
          backgroundColor: running ? Colors.transparent : const Color(0xFF0E0F12),
          body: switch (_stage) {
            _Stage.checklist => CalibrationChecklist(
              meterStatus: _meterStatus,
              meterFound: _meterFound,
              checkingMeter: _checkingMeter,
              onCheckMeter: () => unawaited(_checkMeter()),
              primaries: _primaries,
              gamma: _gamma,
              hdrOutput: SettingsService.instance.read(SettingsService.enableHDR),
              doneBefore: SettingsService.instance.read(SettingsService.calibrationChecklistDone),
              onContinue: () => unawaited(_finishChecklist()),
              onCancel: () => Navigator.of(context).pop(),
              homeAssistantConnected: _remote.connected,
              // Only the real Home Assistant sets items (Amendment 15); the
              // developer's pretend projector leaves them as ticks.
              projectorState: _realProjector.known ? _realProjector.state.value : null,
              projectorMode: _projector.known ? _projector.pictureMode : null,
              projectorOff: _projector.projectorOff,
              // PLAN_SHA_109 Amendment 1: clear from the first page.
              extraActions: _clearButtons(),
              projectorOnFor: _projector.known ? _projector.state.value?.onFor(DateTime.now()) : null,
              manualTicks: _checklistTicks,
            ),
            _Stage.setup => _buildSetup(context),
            _Stage.running => _buildRunning(context),
            _Stage.result => _buildResult(context),
            _Stage.summary => _buildSummary(context),
          },
        ),
      ),
    );
  }

  String _setLabel(PatchSet set) {
    final name = switch (set) {
      PatchSet.full => t.calibration.setFull,
      PatchSet.map5 => t.calibration.setMap5,
      PatchSet.map6 => t.calibration.setMap6,
      PatchSet.map7 => t.calibration.setMap7,
      _ => t.calibration.setQuick,
    };
    return t.calibration.setSummary(
      name: name,
      count: set.patches.length,
      minutes: set.estimate.inMinutes.clamp(1, 999),
    );
  }

  T _cycle<T>(List<T> values, T current, int delta) => values[(values.indexOf(current) + delta) % values.length];

  // ---- clear calibration (PLAN_SHA_109) ----

  List<Widget> _clearButtons() {
    if (!hasStoredCalibration(SettingsService.instance)) return const [];
    final stored = _storedCalibrations;
    final current = _projector.pictureMode;
    return [
      if (current != null && stored.length > 1 && stored.any((c) => c.mode == current))
        CalibrationButton(
          label: t.calibration.clearMode(mode: current),
          onPressed: () => unawaited(_confirmClear(mode: current)),
        ),
      CalibrationButton(
        label: stored.length > 1 ? t.calibration.clearAll : t.calibration.clear,
        onPressed: () => unawaited(_confirmClear()),
      ),
    ];
  }

  Future<void> _confirmClear({String? mode}) async {
    final ok = await showConfirmDialog(
      context,
      title: t.calibration.clearConfirmTitle,
      message: mode == null && _storedCalibrations.length > 1
          ? t.calibration.clearConfirmAllBody
          : t.calibration.clearConfirmBody,
      confirmText: mode == null ? t.calibration.clear : t.calibration.clearMode(mode: mode),
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    await clearCalibrations(SettingsService.instance, mode: mode);
    if (!mounted) return;
    setState(() {});
    showAppSnackBar(context, t.calibration.cleared);
  }

  // ---- picture modes on set-up (PLAN_SHA_105) ----

  bool get _modesKnown => _projector.known && _projector.pictureModes.isNotEmpty;

  List<ModeCalibration> get _storedCalibrations =>
      SettingsService.instance.read(SettingsService.calibrationsByMode).ordered;

  List<_ModeChoice> get _modeChoices => [
    _ModeChoice.thisMode,
    _ModeChoice.all,
    if (_pickedModes.isNotEmpty) _ModeChoice.picked,
  ];

  String _modeChoiceLabel(_ModeChoice choice) {
    final m = t.calibration.modes;
    return switch (choice) {
      _ModeChoice.thisMode => switch (_projector.pictureMode) {
        final mode? => m.thisMode(mode: mode),
        null => m.thisModeUnknown,
      },
      _ModeChoice.all => m.all(count: _projector.pictureModes.length),
      _ModeChoice.picked => m.picked(count: _pickedModes.length),
    };
  }

  /// The set-up's laser dimming line, or null with no Home Assistant.
  (String, bool)? _dimmingLine(CalibrationProjectorStatus status) {
    final c = t.calibration.checklist;
    return switch (status.kind) {
      CalibrationProjectorKind.notConnected => null,
      CalibrationProjectorKind.waiting => (c.dynamicHaWaiting, false),
      CalibrationProjectorKind.off => (c.dynamicHaOff, false),
      CalibrationProjectorKind.notOff => (c.dynamicHaNotOff(value: status.dynamicControl ?? '?'), true),
      CalibrationProjectorKind.noAnswer => (c.dynamicHaNoAnswer, true),
    };
  }

  /// A list of the projector's modes to tick; OK keeps the ticked ones.
  Future<void> _pickModes() async {
    final modes = _projector.pictureModes;
    final picked = await showDialog<Set<String>>(
      context: context,
      builder: (context) {
        final chosen = <String>{..._pickedModes};
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(t.calibration.modes.pickTitle),
            content: SizedBox(
              width: 420,
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final (i, mode) in modes.indexed)
                    CheckboxListTile(
                      key: ValueKey('calibration-pick-$mode'),
                      autofocus: i == 0,
                      value: chosen.contains(mode),
                      title: Text(mode),
                      onChanged: (on) => setDialogState(() => on == true ? chosen.add(mode) : chosen.remove(mode)),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.calibration.cancel)),
              TextButton(
                key: const ValueKey('calibration-pick-done'),
                onPressed: () => Navigator.of(context).pop(chosen),
                child: Text(t.calibration.modes.done),
              ),
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      _pickedModes = picked;
      _modeChoice = picked.isEmpty ? _ModeChoice.thisMode : _ModeChoice.picked;
    });
  }

  Widget _buildSetup(BuildContext context) {
    final choices = _meterChoices;
    final meterText = _searching
        ? t.calibration.meterSearching
        : choices.isEmpty
        ? (_toolReady == false ? t.calibration.meterAfterDownload : t.calibration.meterNone)
        : choices[_meterIndex.clamp(0, choices.length - 1)];
    final last = SettingsService.instance.read(SettingsService.lastCalibration);
    final toolLine = switch (_toolReady) {
      true => t.calibration.toolReady,
      false => t.calibration.toolMissing(mb: ArgyllRelease.megabytes),
      null => t.calibration.meterSearching,
    };
    // Back on set-up returns to the checklist (auto-calibration.md Amendment 1).
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onSetupKey,
      child: FocusTraversalGroup(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(80, 72, 80, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.calibration.title,
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600, color: calText),
                    ),
                    const SizedBox(height: 8),
                    Text(t.calibration.subtitle, style: const TextStyle(fontSize: 20, color: calDim)),
                    const SizedBox(height: 32),
                    CalibrationRow(
                      autofocus: true,
                      label: t.calibration.meter,
                      value: meterText,
                      onStep: choices.length > 1
                          ? (d) => setState(() => _meterIndex = (_meterIndex + d) % choices.length)
                          : null,
                    ),
                    CalibrationRow(label: t.calibration.correction, value: t.calibration.correctionDefault),
                    CalibrationRow(
                      label: t.pictureTuning.rows.targetPrim,
                      value: _primaries.mpvName.toUpperCase(),
                      onStep: (d) => setState(() => _primaries = _cycle(CalibrationPrimaries.values, _primaries, d)),
                    ),
                    CalibrationRow(
                      label: t.pictureTuning.rows.targetTrc,
                      value: _gamma.mpvName,
                      onStep: (d) => setState(() => _gamma = _cycle(CalibrationGamma.values, _gamma, d)),
                    ),
                    CalibrationRow(
                      key: const ValueKey('calibration-surround'),
                      label: t.calibration.surround,
                      value: _blackSurround ? t.calibration.surroundBlack : t.calibration.surroundGrey,
                      onStep: (_) => setState(() => _blackSurround = !_blackSurround),
                    ),
                    CalibrationRow(
                      label: t.calibration.patchSet,
                      value: _setLabel(_set),
                      onStep: (d) => setState(() => _set = _cycle(PatchSet.offered, _set, d)),
                    ),
                    CalibrationRow(
                      key: const ValueKey('calibration-greys-only'),
                      label: t.calibration.correctWhat,
                      value: _set.isMap && !_greysOnly
                          ? t.calibration.correctColourMap
                          : _greysOnly
                          ? t.calibration.correctGreysOnly
                          : t.calibration.correctGreysAndColours,
                      onStep: (_) => setState(() => _greysOnly = !_greysOnly),
                    ),
                    if (_modesKnown)
                      CalibrationRow(
                        key: const ValueKey('calibration-modes'),
                        label: t.calibration.modes.label,
                        value: _modeChoiceLabel(_modeChoice),
                        onStep: (d) => setState(() => _modeChoice = _cycle(_modeChoices, _modeChoice, d)),
                      ),
                    if (SettingsService.instance.read(SettingsService.wideColorDisplay) &&
                        _primaries != CalibrationPrimaries.bt2020) ...[
                      const SizedBox(height: 12),
                      Text(t.calibration.wideTargetWarning, style: const TextStyle(fontSize: 18, color: calAmber)),
                    ],
                    const SizedBox(height: 36),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        CalibrationButton(label: t.calibration.start, onPressed: () => unawaited(_start())),
                        if (_modesKnown)
                          CalibrationButton(label: t.calibration.modes.pick, onPressed: () => unawaited(_pickModes())),
                        if (_toolReady == true)
                          CalibrationButton(label: t.calibration.findMeters, onPressed: () => unawaited(_findMeters())),
                        CalibrationButton(label: t.calibration.cancel, onPressed: () => Navigator.of(context).pop()),
                      ],
                    ),
                    if (_error case final error?) ...[
                      const SizedBox(height: 24),
                      Text(error, style: const TextStyle(fontSize: 19, color: calAmber)),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              width: 560,
              color: calPanel,
              padding: const EdgeInsets.fromLTRB(48, 72, 48, 40),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.calibration.beforeYouStart,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: calText),
                    ),
                    const SizedBox(height: 14),
                    CalibrationTip(text: t.calibration.tipTripod),
                    CalibrationTip(text: t.calibration.tipDark),
                    // Home Assistant's on-time turns the warm-up reminder into a check (PLAN_PLZ_04).
                    switch (_projector.known ? _projector.state.value?.onFor(DateTime.now()) : null) {
                      final on? => CalibrationTip(
                        text: t.calibration.checklist.projectorOnFor(minutes: on.inMinutes),
                        warn: on < CalibrationChecklist.warmUp,
                      ),
                      null => CalibrationTip(text: t.calibration.tipWarm, warn: true),
                    },
                    CalibrationTip(text: t.calibration.tipProjector, warn: true),
                    CalibrationTip(text: toolLine, warn: _toolReady != true),
                    if (_projector.projectorOff) CalibrationTip(text: t.calibration.modes.projectorOff, warn: true),
                    // What Home Assistant did about laser dimming (Amendment 9),
                    // now asked for on Continue (9a).
                    ValueListenableBuilder<CalibrationProjectorStatus>(
                      valueListenable: _remote.status,
                      builder: (context, status, _) {
                        final line = _dimmingLine(status);
                        if (line == null) return const SizedBox.shrink();
                        return CalibrationTip(text: '${t.calibration.modes.dimming}: ${line.$1}', warn: line.$2);
                      },
                    ),
                    const SizedBox(height: 32),
                    Text(
                      t.calibration.lastCalibration,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: calText),
                    ),
                    const SizedBox(height: 10),
                    if (_storedCalibrations.isEmpty)
                      Text(
                        last == null
                            ? t.calibration.noneYet
                            : t.calibration.lastSummary(
                                date: last.date.toLocal().toIso8601String().substring(0, 10),
                                deltaE: last.averageError.toStringAsFixed(1),
                                nits: last.white.round(),
                              ),
                        style: const TextStyle(fontSize: 19, color: calDim),
                      )
                    else
                      // One line per picture mode (PLAN_SHA_105).
                      for (final c in _storedCalibrations)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            t.calibration.modes.lastFor(
                              mode: c.mode.isEmpty ? t.calibration.modes.unnamed : c.mode,
                              date: c.summary.date.toLocal().toIso8601String().substring(0, 10),
                              deltaE: c.summary.averageError.toStringAsFixed(1),
                              nits: c.summary.white.round(),
                            ),
                            style: TextStyle(fontSize: 18, color: c.mode == _projector.pictureMode ? calText : calDim),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _patchName(CalibrationPatch patch) => switch (patch.kind) {
    PatchKind.white => t.calibration.patchWhite,
    PatchKind.black => t.calibration.patchBlack,
    PatchKind.grey => t.calibration.patchGrey(percent: patch.level),
    PatchKind.red || PatchKind.redRamp => t.calibration.patchRed(percent: patch.level),
    PatchKind.green || PatchKind.greenRamp => t.calibration.patchGreen(percent: patch.level),
    PatchKind.blue || PatchKind.blueRamp => t.calibration.patchBlue(percent: patch.level),
    PatchKind.cyan => t.calibration.patchCyan,
    PatchKind.magenta => t.calibration.patchMagenta,
    PatchKind.yellow => t.calibration.patchYellow,
    PatchKind.colour => t.calibration.patchColour(index: patch.level),
    PatchKind.grid => t.calibration.patchGrid(codes: patch.codes.join(' / ')),
  };

  Widget _buildRunning(BuildContext context) {
    final stage = _patchStage;
    final progress = _progress;
    final String label;
    final double? fraction;
    switch (_phase) {
      case _Phase.install:
        label = t.calibration.toolDownloading(percent: ((_installProgress ?? 0) * 100).round());
        fraction = _installProgress;
      case _Phase.aim:
        label = t.calibration.aimChecking;
        fraction = null;
      case _Phase.measure:
      case _Phase.verify:
        label = progress == null ? t.calibration.aimChecking : _patchName(progress.patch);
        fraction = progress == null ? null : progress.index / progress.count;
    }
    final reading = progress?.lastReading;
    final left = progress?.timeLeft;
    final aim = _aim;
    final aimLine = aim == null
        ? null
        : !aim.steady
        ? t.calibration.aimUnsteady
        : aim.tooDim
        ? t.calibration.aimDim
        : t.calibration.aimPassed(percent: aim.windowPercent);
    // Dim on purpose (Adrian 2026-12-26): the status line is the only other light on screen while the meter reads,
    // so it stays a dark grey on black - still readable in a dark theater (Amendment 13).
    const style = TextStyle(fontSize: 17, color: calStatusText);
    return Focus(
      focusNode: _runningFocus,
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent && event.logicalKey.isBackKey) {
          _cancelRun();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Stack(
        children: [
          Positioned.fill(child: stage != null ? stage.buildView(context) : const ColoredBox(color: Colors.black)),
          // Several picture modes (PLAN_SHA_105): which mode, and what the
          // projector is doing between modes.
          if (_batchLabel case final batch?)
            Positioned(
              left: 28,
              top: 24,
              child: Text(
                _settling ? '$batch · ${t.calibration.modes.settling}' : batch,
                style: const TextStyle(fontSize: 18, color: Color(0xFF8A8F99)),
              ),
            ),
          if (_batchStep case final step?)
            Positioned.fill(
              child: Center(
                child: Text(step, style: const TextStyle(fontSize: 26, color: Color(0xFFBFC3CA))),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 64,
              color: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(
                children: [
                  Text(label, style: style),
                  const SizedBox(width: 24),
                  if (progress != null) ...[
                    Text(
                      t.calibration.patchOf(index: progress.index + 1, count: progress.count),
                      style: style,
                    ),
                    const SizedBox(width: 24),
                  ],
                  Expanded(
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 6,
                      backgroundColor: const Color(0xFF15161A),
                      color: calStatusText,
                    ),
                  ),
                  const SizedBox(width: 24),
                  if (reading != null) ...[
                    Text(
                      'Y ${reading.y.toStringAsFixed(reading.y < 10 ? 3 : 1)} cd/m² · '
                      'x ${reading.cx.toStringAsFixed(4)} y ${reading.cy.toStringAsFixed(4)}',
                      style: style,
                    ),
                    const SizedBox(width: 24),
                  ],
                  if (left != null) ...[
                    Text(t.calibration.timeLeft(minutes: (left.inSeconds / 60).ceil().clamp(1, 999)), style: style),
                    const SizedBox(width: 24),
                  ],
                  if (aimLine != null && _phase == _Phase.measure) ...[
                    Flexible(
                      child: Text(aimLine, overflow: TextOverflow.ellipsis, style: style),
                    ),
                    const SizedBox(width: 24),
                  ],
                  Text(t.calibration.backCancels, style: const TextStyle(fontSize: 17, color: Color(0xFF6B7280))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The several-mode run's results (PLAN_SHA_105 Stage 3): one line per
  /// mode with its greys and colours before and after, its checks and report,
  /// and Use. Nothing is used until pressed.
  Widget _buildSummary(BuildContext context) {
    final m = t.calibration.modes;
    final anyPassed = _batchResults.any((r) => r.passed && !r.used);
    return FocusTraversalGroup(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(64, 48, 64, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.summaryTitle,
              style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w600, color: calText),
            ),
            const SizedBox(height: 6),
            Text(
              m.summarySub(count: _batchResults.where((r) => r.measured).length),
              style: const TextStyle(fontSize: 18, color: calDim),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(error, style: const TextStyle(fontSize: 18, color: calAmber)),
            ],
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (anyPassed)
                  CalibrationButton(
                    key: const ValueKey('calibration-use-all'),
                    autofocus: true,
                    label: m.useAllGood,
                    onPressed: () => unawaited(_useAllThatPassed()),
                  ),
                CalibrationButton(
                  key: const ValueKey('calibration-summary-done'),
                  autofocus: !anyPassed,
                  label: m.done,
                  onPressed: () => unawaited(_finishSummary()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            for (final result in _batchResults)
              Container(
                key: ValueKey('calibration-summary-${result.mode}'),
                margin: const EdgeInsets.only(bottom: 12),
                color: calPanel,
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.mode,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: calText),
                          ),
                          const SizedBox(height: 6),
                          if (result.error case final error?)
                            Text(error, style: const TextStyle(fontSize: 18, color: calAmber))
                          else ...[
                            Text(
                              '${m.greys(before: result.before!.averageGreyError.toStringAsFixed(1), after: result.after?.averageGreyError.toStringAsFixed(1) ?? '-')}'
                              '   ${m.colours(before: result.before!.averageColourError.toStringAsFixed(1), after: result.after?.averageColourError.toStringAsFixed(1) ?? '-')}',
                              style: const TextStyle(fontSize: 18, color: calText),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              result.warnings.isEmpty
                                  ? t.calibration.checks.ok
                                  : [for (final w in result.warnings) _warningTextFor(w, result)].join(' · '),
                              style: TextStyle(
                                fontSize: 16,
                                color: result.warnings.isEmpty
                                    ? calGood
                                    : (result.warnings.any((w) => w.severe) ? calAmber : calDim),
                              ),
                            ),
                            if (result.settleNote case final note?) ...[
                              const SizedBox(height: 4),
                              Text(note, style: const TextStyle(fontSize: 15, color: calDim)),
                            ],
                            if (result.reportPath case final path?) ...[
                              const SizedBox(height: 4),
                              Text(
                                t.calibration.report.saved(path: path),
                                style: const TextStyle(fontSize: 14, color: calDim),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                    if (result.measured)
                      result.used
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(m.used, style: const TextStyle(fontSize: 18, color: calGood)),
                            )
                          : CalibrationButton(
                              label: result.warnings.any((w) => w.severe) ? t.calibration.useAnyway : t.calibration.use,
                              onPressed: () => unawaited(_useResult(result)),
                            ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// [_warningText] for a mode in the summary (its own readings).
  String _warningTextFor(CalibrationWarning warning, _ModeResult result) {
    final c = t.calibration.checks;
    final before = result.before!;
    switch (warning) {
      case CalibrationWarning.afterWorse:
        return c.afterWorse(
          before: before.averageGreyError.toStringAsFixed(1),
          after: (result.after?.averageGreyError ?? 0).toStringAsFixed(1),
        );
      case CalibrationWarning.afterHigh:
        return c.afterHigh(value: (result.after?.averageGreyError ?? 0).toStringAsFixed(1));
      case CalibrationWarning.blackHigh:
        return c.blackHigh(
          black: before.black.toStringAsFixed(2),
          contrast: before.contrast.isFinite ? before.contrast.round().toString() : '∞',
        );
      case CalibrationWarning.greysNotRising:
        return c.greysNotRising;
      case CalibrationWarning.primaryOutside:
        return c.primaryOutside;
      case CalibrationWarning.notVerified:
        return c.notVerified;
      case CalibrationWarning.whiteOff:
        final white = result.readings['grey100'];
        return c.whiteOff(kelvin: white == null ? '-' : colourTemperature(xyOf(white)).round().toString());
      case CalibrationWarning.coloursWorse:
        return c.coloursWorse(
          before: before.averageColourError.toStringAsFixed(1),
          after: (result.after?.averageColourError ?? 0).toStringAsFixed(1),
        );
    }
  }

  Widget _card(String title, Widget child, {Widget? legend}) => Container(
    color: calPanel,
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600, color: calText),
              ),
            ),
            ?legend,
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );

  Widget _legend({required bool line}) {
    final after = _after != null ? t.calibration.after : t.calibration.afterPending;
    final mark = line ? '— ' : '■ ';
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$mark${t.calibration.before}   ',
            style: const TextStyle(color: calBefore),
          ),
          TextSpan(
            text: '$mark$after',
            style: const TextStyle(color: calGood),
          ),
        ],
      ),
      style: const TextStyle(fontSize: 15),
    );
  }

  Widget _number(String label, String value, {Color? colour}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 16, color: calDim)),
      const SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: colour ?? calText),
      ),
    ],
  );

  Widget _buildResult(BuildContext context) {
    final before = _before!;
    final after = _after;
    final shown = after ?? before;
    final model = _model!;
    final white = model.maxD65White;
    final presets = SettingsService.instance.read(SettingsService.pictureTuningPresets);
    const levels = [10, 20, 30, 40, 50, 60, 70, 80, 90];
    Map<int, double> gammas(CalibrationReport report) => {
      for (final g in report.greys)
        if (g.gamma != null && g.percent % 10 == 0) g.percent: g.gamma!,
    };
    Color good(double v) => v <= 1.5 ? calGood : (v <= 3 ? calAmber : calBefore);
    final sub = t.calibration.resultSub(
      meter: _meterName,
      target: _target.label,
      count: _patchCount,
      minutes: (_runTime.inSeconds / 60).ceil().clamp(1, 999),
    );
    const valueStyle = TextStyle(color: Colors.white);
    final warnings = _warnings;
    final severe = warnings.any((w) => w.severe);
    final gamut = measuredGamut(_readings);
    final whiteReading = _readings['grey100'];
    final whiteXy = whiteReading == null ? null : xyOf(whiteReading);
    final r = t.calibration.report;
    String change(double b, double? a) =>
        a == null ? b.toStringAsFixed(1) : '${b.toStringAsFixed(1)} → ${a.toStringAsFixed(1)}';
    return FocusTraversalGroup(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(64, 48, 64, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.calibration.resultTitle,
              style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w600, color: calText),
            ),
            const SizedBox(height: 6),
            Text(sub, style: const TextStyle(fontSize: 18, color: calDim)),
            const SizedBox(height: 20),
            // The checks (Amendment 4), then the choices: with a serious
            // problem "Use" becomes "Use anyway" and Discard takes the focus.
            Container(
              color: calPanel,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.calibration.checks.title,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600, color: calText),
                  ),
                  const SizedBox(height: 8),
                  if (warnings.isEmpty)
                    Text(t.calibration.checks.ok, style: const TextStyle(fontSize: 18, color: calGood))
                  else
                    for (final w in warnings)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• ${_warningText(w)}',
                          style: TextStyle(fontSize: 18, color: w.severe ? calAmber : calDim),
                        ),
                      ),
                  // Which correction this is (Amendments 11, 12).
                  const SizedBox(height: 4),
                  Text(switch (_lutKind) {
                    _LutKind.colourMap => t.calibration.builtColourMap,
                    _LutKind.greysOnly =>
                      _fellBack ? t.calibration.builtGreysOnlyFallback : t.calibration.builtGreysOnly,
                    _LutKind.matrix => t.calibration.builtMatrix,
                  }, style: const TextStyle(fontSize: 17, color: calDim)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                CalibrationButton(
                  autofocus: !severe,
                  label: severe ? t.calibration.useAnyway : t.calibration.use,
                  onPressed: () => unawaited(_use()),
                ),
                CalibrationButton(label: t.calibration.verify, onPressed: () => unawaited(_verify())),
                CalibrationButton(label: r.save, onPressed: () => unawaited(_saveReport())),
                CalibrationButton(
                  autofocus: severe,
                  label: t.calibration.discard,
                  onPressed: () => unawaited(_discard()),
                ),
              ],
            ),
            if (_reportPath case final path?) ...[
              const SizedBox(height: 10),
              Text(
                r.saved(path: path),
                style: const TextStyle(fontSize: 16, color: calDim),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _card(
                    r.gamutTitle,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GamutChart(measured: gamut, white: whiteXy),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final standard in GamutStandard.values)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    r.coverage(
                                      name: standard.label,
                                      percent: gamut == null ? '-' : gamutCoverage(gamut, standard).round().toString(),
                                    ),
                                    style: TextStyle(fontSize: 19, color: gamutChartColour(standard)),
                                  ),
                                ),
                              Text(r.measuredGamut, style: const TextStyle(fontSize: 17, color: calGood)),
                              const SizedBox(height: 14),
                              Text(r.gamutTip, style: const TextStyle(fontSize: 15, color: calDim, height: 1.4)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: _card(
                    r.changeTitle,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 40,
                          runSpacing: 18,
                          children: [
                            _number(t.calibration.avgGreys, change(before.averageGreyError, after?.averageGreyError)),
                            _number(
                              t.calibration.avgColours,
                              change(before.averageColourError, after?.averageColourError),
                            ),
                            _number(t.calibration.maxError, change(before.maxError, after?.maxError)),
                            if (whiteXy != null) ...[
                              _number(r.whitePoint, r.kelvin(value: colourTemperature(whiteXy).round())),
                              _number(r.offD65, distanceFromD65(whiteXy).toStringAsFixed(4)),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(r.deltaLegend, style: const TextStyle(fontSize: 16, color: calDim, height: 1.4)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _card(
                    t.calibration.greyError,
                    GreyErrorChart(
                      levels: levels,
                      before: [for (final l in levels) before.greyAt(l)],
                      after: [for (final l in levels) after?.greyAt(l)],
                    ),
                    legend: _legend(line: false),
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: _card(
                    t.calibration.gammaChart,
                    GammaChart(
                      target: _target.gamma.nominal,
                      before: gammas(before),
                      after: after == null ? const {} : gammas(after),
                    ),
                    legend: _legend(line: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _card(
                    t.calibration.measured,
                    Wrap(
                      spacing: 40,
                      runSpacing: 18,
                      children: [
                        _number(t.calibration.white, t.calibration.nits(value: before.white.round())),
                        _number(t.calibration.black, before.black.toStringAsFixed(3)),
                        _number(
                          t.calibration.contrast,
                          before.contrast.isFinite ? '${before.contrast.round()} : 1' : '∞',
                        ),
                        _number(
                          t.calibration.avgGreys,
                          shown.averageGreyError.toStringAsFixed(1),
                          colour: good(shown.averageGreyError),
                        ),
                        _number(
                          t.calibration.avgColours,
                          shown.averageColourError.toStringAsFixed(1),
                          colour: good(shown.averageColourError),
                        ),
                        _number(t.calibration.maxError, shown.maxError.toStringAsFixed(1)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: _card(
                    t.calibration.goesInto(name: presets.active),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${t.pictureTuning.rows.targetPeak}  '),
                          TextSpan(
                            text: t.calibration.nits(value: white.round()),
                            style: valueStyle,
                          ),
                          TextSpan(text: '\n${t.pictureTuning.rows.targetContrast}  '),
                          TextSpan(text: '${contrastValue(white, model.black.y)} : 1', style: valueStyle),
                          TextSpan(text: '\n${t.pictureTuning.rows.targetPrim} / ${t.pictureTuning.rows.targetTrc}  '),
                          TextSpan(text: _target.label, style: valueStyle),
                          TextSpan(text: '\n${t.calibration.lutFile}  '),
                          TextSpan(text: p.basename(_lutPath ?? ''), style: valueStyle),
                        ],
                      ),
                      style: const TextStyle(fontSize: 18, color: calDim, height: 1.8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// How a correction was built (auto-calibration.md Amendments 11, 12).
enum _LutKind { matrix, colourMap, greysOnly }

/// The running screen's status line and progress bar: dark grey, so it adds as
/// little light as possible while the meter reads (Amendment 13).
const Color calStatusText = Color(0xFF4A4E57);
