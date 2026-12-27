import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../focus/dpad_navigator.dart';
import '../../../focus/key_event_utils.dart';
import '../../../i18n/strings.g.dart';
import '../../../services/picture_tuning/picture_tuning_catalog.dart';
import '../../../services/picture_tuning/picture_tuning_controller.dart';
import '../../../services/picture_tuning/picture_tuning_labels.dart';
import '../../../services/picture_tuning/picture_tuning_presets.dart';
import '../../../services/settings_service.dart';
import '../../../utils/dialogs.dart';
import '../../../utils/snackbar_helper.dart';
import '../../app_icon.dart';
import '../../overlay_sheet.dart';

const _panelBackground = Color(0xDB0E0F12);
const _line = Color(0x1AFFFFFF);
const _text = Color(0xFFEDEEF2);
const _dim = Color(0xFF9AA0AC);
const _amber = Color(0xFFF2B33D);
const _good = Color(0xFF5BC27A);
const _bad = Color(0xFFE5685C);

/// The picture tuner's side panel (local/plans/tone-map-tuner.md, PLAN_SHA_93):
/// a narrow strip on the right so most of the picture stays visible. Up/down
/// picks a row, left/right changes it (held = repeats), OK cycles a choice or
/// puts a number back to its default. Every change is applied at once.
///
/// Built to the 2026-12-21 mock-up, which Adrian has not reviewed yet.
class PictureTuningPanel extends StatefulWidget {
  const PictureTuningPanel({
    super.key,
    required this.controller,
    this.onCalibrate,
    this.calibrateLabel,
    this.statsInterval,
  });

  final PictureTuningController controller;

  /// Opens calibration (PLAN_SHA_95); the button is hidden while either is null.
  final VoidCallback? onCalibrate;
  final String? calibrateLabel;

  /// How often the GPU line and the dropped-frame check refresh; null turns
  /// them off (tests).
  final Duration? statsInterval;

  /// Width of the panel for a screen [width] wide: about a quarter, within
  /// reason on a small window.
  static double widthFor(double width) => (width * 0.26).clamp(360.0, 560.0).toDouble();

  @override
  State<PictureTuningPanel> createState() => PictureTuningPanelState();
}

@visibleForTesting
class PictureTuningPanelState extends State<PictureTuningPanel> {
  PictureTuningController get _controller => widget.controller;

  Map<String, String> _edits = const {};
  bool _comparingSaved = false;
  bool _showCurve = false;

  double? _gpuMs;
  double? _budgetMs;
  bool _tooHeavy = false;
  int? _lastDrops;
  int _droppingSamples = 0;
  Timer? _statsTimer;

  String? _videoFacts;
  String? _masteringFacts;

  /// The row whose help shows at the panel's foot: the focused (or hovered)
  /// one; the preset row's until something else is picked.
  String _helpProperty = 'preset';

  @visibleForTesting
  String get helpProperty => _helpProperty;

  final FocusNode _firstRowFocus = FocusNode(debugLabel: 'PictureTuningFirstRow');

  @visibleForTesting
  Map<String, String> get edits => _edits;

  PictureContentType? get _type => _controller.contentType.value;

  Map<String, String> get _saved => _controller.savedValuesForCurrent();

  @override
  void initState() {
    super.initState();
    _edits = Map.of(_controller.liveValues);
    _controller.contentType.addListener(_onContentTypeChanged);
    _controller.externalEdits.addListener(_onExternalEdits);
    _controller.projector.state.addListener(_onProjectorChanged);
    // The remote's Back only reaches the panel when focus is inside it; the
    // first row's autofocus can lose to the player underneath (plan 93
    // Amendment 2), so claim it once the panel is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasFocusInside) _firstRowFocus.requestFocus();
    });
    unawaited(_loadFacts());
    unawaited(
      _controller.ensureBaseline().then((_) {
        if (mounted) setState(() {});
      }),
    );
    final interval = widget.statsInterval;
    if (interval != null) {
      _statsTimer = Timer.periodic(interval, (_) => unawaited(_sampleStats()));
      unawaited(_sampleStats());
    }
  }

  @override
  void dispose() {
    _statsTimer?.cancel();
    _controller.contentType.removeListener(_onContentTypeChanged);
    _controller.externalEdits.removeListener(_onExternalEdits);
    _controller.projector.state.removeListener(_onProjectorChanged);
    if (_showCurve) unawaited(_controller.setShowCurve(false));
    // Leaving a comparison shows the edits again, so what stays on screen is
    // what the panel last showed as "A".
    if (_comparingSaved) unawaited(_controller.applyLive(_edits));
    _firstRowFocus.dispose();
    super.dispose();
  }

  /// The projector's picture mode changed (PLAN_SHA_105): the calibration
  /// follows in the controller; the panel shows the values now in force.
  void _onProjectorChanged() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // The controller swaps the calibration on its own queue; read after it.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (mounted) setState(() => _edits = Map.of(_controller.liveValues));
    });
  }

  /// A projector picture mode picked in the panel this playback (PLAN_SHA_105
  /// Stage 4); "Save for this film" stores it.
  String? _projectorModeEdit;

  /// Steps the projector's picture mode: the projector switches now and the
  /// mode's calibration follows.
  @visibleForTesting
  Future<void> stepProjectorMode(int delta) async {
    final modes = _controller.projector.pictureModes;
    if (modes.isEmpty) return;
    final current = _projectorModeEdit ?? _controller.projector.pictureMode;
    final index = current == null ? -1 : modes.indexOf(current);
    final next = modes[((index < 0 ? 0 : index + delta) % modes.length + modes.length) % modes.length];
    setState(() => _projectorModeEdit = next);
    await _controller.switchProjectorMode(next);
    if (mounted) setState(() {});
  }

  /// A remote changed the picture while the panel is open (PLAN_SHA_104):
  /// show its values as the edits.
  void _onExternalEdits() {
    if (!mounted) return;
    setState(() {
      _edits = Map.of(_controller.liveValues);
      _comparingSaved = false;
    });
  }

  void _onContentTypeChanged() {
    if (!mounted) return;
    setState(() {
      _edits = Map.of(_controller.liveValues);
      _comparingSaved = false;
    });
    unawaited(_loadFacts());
  }

  Future<void> _loadFacts() async {
    final c = _controller;
    final w = await c.read('video-params/w');
    final h = await c.read('video-params/h');
    final fps = await c.read('container-fps');
    final maxLuma = await c.read('video-params/max-luma');
    final maxCll = await c.read('video-params/max-cll');
    if (!mounted) return;
    final parts = <String>[];
    if (w != null && h != null) parts.add('$w×$h');
    final fpsValue = double.tryParse(fps ?? '');
    if (fpsValue != null && fpsValue > 0) parts.add(fpsValue.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), ''));
    final mastering = <String>[];
    final luma = double.tryParse(maxLuma ?? '');
    if (luma != null && luma > 0 && _type != PictureContentType.sdr) {
      mastering.add(t.pictureTuning.mastered(nits: luma.round().toString()));
    }
    final cll = double.tryParse(maxCll ?? '');
    if (cll != null && cll > 0) mastering.add(t.pictureTuning.maxCll(value: cll.round().toString()));
    setState(() {
      _videoFacts = parts.isEmpty ? null : parts.join(' · ');
      _masteringFacts = mastering.isEmpty ? null : mastering.join(' · ');
    });
  }

  Future<void> _sampleStats() async {
    final c = _controller;
    final count = int.tryParse(await c.read('vo-passes/fresh/count') ?? '');
    double? gpuMs;
    if (count != null && count > 0) {
      var totalNs = 0.0;
      for (var i = 0; i < count; i++) {
        totalNs += double.tryParse(await c.read('vo-passes/fresh/$i/avg') ?? '') ?? 0;
      }
      gpuMs = totalNs / 1e6;
    }
    final fps =
        double.tryParse(await c.read('estimated-vf-fps') ?? '') ?? double.tryParse(await c.read('container-fps') ?? '');
    final dropped = int.tryParse(await c.read('frame-drop-count') ?? '') ?? 0;
    final delayed = int.tryParse(await c.read('vo-delayed-frame-count') ?? '') ?? 0;
    if (!mounted) return;
    final drops = dropped + delayed;
    final last = _lastDrops;
    _lastDrops = drops;
    if (last != null && drops - last >= 3) {
      _droppingSamples++;
    } else if (last != null) {
      _droppingSamples = 0;
    }
    setState(() {
      _gpuMs = gpuMs;
      _budgetMs = fps != null && fps > 0 ? 1000 / fps : null;
      if (_droppingSamples >= 3) _tooHeavy = true;
    });
  }

  // ---- Changing values -----------------------------------------------------

  Future<void> _setValue(String property, String? value) async {
    final next = Map<String, String>.of(_edits);
    if (value == null) {
      next.remove(property);
    } else {
      next[property] = value;
    }
    setState(() {
      _edits = next;
      _comparingSaved = false;
      _tooHeavy = false;
      _droppingSamples = 0;
    });
    await _controller.applyLive(next);
  }

  /// Left/right (Amendment 5): a number row stops at its lowest and highest
  /// number and never steps onto Default or 'auto'; from those, the first step
  /// starts next to where Default sits.
  @visibleForTesting
  Future<void> stepRow(PictureTuningRow row, int delta) => _setValue(
    row.property,
    row.step(_edits[row.property], delta, baseline: _controller.defaultPosition(row.property)),
  );

  /// OK: a choice row cycles; a number row goes back to Default (the
  /// calibrated value when a calibration sets it), and from Default to 'auto'
  /// where the row has it.
  @visibleForTesting
  Future<void> activateRow(PictureTuningRow row) => _setValue(
    row.property,
    row.activate(_edits[row.property], defaultValue: _controller.calibratedDefault(row.property)),
  );

  /// Whether [row] shows its Default: "not set", or the calibration's own value.
  bool _atDefault(PictureTuningRow row) {
    final value = _edits[row.property];
    return value == null || value == _controller.calibratedDefault(row.property);
  }

  Future<void> _stepPreset(int delta) async {
    final presets = _controller.presets;
    final names = presets.names;
    final index = names.indexOf(presets.active);
    final next = names[(index + delta) % names.length];
    if (next == presets.active) return;
    await _controller.savePresets(presets.withActive(next));
    final type = _type;
    final values = type == null ? const <String, String>{} : _controller.presets.activePreset.valuesFor(type);
    setState(() {
      _edits = Map.of(values);
      _comparingSaved = false;
    });
    await _controller.applyLive(values);
  }

  Future<void> _toggleCompare() async {
    final showSaved = !_comparingSaved;
    setState(() => _comparingSaved = showSaved);
    await _controller.applyLive(showSaved ? _saved : _edits);
  }

  Future<void> _toggleCurve() async {
    setState(() => _showCurve = !_showCurve);
    await _controller.setShowCurve(_showCurve);
  }

  Future<void> _resetAll() => _replaceEdits(const {});

  Future<void> _replaceEdits(Map<String, String> values) async {
    setState(() {
      _edits = Map.of(values);
      _comparingSaved = false;
    });
    await _controller.applyLive(values);
  }

  @visibleForTesting
  Future<void> save() async {
    final type = _type;
    if (type == null) return;
    final presets = _controller.presets;
    await _controller.savePresets(presets.withPreset(presets.active, presets.activePreset.withValues(type, _edits)));
    if (!mounted) return;
    setState(() {});
    showSuccessSnackBar(context, t.pictureTuning.saved(name: presets.active));
  }

  Future<void> _saveAs() async {
    final type = _type;
    if (type == null) return;
    final name = await showTextInputDialog(
      context,
      title: t.pictureTuning.saveAsTitle,
      labelText: t.pictureTuning.presetName,
    );
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty || !mounted) return;
    final presets = _controller.presets;
    final existing = presets.presets[trimmed] ?? const PictureTuningPreset();
    await _controller.savePresets(presets.withPreset(trimmed, existing.withValues(type, _edits)).withActive(trimmed));
    if (!mounted) return;
    setState(() {});
    showSuccessSnackBar(context, t.pictureTuning.saved(name: trimmed));
    OverlaySheetController.maybeOf(context)?.refocus();
  }

  /// Stores what is on screen now for this film only; it comes back every time
  /// this film plays, over its content-type preset (plan 93 Amendment 3).
  /// Never added to the preset list.
  @visibleForTesting
  Future<void> saveForFilm() async {
    final key = _controller.currentItemKey;
    if (_type == null || key == null) return;
    final keep = filmValuesToKeep(_edits, _controller.presetValuesForCurrent());
    await _controller.saveFilmSettings(
      keep.isEmpty ? _controller.filmSettings.without(key) : _controller.filmSettings.withFilm(key, keep),
    );
    // A picture mode picked this playback goes with the film (PLAN_SHA_105).
    final mode = _projectorModeEdit;
    if (mode != null) await _controller.saveFilmProjectorMode(mode);
    if (!mounted) return;
    setState(() {});
    showSuccessSnackBar(context, t.pictureTuning.savedForFilm);
  }

  /// Drops this film's own values and shows its content-type preset again.
  @visibleForTesting
  Future<void> forgetFilm() async {
    final key = _controller.currentItemKey;
    if (key == null) return;
    await _controller.saveFilmSettings(_controller.filmSettings.without(key));
    await _controller.saveFilmProjectorMode(null);
    _projectorModeEdit = null;
    await _replaceEdits(_controller.presetValuesForCurrent());
    if (!mounted) return;
    showSuccessSnackBar(context, t.pictureTuning.forgotFilm);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hasFocusInside) _firstRowFocus.requestFocus();
    });
  }

  // ---- Leaving -------------------------------------------------------------

  void _close() => OverlaySheetController.maybeOf(context)?.close();

  bool get _hasFocusInside {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused != null && focused.findAncestorStateOfType<PictureTuningPanelState>() == this;
  }

  /// Close and Back just close: whatever is on screen stays for the rest of
  /// this playback and is gone when it stops (Adrian, 2026-12-22, Amendment 3).
  /// Saving is only ever the Save buttons.
  void _onBack() {
    // A comparison showing the saved look goes back to the edits first, so the
    // picture that stays is the one the user tuned (dispose does the write).
    if (_comparingSaved) setState(() => _comparingSaved = false);
    _close();
  }

  KeyEventResult _handlePanelKey(FocusNode _, KeyEvent event) {
    if (event.logicalKey.isBackKey) return handleBackKeyAction(event, _onBack);
    return KeyEventResult.ignored;
  }

  // ---- Labels --------------------------------------------------------------

  String _typeLabel(PictureContentType type) => pictureTuningTypeLabel(type);

  static String groupLabel(PictureTuningGroup group) => pictureTuningGroupLabel(group);

  static String rowLabel(String property) => pictureTuningRowLabel(property);

  /// The help line for [property] ("preset" for the preset row): what it
  /// changes on screen, when to touch it and a safe start (Amendment 1).
  @visibleForTesting
  static String helpText(String property) {
    final help = t.pictureTuning.help;
    return switch (property) {
      'preset' => help.preset,
      'projector-mode' => t.pictureTuning.projector.help,
      'target-peak' => help.targetPeak,
      'target-contrast' => help.targetContrast,
      'target-prim' => help.targetPrim,
      'target-trc' => help.targetTrc,
      'tone-mapping' => help.toneMapping,
      'tone-mapping-param' => help.toneMappingParam,
      'hdr-compute-peak' => help.hdrComputePeak,
      'hdr-peak-percentile' => help.hdrPeakPercentile,
      'hdr-peak-decay-rate' => help.hdrPeakDecayRate,
      'hdr-scene-threshold-low' => help.hdrSceneThresholdLow,
      'hdr-scene-threshold-high' => help.hdrSceneThresholdHigh,
      'hdr-contrast-recovery' => help.hdrContrastRecovery,
      'hdr-contrast-smoothness' => help.hdrContrastSmoothness,
      'gamut-mapping-mode' => help.gamutMappingMode,
      'deband' => help.deband,
      'deband-iterations' => help.debandIterations,
      'deband-threshold' => help.debandThreshold,
      'brightness' => help.brightness,
      'contrast' => help.contrast,
      'saturation' => help.saturation,
      'gamma' => help.gamma,
      _ => '',
    };
  }

  void _showHelp(String property) {
    if (_helpProperty == property || !mounted) return;
    setState(() => _helpProperty = property);
  }

  String _valueText(PictureTuningRow row) => pictureTuningValueText(
    row,
    _edits[row.property],
    defaultNumber: _controller.defaultNumber(row.property),
    calibrated: _controller.calibratedDefault(row.property),
  );

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final presets = _controller.presets;
    final saved = _saved;
    final type = _type;
    final itemKey = _controller.currentItemKey;
    final filmHasOwn = _controller.currentFilmHasOwnSettings;

    final rows = <Widget>[];
    rows.add(_GroupHeader(label: t.pictureTuning.preset));
    rows.add(
      _TunerRow(
        focusNode: _firstRowFocus,
        autofocus: true,
        label: t.pictureTuning.preset,
        value: type == null ? presets.active : '${presets.active} · ${_typeLabel(type)}',
        changed: false,
        onStep: (delta) => unawaited(_stepPreset(delta)),
        onActivate: () => unawaited(_stepPreset(1)),
        onHighlight: () => _showHelp('preset'),
      ),
    );
    // The projector's picture mode, when Home Assistant reports one
    // (PLAN_SHA_105 Stage 4): switching it brings that mode's calibration.
    final projectorModes = _controller.projector.pictureModes;
    if (projectorModes.isNotEmpty) {
      final current = _controller.projector.pictureMode;
      final filmMode = _controller.currentFilmProjectorMode;
      final calibrated = _controller.currentCalibration != null;
      rows.add(
        _TunerRow(
          key: const ValueKey('picture-tuning-projector-mode'),
          label: t.pictureTuning.projector.rowLabel,
          // The mode's name; dimmed when that mode has no calibration.
          value: current ?? '-',
          dimValue: !calibrated,
          changed: _projectorModeEdit != null && _projectorModeEdit != filmMode,
          onStep: (delta) => unawaited(stepProjectorMode(delta)),
          onActivate: () => unawaited(stepProjectorMode(1)),
          onHighlight: () => _showHelp('projector-mode'),
        ),
      );
    }
    rows.add(_GroupHeader(label: t.pictureTuning.mostUseful));
    var advancedStarted = false;
    PictureTuningGroup? group;
    for (final row in pictureTuningRowsInPanelOrder) {
      final mostUseful = pictureTuningMostUseful.contains(row.property);
      if (!mostUseful) {
        if (!advancedStarted) {
          advancedStarted = true;
          rows.add(_GroupHeader(label: t.pictureTuning.advanced, top: 20));
        }
        if (row.group != group) {
          group = row.group;
          rows.add(_GroupHeader(label: groupLabel(row.group), minor: true));
        }
      }
      rows.add(
        _TunerRow(
          key: ValueKey('picture-tuning-${row.property}'),
          label: rowLabel(row.property),
          value: _valueText(row),
          dimValue: _atDefault(row),
          changed: _edits[row.property] != saved[row.property],
          onStep: (delta) => unawaited(stepRow(row, delta)),
          onActivate: () => unawaited(activateRow(row)),
          onHighlight: () => _showHelp(row.property),
        ),
      );
    }

    final outputHdr = _controller.settings.read(SettingsService.enableHDR);

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handlePanelKey,
      child: Container(
        width: PictureTuningPanel.widthFor(size.width),
        height: size.height,
        decoration: const BoxDecoration(
          color: _panelBackground,
          border: Border(left: BorderSide(color: _line)),
        ),
        child: DefaultTextStyle(
          style: const TextStyle(color: _text, fontSize: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 14, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.pictureTuning.title,
                        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
                      ),
                    ),
                    // A way out besides Save (plan 93 Amendment 2); it keeps the
                    // edits for this playback only (Amendment 3).
                    _PanelButton(
                      key: const ValueKey('picture-tuning-close'),
                      label: t.common.close,
                      icon: Symbols.close_rounded,
                      onPressed: () async => _onBack(),
                    ),
                  ],
                ),
              ),
              _Meta(
                chips: [if (type != null) _typeLabel(type), ?_videoFacts],
                hdrChip: type != null && type != PictureContentType.sdr,
                lines: [
                  if (type == null) t.pictureTuning.waiting,
                  ?_masteringFacts,
                  outputHdr ? t.pictureTuning.outputHdr : t.pictureTuning.outputSdr,
                  if (outputHdr) t.pictureTuning.hdrHintNote,
                ],
              ),
              Expanded(
                child: FocusTraversalGroup(
                  child: ListView(padding: const EdgeInsets.symmetric(vertical: 6), children: rows),
                ),
              ),
              Container(
                key: const ValueKey('picture-tuning-help'),
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: _line)),
                ),
                alignment: Alignment.topLeft,
                child: Text(helpText(_helpProperty), style: const TextStyle(color: _text, fontSize: 14, height: 1.35)),
              ),
              if (_gpuMs != null && _budgetMs != null) _GpuLine(usedMs: _gpuMs!, budgetMs: _budgetMs!),
              if (_tooHeavy)
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
                  child: Text(t.pictureTuning.tooHeavy, style: const TextStyle(color: _bad, fontSize: 14)),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                child: Text(
                  _comparingSaved ? t.pictureTuning.showingSaved : t.pictureTuning.showingEdits,
                  style: const TextStyle(color: _dim, fontSize: 14),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: _line)),
                ),
                child: FocusTraversalGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (filmHasOwn) ...[
                        Text(
                          t.pictureTuning.filmHasOwn,
                          key: const ValueKey('picture-tuning-film-own'),
                          style: const TextStyle(color: _amber, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _PanelButton(
                            label: t.pictureTuning.compare,
                            onPressed: _toggleCompare,
                            active: _comparingSaved,
                          ),
                          _PanelButton(label: t.pictureTuning.showCurve, onPressed: _toggleCurve, active: _showCurve),
                          _PanelButton(
                            label: t.pictureTuning.save,
                            primary: true,
                            onPressed: type == null ? null : save,
                          ),
                          _PanelButton(label: t.pictureTuning.saveAs, onPressed: type == null ? null : _saveAs),
                          if (itemKey != null)
                            _PanelButton(
                              key: const ValueKey('picture-tuning-save-film'),
                              label: t.pictureTuning.saveForFilm,
                              onPressed: type == null ? null : saveForFilm,
                            ),
                          if (filmHasOwn)
                            _PanelButton(
                              key: const ValueKey('picture-tuning-forget-film'),
                              label: t.pictureTuning.forgetFilm,
                              onPressed: forgetFilm,
                            ),
                          _PanelButton(label: t.pictureTuning.reset, onPressed: _resetAll),
                          if (widget.onCalibrate case final onCalibrate?)
                            if (widget.calibrateLabel case final label?)
                              _PanelButton(label: label, onPressed: () async => onCalibrate()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
                child: Text(t.pictureTuning.okResetsHint, style: const TextStyle(color: _dim, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.chips, required this.hdrChip, required this.lines});

  final List<String> chips;
  final bool hdrChip;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chips.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (var i = 0; i < chips.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    color: i == 0 && hdrChip ? const Color(0xFF3B2F12) : const Color(0xFF2A2E37),
                    child: Text(
                      chips[i],
                      style: TextStyle(fontSize: 13, color: i == 0 && hdrChip ? _amber : Colors.white),
                    ),
                  ),
              ],
            ),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(line, style: const TextStyle(color: _dim, fontSize: 14)),
            ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, this.minor = false, this.top = 12});

  final String label;

  /// A group inside "Advanced": smaller and indented.
  final bool minor;
  final double top;

  @override
  Widget build(BuildContext context) {
    if (minor) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(30, 8, 22, 2),
        child: Text(label, style: const TextStyle(color: _dim, fontSize: 12)),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(22, top, 22, 4),
      child: Text(label.toUpperCase(), style: const TextStyle(color: _dim, fontSize: 12, letterSpacing: 1)),
    );
  }
}

/// One tuner row: label, ‹ value ›. Left/right step, OK activates; held keys
/// repeat through the platform's key repeat.
class _TunerRow extends StatefulWidget {
  const _TunerRow({
    super.key,
    required this.label,
    required this.value,
    required this.changed,
    required this.onStep,
    required this.onActivate,
    this.dimValue = false,
    this.focusNode,
    this.autofocus = false,
    this.onHighlight,
  });

  final String label;
  final String value;
  final bool changed;
  final bool dimValue;
  final ValueChanged<int> onStep;
  final VoidCallback onActivate;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Focus or mouse hover reached the row: the panel shows its help.
  final VoidCallback? onHighlight;

  @override
  State<_TunerRow> createState() => _TunerRowState();
}

class _TunerRowState extends State<_TunerRow> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key.isLeftKey || key.isRightKey) {
      widget.onStep(key.isLeftKey ? -1 : 1);
      return KeyEventResult.handled;
    }
    if (key.isSelectKey) {
      if (event is KeyDownEvent) widget.onActivate();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final arrowColor = _focused ? Colors.white : const Color(0xFF5F6672);
    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      onFocusChange: (focused) {
        setState(() => _focused = focused);
        if (focused) widget.onHighlight?.call();
      },
      child: MouseRegion(
        onEnter: (_) => widget.onHighlight?.call(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onActivate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
            decoration: BoxDecoration(
              color: _focused ? const Color(0x1FFFFFFF) : null,
              border: Border(left: BorderSide(color: _focused ? Colors.white : Colors.transparent, width: 4)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: widget.label,
                      children: [
                        if (widget.changed)
                          const TextSpan(
                            text: ' •',
                            style: TextStyle(color: _amber),
                          ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.onStep(-1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('‹', style: TextStyle(color: arrowColor, fontSize: 18)),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 110),
                  child: Text(
                    widget.value,
                    textAlign: TextAlign.right,
                    style: TextStyle(color: widget.dimValue ? _dim : _text),
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.onStep(1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('›', style: TextStyle(color: arrowColor, fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PanelButton extends StatefulWidget {
  const _PanelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.active = false,
    this.icon,
  });

  final String label;

  /// Shown instead of [label], which then only names the button for screen readers.
  final IconData? icon;
  final Future<void> Function()? onPressed;
  final bool primary;
  final bool active;

  @override
  State<_PanelButton> createState() => _PanelButtonState();
}

class _PanelButtonState extends State<_PanelButton> {
  bool _focused = false;

  void _press() {
    final onPressed = widget.onPressed;
    if (onPressed != null) unawaited(onPressed());
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final Color background;
    final Color foreground;
    if (_focused) {
      background = Colors.white;
      foreground = Colors.black;
    } else if (widget.primary) {
      background = const Color(0xFFE9E9EA);
      foreground = Colors.black;
    } else {
      background = const Color(0xFF262A32);
      foreground = widget.active ? _amber : _text;
    }
    return Focus(
      canRequestFocus: enabled,
      onKeyEvent: (_, event) => handleOneShotSelect(event, _press),
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: GestureDetector(
        onTap: enabled ? _press : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            color: background,
            child: switch (widget.icon) {
              final icon? => Semantics(
                label: widget.label,
                button: true,
                excludeSemantics: true,
                child: AppIcon(icon, size: 20, color: foreground),
              ),
              null => Text(widget.label, style: TextStyle(color: foreground, fontSize: 15)),
            },
          ),
        ),
      ),
    );
  }
}

class _GpuLine extends StatelessWidget {
  const _GpuLine({required this.usedMs, required this.budgetMs});

  final double usedMs;
  final double budgetMs;

  @override
  Widget build(BuildContext context) {
    final fraction = (usedMs / budgetMs).clamp(0.0, 1.0);
    final color = fraction > 0.85 ? _bad : (fraction > 0.6 ? _amber : _good);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.pictureTuning.gpuPerFrame, style: const TextStyle(color: _dim, fontSize: 14)),
              ),
              Text(
                t.pictureTuning.gpuTime(used: usedMs.toStringAsFixed(1), budget: budgetMs.toStringAsFixed(1)),
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            height: 6,
            color: const Color(0xFF2A2E37),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              child: Container(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
