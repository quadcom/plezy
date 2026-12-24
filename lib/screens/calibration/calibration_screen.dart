import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../focus/dpad_navigator.dart';
import '../../i18n/strings.g.dart';
import '../../services/calibration/calibration_math.dart';
import '../../services/calibration/calibration_meter.dart';
import '../../services/calibration/calibration_patches.dart';
import '../../services/calibration/calibration_remote.dart';
import '../../services/calibration/calibration_report.dart';
import '../../services/calibration/calibration_run.dart';
import '../../services/calibration/calibration_store.dart';
import '../../services/settings_service.dart';
import '../../utils/app_logger.dart';
import '../../utils/snackbar_helper.dart';
import 'calibration_checklist.dart';
import 'calibration_environment.dart';
import 'calibration_widgets.dart';
import '../../widgets/screensaver/idle_screensaver_inhibit.dart';

enum _Stage { checklist, setup, running, result }

enum _Phase { install, aim, measure, verify }

/// Projector calibration (local/plans/auto-calibration.md, PLAN_SHA_95): set-up,
/// measuring and result, built to the unreviewed 2026-12-21 mock-up. Windows,
/// from the picture tuner's Calibrate button or Settings > Video playback.
///
/// Nothing is written to a preset until "Use this calibration" is pressed.
class CalibrationScreen extends StatefulWidget {
  const CalibrationScreen({super.key, this.environment, this.allowSimulated, this.remote});

  final CalibrationEnvironment? environment;

  /// The calibration's talk with Home Assistant (Amendment 9); tests inject one.
  final CalibrationRemote? remote;

  /// Offer the simulated meter; null = only when "Save log to file" (the
  /// developer switch) is on.
  final bool? allowSimulated;

  static Route<void> route() => MaterialPageRoute(builder: (_) => const CalibrationScreen());

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  late final CalibrationEnvironment _env = widget.environment ?? AppCalibrationEnvironment();
  late final CalibrationRemote _remote = widget.remote ?? CalibrationRemote.instance;

  _Stage _stage = _Stage.checklist;
  bool _checkingMeter = false;
  _Phase _phase = _Phase.measure;

  // Set-up choices.
  List<SpotreadPort> _meters = const [];
  bool _searching = false;
  int _meterIndex = 0;
  CalibrationPrimaries _primaries = CalibrationPrimaries.bt709;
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
    final last = SettingsService.instance.read(SettingsService.lastCalibration);
    if (last != null) {
      final parts = last.target.split('|');
      _primaries = CalibrationPrimaries.tryParse(parts.first) ?? _primaries;
      if (parts.length > 1) _gamma = CalibrationGamma.tryParse(parts[1]) ?? _gamma;
    }
    // Home Assistant turns the projector's laser dimming off for the run and
    // puts it back when this screen closes (Amendment 9).
    _remote.begin();
    unawaited(_refreshTool());
  }

  @override
  void dispose() {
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
    if (mounted) setState(() => _stage = _Stage.setup);
  }

  // ---- running ----

  Future<void> _start() async {
    final choices = _meterChoices;
    if (choices.isEmpty && _toolReady == true) {
      setState(() => _error = t.calibration.meterNone);
      return;
    }
    setState(() {
      _error = null;
      _stage = _Stage.running;
      _progress = null;
      _aim = null;
      _before = null;
      _after = null;
      _afterReadings = const {};
    });
    final simulated = _simulatedChosen;
    try {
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
      final meter = port == null ? SimulatedMeter() : _env.meter(port);
      _meterPort = port;
      _meterName = port?.name ?? t.calibration.meterSimulated;
      _target = CalibrationTarget(primaries: _primaries, gamma: _gamma);
      _started = DateTime.now();

      // Wait for Home Assistant's answer about laser dimming (at most 10 s)
      // and let the laser settle before the first reading (Amendment 9).
      _remote.update(CalibrationRemoteState.measuring);
      await _remote.readyToMeasure();
      if (!mounted) return;

      final stage = _simulatedChosen ? FlutterPatchStage() : await _env.openStage(_target);
      if (!mounted) {
        await stage.close();
        return;
      }
      final runner = CalibrationRunner(meter: meter, display: stage, log: appLogger.d);
      setState(() {
        _patchStage = stage;
        _runner = runner;
        _phase = _Phase.aim;
      });

      final aim = await runner.aimCheck();
      if (!mounted) return;
      setState(() {
        _aim = aim;
        _phase = _Phase.measure;
      });

      final patches = _set.patches;
      final readings = await runner.measure(
        patches,
        aim.windowPercent.toDouble(),
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      await _closeStage();
      if (!mounted) return;

      final model = fitDisplay(patches, readings);
      final before = CalibrationReport.evaluate(patches, readings, _target);
      if (model == null || before == null) throw MeterException(t.calibration.noModel);
      final stamp = DateTime.now().toIso8601String().replaceAll(RegExp(r'[^0-9]'), '').substring(0, 12);
      final lutPath = await _env.saveLut(
        'calibration-${_target.primaries.name}-${_target.gamma.name}-$stamp.cube',
        buildCubeLut(model, _target, title: 'Plezy calibration $stamp'),
      );
      if (!mounted) return;
      setState(() {
        _model = model;
        _lutPath = lutPath;
        _before = before;
        _readings = readings;
        _reportPath = null;
        _patchCount = patches.length + aimWindowSizes.length + 3;
        _runTime = DateTime.now().difference(_started!);
        _stage = _Stage.result;
        _runner = null;
      });
      // Verify runs by default (Amendment 4): the result then shows what the
      // correction really does before "Use" is offered.
      await _verify();
    } on CalibrationCancelled {
      await _closeStage();
      if (mounted) setState(() => _stage = _Stage.setup);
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
    }
  }

  Future<void> _verify() async {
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
    try {
      final meter = port == null ? SimulatedMeter() : _env.meter(port);
      final stage = simulated ? FlutterPatchStage() : await _env.openStage(_target, lutPath: lut);
      if (!mounted) {
        await stage.close();
        return;
      }
      final white = model.maxD65White;
      final runner = CalibrationRunner(meter: meter, display: stage, log: appLogger.d)
        ..appliedCorrection = simulated ? (rgb) => correctSignal(model, _target, rgb, white: white) : null;
      setState(() {
        _patchStage = stage;
        _runner = runner;
      });
      final patches = PatchSet.verify.patches;
      final readings = await runner.measure(
        patches,
        (_aim?.windowPercent ?? 25).toDouble(),
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      await _closeStage();
      if (!mounted) return;
      setState(() {
        _after = CalibrationReport.evaluate(patches, readings, _target);
        _afterReadings = readings;
        _reportPath = null;
        _stage = _Stage.result;
        _runner = null;
      });
    } on CalibrationCancelled {
      await _closeStage();
      if (mounted) setState(() => _stage = _Stage.result);
    } catch (e) {
      appLogger.w('Calibration verify stopped', error: e);
      await _closeStage();
      if (mounted) {
        setState(() => _stage = _Stage.result);
        showErrorSnackBar(context, t.calibration.stopped(error: e.toString()));
      }
    }
  }

  Future<void> _closeStage() async {
    final stage = _patchStage;
    _patchStage = null;
    if (stage != null) await stage.close();
  }

  void _cancelRun() => _runner?.cancel();

  Future<void> _use() async {
    final model = _model;
    final lut = _lutPath;
    final before = _before;
    if (model == null || lut == null || before == null) return;
    final settings = SettingsService.instance;
    final presets = settings.read(SettingsService.pictureTuningPresets);
    final white = model.maxD65White;
    await settings.write(
      SettingsService.pictureTuningPresets,
      applyCalibration(presets, target: _target, white: white, black: model.black.y, lutPath: lut),
    );
    await settings.write(
      SettingsService.lastCalibration,
      CalibrationSummary(
        date: DateTime.now(),
        meter: _meterName,
        target: '${_target.primaries.name}|${_target.gamma.name}',
        white: white,
        black: model.black.y,
        averageError: (_after ?? before).averageGreyError,
        lutPath: lut,
        preset: presets.active,
      ),
    );
    if (!mounted) return;
    showSuccessSnackBar(context, t.calibration.saved(name: presets.active));
    Navigator.of(context).pop();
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

  Future<void> _saveReport() async {
    if (_before == null) return;
    final stamp = (_started ?? DateTime.now()).toIso8601String().replaceAll(RegExp(r'[^0-9]'), '').substring(0, 12);
    try {
      final data = _reportData();
      final path = await _env.saveReport('calibration-report-$stamp.html', buildCalibrationReportHtml(data));
      await _env.saveReport('calibration-readings-$stamp.csv', buildCalibrationReadingsCsv(data));
      if (!mounted) return;
      setState(() => _reportPath = path);
      showSuccessSnackBar(context, t.calibration.report.saved(path: path));
    } catch (e) {
      appLogger.w('Calibration: report not saved', error: e);
      if (mounted) showErrorSnackBar(context, t.calibration.stopped(error: e.toString()));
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
      setState(() => _stage = _Stage.checklist);
    }
    return KeyEventResult.handled;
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
            setState(() => _stage = _Stage.checklist);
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
              projectorStatus: _remote.status,
            ),
            _Stage.setup => _buildSetup(context),
            _Stage.running => _buildRunning(context),
            _Stage.result => _buildResult(context),
          },
        ),
      ),
    );
  }

  String _setLabel(PatchSet set) {
    final name = set == PatchSet.full ? t.calibration.setFull : t.calibration.setQuick;
    return t.calibration.setSummary(
      name: name,
      count: set.patches.length,
      minutes: set.estimate.inMinutes.clamp(1, 999),
    );
  }

  T _cycle<T>(List<T> values, T current, int delta) => values[(values.indexOf(current) + delta) % values.length];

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
                      label: t.calibration.patchSet,
                      value: _setLabel(_set),
                      onStep: (d) => setState(() => _set = _set == PatchSet.quick ? PatchSet.full : PatchSet.quick),
                    ),
                    const SizedBox(height: 36),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        CalibrationButton(label: t.calibration.start, onPressed: () => unawaited(_start())),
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
                    CalibrationTip(text: t.calibration.tipWarm, warn: true),
                    CalibrationTip(text: t.calibration.tipProjector, warn: true),
                    CalibrationTip(text: toolLine, warn: _toolReady != true),
                    const SizedBox(height: 32),
                    Text(
                      t.calibration.lastCalibration,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: calText),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      last == null
                          ? t.calibration.noneYet
                          : t.calibration.lastSummary(
                              date: last.date.toLocal().toIso8601String().substring(0, 10),
                              deltaE: last.averageError.toStringAsFixed(1),
                              nits: last.white.round(),
                            ),
                      style: const TextStyle(fontSize: 19, color: calDim),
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
    const style = TextStyle(fontSize: 17, color: Color(0xFF8A8F99));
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
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 64,
              color: const Color(0x99000000),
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
                      backgroundColor: calLine,
                      color: const Color(0xFFBFC3CA),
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
