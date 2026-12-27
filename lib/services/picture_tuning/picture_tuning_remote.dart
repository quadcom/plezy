import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../i18n/strings.g.dart';
import '../../utils/app_logger.dart';
import '../settings_service.dart';
import 'picture_tuning_catalog.dart';
import 'picture_tuning_controller.dart';
import 'picture_tuning_labels.dart';
import 'picture_tuning_presets.dart';

/// What the corner readout shows for the last remote change (PLAN_SHA_104).
@immutable
class PictureTuningReadout {
  const PictureTuningReadout({
    required this.serial,
    required this.label,
    required this.value,
    this.group,
    this.fraction,
    this.defaultFraction,
    this.note,
  });

  /// Grows with every change, so the readout restarts its fade even when the
  /// text is the same (a step at the end of a range).
  final int serial;
  final String? group;
  final String label;
  final String value;

  /// Where the value sits in its row's range, 0..1; null for a choice row.
  final double? fraction;

  /// Where the default (what mpv held before the tuner) sits, for a tick.
  final double? defaultFraction;
  final String? note;
}

/// The picture tuner over the companion remote (PLAN_SHA_104): Home Assistant
/// reads and changes the tuner of the film playing now without the side panel.
///
/// Requests arrive as `pictureTuning` commands (`{op, id?, ...}`); every
/// request is answered, and every change from anywhere (remote or panel) is
/// pushed, as a `pictureTuningState` through [send]. Edits behave like the
/// panel's: they last for this playback until "Save for this film" or a preset
/// save. Set/step requests are coalesced for [debounce] before mpv gets them.
class PictureTuningRemote {
  PictureTuningRemote({
    ValueListenable<PictureTuningController?>? source,
    this.debounce = const Duration(milliseconds: 100),
    this.pushThrottle = const Duration(milliseconds: 250),
    bool Function()? tunerEnabled,
  }) : _source = source ?? PictureTuningController.active,
       _tunerEnabled = tunerEnabled ?? _defaultTunerEnabled {
    _source.addListener(_onSourceChanged);
    _onSourceChanged();
  }

  static final PictureTuningRemote instance = PictureTuningRemote();

  static bool _defaultTunerEnabled() => SettingsService.instanceOrNull?.read(SettingsService.advancedPicture) ?? false;

  final ValueListenable<PictureTuningController?> _source;
  final bool Function() _tunerEnabled;
  final Duration debounce;
  final Duration pushThrottle;

  /// Sends a `pictureTuningState` payload to the connected remote; null when
  /// nobody is wired (the receiving screen sets it).
  void Function(Map<String, dynamic> state)? send;

  /// The corner readout's content; null until the first remote change.
  final ValueNotifier<PictureTuningReadout?> readout = ValueNotifier(null);

  PictureTuningController? _watched;
  Map<String, String>? _pending;
  Timer? _applyTimer;
  Timer? _pushTimer;
  int _serial = 0;

  PictureTuningController? get _controller => _source.value;

  void _onSourceChanged() {
    final next = _source.value;
    if (identical(next, _watched)) return;
    _watched?.revision.removeListener(_schedulePush);
    _applyTimer?.cancel();
    _pending = null;
    _watched = next;
    next?.revision.addListener(_schedulePush);
    _schedulePush();
  }

  void _schedulePush() {
    if (send == null || _pushTimer != null) return;
    _pushTimer = Timer(pushThrottle, () {
      _pushTimer = null;
      send?.call(_state(op: 'push', ok: true));
    });
  }

  /// Handles one `pictureTuning` request and sends (and returns) the answer.
  Future<Map<String, dynamic>> handle(Map<String, dynamic>? data) async {
    final op = data?['op'];
    final id = data?['id'];
    Map<String, dynamic> answer({bool ok = true, String? reason, bool rows = false}) =>
        _state(op: op is String ? op : '?', id: id, ok: ok, reason: reason, rows: rows);

    final result = await _run(op, data ?? const {}, answer);
    appLogger.d('Picture tuner remote: $op ${result['ok'] == true ? 'ok' : 'refused (${result['reason']})'}');
    send?.call(result);
    return result;
  }

  Future<Map<String, dynamic>> _run(
    Object? op,
    Map<String, dynamic> data,
    Map<String, dynamic> Function({bool ok, String? reason, bool rows}) answer,
  ) async {
    if (op is! String) return answer(ok: false, reason: 'bad_request');
    if (op == 'get') return answer(rows: true);
    const known = {'set', 'step', 'preset', 'saveForFilm', 'forgetFilm', 'resetAll'};
    if (!known.contains(op)) return answer(ok: false, reason: 'bad_request');

    final controller = _controller;
    if (controller == null) return answer(ok: false, reason: _tunerEnabled() ? 'not_playing' : 'tuner_off');
    if (!controller.available.value) return answer(ok: false, reason: 'unavailable');
    final type = controller.contentType.value;
    if (type == null) return answer(ok: false, reason: 'waiting');

    switch (op) {
      case 'set':
      case 'step':
        final row = _rowFor(data['property']);
        if (row == null) return answer(ok: false, reason: 'unknown_property');
        final edits = _editsOf(controller);
        final String? value;
        if (op == 'set') {
          final parsed = _allowedValue(row, data['value']);
          if (parsed == null) return answer(ok: false, reason: 'value_not_allowed');
          value = parsed.value;
        } else {
          final delta = data['delta'];
          if (delta is! num || delta == 0) return answer(ok: false, reason: 'bad_request');
          // The panel's rule (Amendment 5): stops at the ends, never onto
          // Default or 'auto'; from those, starts next to where Default sits.
          value = row.step(edits[row.property], delta > 0 ? 1 : -1, baseline: controller.defaultPosition(row.property));
        }
        final next = Map<String, String>.of(edits);
        if (value == null) {
          next.remove(row.property);
        } else {
          next[row.property] = value;
        }
        _queue(controller, next);
        _showRow(controller, row, next[row.property]);
        return answer();

      case 'preset':
        final name = data['name'];
        final presets = controller.presets;
        if (name is! String || !presets.names.contains(name)) return answer(ok: false, reason: 'unknown_preset');
        _dropPending();
        if (name != presets.active) await controller.savePresets(presets.withActive(name));
        await controller.applyExternal(controller.presets.activePreset.valuesFor(type));
        _show(label: t.pictureTuning.preset, value: name);
        return answer();

      case 'saveForFilm':
        final key = controller.currentItemKey;
        if (key == null) return answer(ok: false, reason: 'no_film');
        await _flush(controller);
        final keep = filmValuesToKeep(controller.liveValues, controller.presetValuesForCurrent());
        await controller.saveFilmSettings(
          keep.isEmpty ? controller.filmSettings.without(key) : controller.filmSettings.withFilm(key, keep),
        );
        _show(label: t.pictureTuning.title, value: t.pictureTuning.savedForFilm);
        return answer();

      case 'forgetFilm':
        final key = controller.currentItemKey;
        if (key == null) return answer(ok: false, reason: 'no_film');
        _dropPending();
        await controller.saveFilmSettings(controller.filmSettings.without(key));
        await controller.applyExternal(controller.presetValuesForCurrent());
        _show(label: t.pictureTuning.title, value: t.pictureTuning.forgotFilm);
        return answer();

      case 'resetAll':
        _dropPending();
        await controller.applyExternal(const {});
        _show(label: t.pictureTuning.reset, value: t.pictureTuning.notSet);
        return answer();
    }
    return answer(ok: false, reason: 'bad_request');
  }

  // ---- Edits ---------------------------------------------------------------

  /// What is in force now, or what will be once the debounce runs out.
  Map<String, String> _editsOf(PictureTuningController controller) => _pending ?? controller.liveValues;

  void _queue(PictureTuningController controller, Map<String, String> next) {
    _pending = next;
    _applyTimer?.cancel();
    _applyTimer = Timer(debounce, () => unawaited(_flush(controller)));
  }

  Future<void> _flush(PictureTuningController controller) async {
    _applyTimer?.cancel();
    _applyTimer = null;
    final pending = _pending;
    _pending = null;
    if (pending == null || !identical(controller, _controller)) return;
    await controller.applyExternal(pending);
  }

  void _dropPending() {
    _applyTimer?.cancel();
    _applyTimer = null;
    _pending = null;
  }

  static PictureTuningRow? _rowFor(Object? property) {
    if (property is! String) return null;
    for (final row in pictureTuningRows) {
      if (row.property == property) return row;
    }
    return null;
  }

  /// [raw] as one of [row]'s allowed values (null = back to the default), or
  /// null when it isn't one. Numbers may come as numbers or strings.
  static ({String? value})? _allowedValue(PictureTuningRow row, Object? raw) {
    if (raw == null) return (value: null);
    if (raw is! String && raw is! num) return null;
    final text = raw.toString();
    if (row.values.contains(text)) return (value: text);
    final number = raw is num ? raw.toDouble() : double.tryParse(text);
    if (number == null || !row.isNumber) return null;
    for (final allowed in row.values) {
      final candidate = double.tryParse(allowed ?? '');
      if (candidate != null && (candidate - number).abs() < 1e-9) return (value: allowed);
    }
    return null;
  }

  // ---- Corner readout -------------------------------------------------------

  void _showRow(PictureTuningController controller, PictureTuningRow row, String? value) {
    final defaultAt = row.fractionOf(controller.defaultPosition(row.property));
    _show(
      group: pictureTuningGroupLabel(row.group),
      label: pictureTuningRowLabel(row.property),
      value: pictureTuningValueText(
        row,
        value,
        defaultNumber: controller.defaultNumber(row.property),
        calibrated: controller.calibratedDefault(row.property),
      ),
      // Default and 'auto' sit where Default's number is.
      fraction: row.isNumber ? row.fractionOf(value) ?? defaultAt : null,
      defaultFraction: defaultAt,
      note: controller.currentFilmHasOwnSettings
          ? t.pictureTuning.filmHasOwn
          : '${t.pictureTuning.preset}: ${controller.presets.active}',
    );
  }

  /// A short line in the corner readout from the player itself (PLAN_SHA_105:
  /// the projector's picture mode switched, not calibrated).
  void notice({required String label, required String value, String? note}) =>
      _show(label: label, value: value, note: note);

  void _show({
    required String label,
    required String value,
    String? group,
    double? fraction,
    double? defaultFraction,
    String? note,
  }) {
    readout.value = PictureTuningReadout(
      serial: ++_serial,
      group: group,
      label: label,
      value: value,
      fraction: fraction,
      defaultFraction: defaultFraction,
      note: note,
    );
  }

  // ---- State ----------------------------------------------------------------

  Map<String, dynamic> _state({required String op, Object? id, required bool ok, String? reason, bool rows = false}) {
    final controller = _controller;
    final out = <String, dynamic>{'op': op, 'id': ?id, 'ok': ok, 'reason': ?reason};
    out['playing'] = controller != null;
    out['tunerOn'] = _tunerEnabled();
    if (rows) out['rows'] = [for (final row in pictureTuningRowsInPanelOrder) _rowJson(row)];
    if (controller == null) return out;

    final type = controller.contentType.value;
    final edits = _editsOf(controller);
    final saved = controller.savedValuesForCurrent();
    final presets = controller.presets;
    out['available'] = controller.available.value;
    out['contentKind'] = type?.name;
    out['contentKindLabel'] = type == null ? null : pictureTuningTypeLabel(type);
    out['preset'] = presets.active;
    out['presets'] = presets.names;
    out['filmHasOwn'] = controller.currentFilmHasOwnSettings;
    out['canSaveForFilm'] = controller.currentItemKey != null;
    out['values'] = {for (final row in pictureTuningRows) row.property: edits[row.property]};
    out['savedValues'] = {for (final row in pictureTuningRows) row.property: saved[row.property]};
    // Where each row's Default sits: the calibration's value when one sets
    // the row (marked calibrated), else what mpv uses (Amendment 5).
    out['defaults'] = {
      for (final row in pictureTuningRows)
        if (controller.defaultPosition(row.property) case final String position)
          row.property: {
            'value': position,
            'label': pictureTuningValueText(row, position, calibrated: controller.calibratedDefault(row.property)),
            if (position == controller.calibratedDefault(row.property)) 'calibrated': true,
          },
    };
    return out;
  }

  static Map<String, dynamic> _rowJson(PictureTuningRow row) => {
    'property': row.property,
    'group': row.group.name,
    'groupLabel': pictureTuningGroupLabel(row.group),
    'label': pictureTuningRowLabel(row.property),
    'mostUseful': pictureTuningMostUseful.contains(row.property),
    'kind': row.kind.name,
    'unit': row.unit,
    'options': [
      for (final value in row.values)
        {'value': value, 'label': value == null ? t.pictureTuning.notSet : formatPictureTuningValue(row, value)},
    ],
  };

  @visibleForTesting
  void dispose() {
    _source.removeListener(_onSourceChanged);
    _watched?.revision.removeListener(_schedulePush);
    _applyTimer?.cancel();
    _pushTimer?.cancel();
    readout.dispose();
  }
}
