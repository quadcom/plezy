import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../i18n/strings.g.dart';
import '../../mpv/player/player.dart';
import '../../utils/app_logger.dart';
import '../calibration/calibration_migration.dart';
import '../calibration/calibration_store.dart';
import '../projector/projector_link.dart';
import '../settings_service.dart';
import 'picture_tuning_catalog.dart';
import 'picture_tuning_presets.dart';
import 'picture_tuning_remote.dart';

/// Applies the picture tuner's active preset to one player and lets the tuner
/// panel change the picture live (local/plans/tone-map-tuner.md, PLAN_SHA_93).
///
/// Created by the player screen only on Windows with "Advanced picture" on.
/// It still does nothing until mpv confirms the output is gpu-next, and it only
/// ever writes properties a preset (or the panel) sets: with no preset, mpv
/// keeps exactly the values Plezy and the custom config gave it.
class PictureTuningController {
  PictureTuningController({
    required this.player,
    required this.settings,
    this.itemKey,
    ProjectorLink? projector,
    this.onNotice,
  }) : projector = projector ?? ProjectorLink.instance;

  final Player player;
  final SettingsService settings;

  /// The projector's picture mode (PLAN_SHA_105): which calibration applies,
  /// and where a film's own picture mode is asked for.
  final ProjectorLink projector;

  /// Shows a short line in the player's corner (picture mode switched, not
  /// calibrated); the remote's readout when null.
  final void Function({required String label, required String value, String? note})? onNotice;

  /// The global key of the item playing now, for "Save for this film" (plan 93
  /// Amendment 3); null turns per-film settings off.
  final String? Function()? itemKey;

  static final Expando<PictureTuningController> _byPlayer = Expando('PictureTuningController');

  /// The controller attached to [player], if the tuner is on for it.
  static PictureTuningController? forPlayer(Player player) => _byPlayer[player];

  /// The controller of the player on screen now (the last one attached and not
  /// yet disposed): what a remote's picture commands act on (PLAN_SHA_104).
  static final ValueNotifier<PictureTuningController?> active = ValueNotifier(null);

  /// Bumped after every change to what is in force or saved (values applied,
  /// presets or a film's own values written), so a remote can report it.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// Bumped when values were changed from outside the side panel (a remote),
  /// so an open panel shows them instead of its own copy.
  final ValueNotifier<int> externalEdits = ValueNotifier(0);

  /// True once mpv reports vo=gpu-next; the tuner row stays hidden until then.
  final ValueNotifier<bool> available = ValueNotifier(false);

  /// The kind of picture playing now, known after the first frame of each file.
  final ValueNotifier<PictureContentType?> contentType = ValueNotifier(null);

  final List<StreamSubscription<void>> _subscriptions = [];
  bool _disposed = false;

  /// What mpv held for each tuner property before the tuner wrote anything:
  /// "not set" restores to these.
  final Map<String, String> _baseline = {};
  bool _baselineCaptured = false;

  /// The values the tuner has written and that are in force now.
  Map<String, String> _live = const {};

  int _fileGeneration = 0;
  int? _appliedGeneration;
  Future<void> _queue = Future.value();

  Map<String, String> get baseline => Map.unmodifiable(_baseline);
  Map<String, String> get liveValues => Map.unmodifiable(_live);

  PictureTuningPresets get presets => settings.read(SettingsService.pictureTuningPresets);

  Future<void> savePresets(PictureTuningPresets value) async {
    await settings.write(SettingsService.pictureTuningPresets, value);
    _bump();
  }

  PictureTuningFilmSettings get filmSettings => settings.read(SettingsService.pictureTuningFilmSettings);

  Future<void> saveFilmSettings(PictureTuningFilmSettings value) async {
    await settings.write(SettingsService.pictureTuningFilmSettings, value);
    _bump();
  }

  void _bump() {
    if (!_disposed) revision.value++;
  }

  /// The item playing now, or null when per-film settings can't apply.
  String? get currentItemKey => itemKey?.call();

  /// Whether the film playing now has its own saved values.
  bool get currentFilmHasOwnSettings => filmSettings.has(currentItemKey);

  /// Every picture mode's calibration (PLAN_SHA_105).
  ModeCalibrations get calibrations => settings.read(SettingsService.calibrationsByMode);

  /// The calibration in force for the projector's picture mode now, if any.
  ModeCalibration? get currentCalibration => calibrations.forMode(projector.pictureMode);

  /// What "Default" is for [property] when a calibration sets it
  /// (tone-map-tuner.md Amendment 5): the calibration's peak or contrast for
  /// the picture mode in force. Null when no calibration sets it; Default is
  /// then "not set" (mpv's own value).
  String? calibratedDefault(String property) =>
      calibrationFillsAutoProperties.contains(property) ? currentCalibration?.values[property] : null;

  /// What mpv shows for [property] while the tuner leaves it "not set": the
  /// value mpv held before the tuner wrote anything, with mpv's 'auto' turned
  /// into its number where that is fixed (target-peak on SDR output: 203).
  /// The first left/right from "not set" steps from here.
  String? defaultNumber(String property) {
    final base = _baseline[property];
    if (base == 'auto' && !settings.read(SettingsService.enableHDR)) return mpvSdrAutoNumbers[property] ?? base;
    return base;
  }

  /// Where Default sits on a number row: the calibrated value when a
  /// calibration sets this row, else [defaultNumber]. The first left/right
  /// from Default (or 'auto') steps from here, and the readout marks it.
  String? defaultPosition(String property) => calibratedDefault(property) ?? defaultNumber(property);

  /// The active preset's values for this content type with the picture mode's
  /// calibration laid over, then this film's own values on top: what the tuner
  /// applies when the film starts.
  Map<String, String> _savedFor(PictureContentType type, {String? mode, bool useMode = false}) => {
    ..._presetFor(type, mode: mode, useMode: useMode),
    // A film's own values never carry a LUT (older entries might).
    for (final entry in filmSettings.valuesFor(currentItemKey).entries)
      if (entry.key != calibrationLutProperty) entry.key: entry.value,
  };

  Map<String, String> _presetFor(PictureContentType type, {String? mode, bool useMode = false}) => withCalibration(
    presets.activePreset.valuesFor(type),
    calibrations.forMode(useMode ? mode : projector.pictureMode),
  );

  /// The saved look for what is playing now (type preset + this film's own).
  Map<String, String> savedValuesForCurrent() {
    final type = contentType.value;
    if (type == null) return const {};
    return _savedFor(type);
  }

  /// The active preset's values for the content playing now (with the picture
  /// mode's calibration), without this film's own values ("Forget this film's
  /// settings" goes back to these).
  Map<String, String> presetValuesForCurrent() {
    final type = contentType.value;
    if (type == null) return const {};
    return _presetFor(type);
  }

  // ---- Projector picture mode (PLAN_SHA_105) --------------------------------

  /// The picture mode whose calibration is in force now.
  String? _appliedMode;

  /// The mode the projector was in before this film asked for its own; put
  /// back when the film stops or the next item has none.
  String? _modeBeforeFilm;

  /// This film's own projector picture mode ("Save for this film"), if any.
  String? get currentFilmProjectorMode => settings.read(SettingsService.filmProjectorModes).modeFor(currentItemKey);

  /// Saves (or with null forgets) this film's own projector picture mode.
  Future<void> saveFilmProjectorMode(String? mode) async {
    final key = currentItemKey;
    if (key == null) return;
    await settings.write(
      SettingsService.filmProjectorModes,
      settings.read(SettingsService.filmProjectorModes).withFilm(key, mode),
    );
    _bump();
  }

  /// Switches the projector to [mode] now (the panel's picture mode row): the
  /// calibration follows when the projector reports it. False when it can't.
  Future<bool> switchProjectorMode(String mode) async {
    if (!projector.canSet) {
      _notice(
        label: t.pictureTuning.projector.pictureMode,
        value: mode,
        note: t.pictureTuning.projector.needsHomeAssistant,
      );
      return false;
    }
    return projector.setPictureMode(mode);
  }

  void _onProjectorChanged() {
    final mode = projector.pictureMode;
    if (mode == _appliedMode) return;
    final previous = _appliedMode;
    _appliedMode = mode;
    final type = contentType.value;
    if (_disposed || type == null || !available.value) return;
    _enqueue(() async {
      if (_disposed) return;
      final oldSaved = _savedFor(type, mode: previous, useMode: true);
      final newSaved = _savedFor(type, mode: mode, useMode: true);
      // Keep this playback's own edits; the calibration's colour properties
      // always follow the mode.
      final edits = <String, String>{
        for (final e in _live.entries)
          if (oldSaved[e.key] != e.value && !calibrationFollowsModeProperties.contains(e.key)) e.key: e.value,
      };
      final cleared = {
        for (final key in oldSaved.keys)
          if (!_live.containsKey(key) && !calibrationProperties.contains(key)) key,
      };
      final next = {...newSaved, ...edits}..removeWhere((key, _) => cleared.contains(key));
      await _applyInternal(next);
      _announceMode(mode);
      appLogger.i('Picture tuner: picture mode ${mode ?? '(unknown)'} - ${_calibrationNote(mode)}');
    });
  }

  String _calibrationNote(String? mode) => calibrations.forMode(mode) == null
      ? t.pictureTuning.projector.notCalibrated
      : t.pictureTuning.projector.calibrationApplied;

  void _announceMode(String? mode) {
    if (mode == null) return;
    _notice(label: t.pictureTuning.projector.pictureMode, value: mode, note: _calibrationNote(mode));
  }

  void _notice({required String label, required String value, String? note}) {
    final show = onNotice ?? PictureTuningRemote.instance.notice;
    show(label: label, value: value, note: note);
  }

  /// A new item started: ask for its own picture mode, or put back the mode a
  /// previous film asked to leave.
  void _applyFilmProjectorMode() {
    final wanted = currentFilmProjectorMode;
    if (wanted == null) {
      _restoreModeBeforeFilm();
      return;
    }
    if (!projector.canSet) {
      _notice(
        label: t.pictureTuning.projector.filmPictureMode,
        value: wanted,
        note: t.pictureTuning.projector.needsHomeAssistant,
      );
      return;
    }
    final now = projector.pictureMode;
    if (now == wanted) return;
    _modeBeforeFilm ??= now;
    _notice(label: t.pictureTuning.projector.filmPictureMode, value: wanted);
    unawaited(
      projector.setPictureMode(wanted).then((ok) {
        if (!ok) appLogger.w('Picture tuner: the projector did not switch to "$wanted" for this film');
      }),
    );
  }

  void _restoreModeBeforeFilm() {
    final back = _modeBeforeFilm;
    _modeBeforeFilm = null;
    if (back == null || !projector.canSet || projector.pictureMode == back) return;
    appLogger.i('Picture tuner: putting the projector back to "$back"');
    unawaited(projector.setPictureMode(back));
  }

  void attach() {
    _byPlayer[player] = this;
    active.value = this;
    unawaited(ensureCalibrationMigrated(settings));
    _appliedMode = projector.pictureMode;
    projector.state.addListener(_onProjectorChanged);
    available.addListener(_bump);
    contentType.addListener(_bump);
    _subscriptions
      ..add(player.streams.fileLoaded.listen((_) => _fileGeneration++))
      ..add(player.streams.playbackRestart.listen((_) => _onPlaybackRestart()));
    unawaited(_checkOutput());
  }

  Future<void> _checkOutput() async {
    try {
      final vo = await player.getProperty('current-vo');
      if (_disposed) return;
      available.value = vo == 'gpu-next';
      if (!available.value) {
        appLogger.i('Picture tuner: output is ${vo ?? 'unknown'}, not gpu-next; tuner hidden');
      }
    } catch (e) {
      appLogger.w('Picture tuner: could not read the video output', error: e);
    }
  }

  void _onPlaybackRestart() {
    // Seeks also restart playback; the preset is applied once per file.
    if (_appliedGeneration == _fileGeneration) return;
    final generation = _fileGeneration;
    _appliedGeneration = generation;
    _enqueue(() async {
      if (!available.value) await _checkOutput();
      if (_disposed || !available.value || generation != _fileGeneration) return;
      final type = await _detectContentType();
      if (_disposed || generation != _fileGeneration) return;
      contentType.value = type;
      _appliedMode = projector.pictureMode;
      _applyFilmProjectorMode();
      // Each new file starts from what is saved: edits made during the last
      // one were for that playback only (Amendment 3).
      final values = _savedFor(type);
      if (values.isEmpty && _live.isEmpty) return;
      await _applyInternal(values);
      final own = currentFilmHasOwnSettings ? ' + this film\'s own' : '';
      appLogger.d('Picture tuner: applied "${presets.active}"$own for ${type.name} (${values.length} values)');
    });
  }

  Future<PictureContentType> _detectContentType() async {
    final results = await Future.wait([
      _read('video-params/gamma'),
      _read('current-tracks/video/dolby-vision-profile'),
      _read('video-params/scene-max-r'),
      _read('video-params/scene-max-g'),
      _read('video-params/scene-max-b'),
    ]);
    return detectPictureContentType(gamma: results[0], dolbyVisionProfile: results[1], sceneMax: results.sublist(2));
  }

  Future<String?> _read(String property) async {
    try {
      return await player.getProperty(property);
    } catch (_) {
      return null;
    }
  }

  /// Reads a property for the panel (stats, video facts); null when mpv has none.
  Future<String?> read(String property) => _read(property);

  /// Reads what mpv holds now for every tuner row, once, before the tuner
  /// writes anything; the panel shows these as the defaults.
  Future<void> ensureBaseline() => _enqueue(_captureBaseline);

  Future<void> _captureBaseline() async {
    if (_baselineCaptured) return;
    _baselineCaptured = true;
    for (final property in pictureTuningAppliedProperties) {
      final value = await _read(property);
      if (value != null) _baseline[property] = value;
    }
  }

  /// Makes [values] the tuner's values in force: writes what changed, and puts
  /// back the baseline for anything the tuner had set that [values] leaves out.
  Future<void> applyLive(Map<String, String> values) => _enqueue(() => _applyInternal(values));

  /// [applyLive] for a change made outside the side panel (a remote): an open
  /// panel then takes these values as its edits.
  Future<void> applyExternal(Map<String, String> values) async {
    await applyLive(values);
    if (!_disposed) externalEdits.value++;
  }

  Future<void> _applyInternal(Map<String, String> values) async {
    if (_disposed) return;
    await _captureBaseline();
    final previous = _live;
    final next = <String, String>{};
    for (final property in pictureTuningAppliedProperties) {
      final value = values[property];
      if (value != null) {
        next[property] = value;
        if (previous[property] != value) await _write(property, value);
      } else if (previous.containsKey(property)) {
        // A LUT that goes away must really go (a mode without a calibration
        // never keeps another mode's correction), even if mpv's starting value
        // couldn't be read.
        final restore = _baseline[property] ?? (property == calibrationLutProperty ? '' : null);
        if (restore != null) await _write(property, restore);
      }
    }
    _live = Map.unmodifiable(next);
    _bump();
  }

  Future<void> _write(String property, String value) async {
    try {
      await player.setProperty(property, value);
    } catch (e) {
      appLogger.w('Picture tuner: mpv refused $property=$value', error: e);
    }
  }

  /// Turns mpv's live tone-curve drawing on or off (the panel's "Show curve").
  Future<void> setShowCurve(bool show) => _enqueue(() => _write(toneMappingVisualizeProperty, show ? 'yes' : 'no'));

  Future<void> _enqueue(Future<void> Function() action) {
    final next = _queue.then((_) => action()).catchError((Object e, StackTrace st) {
      appLogger.w('Picture tuner: apply failed', error: e, stackTrace: st);
    });
    _queue = next;
    return next;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    projector.state.removeListener(_onProjectorChanged);
    _restoreModeBeforeFilm();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    if (identical(_byPlayer[player], this)) _byPlayer[player] = null;
    if (identical(active.value, this)) active.value = null;
    available.dispose();
    contentType.dispose();
    revision.dispose();
    externalEdits.dispose();
  }
}
