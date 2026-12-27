import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../utils/app_logger.dart';
import '../settings_service.dart';

/// What Home Assistant says about the projector (PLAN_SHA_105): its picture
/// mode (the Sony's Calib. Preset), the modes it offers, Dynamic Control, and
/// whether the projector answers at all.
@immutable
class ProjectorState {
  const ProjectorState({
    this.pictureMode,
    this.pictureModes = const [],
    this.dynamicControl,
    this.connected = true,
    this.poweredOnAt,
    this.lightSourceHours,
    this.operatingHours,
    this.enhancers,
    this.colourTemperature,
    this.colourSpace,
    this.gamma,
  });

  /// The picture mode in use, or null when the projector doesn't say (off).
  final String? pictureMode;

  /// Every picture mode the projector offers, in its own order.
  final List<String> pictureModes;

  /// The projector's Dynamic Control (laser dimming): off / limited / full.
  final String? dynamicControl;

  /// False when Home Assistant can't reach the projector (it is off).
  final bool connected;

  /// When the projector last turned on, by Home Assistant (null when off or not
  /// sent). An HA restart can only move it later, so a warm-up check from it can
  /// be late, never early (HAOS, 2026-12-26; ha-plezy PLAN_PLZ_04).
  final DateTime? poweredOnAt;

  /// The laser's hours and the projector's own, when Home Assistant knows them.
  final int? lightSourceHours;
  final int? operatingHours;

  /// The picture enhancers by name and state, e.g. `{contrastEnhancer: off,
  /// motionflow: off}` (ha-plezy PLAN_PLZ_04 Amendment 2); null when not sent.
  /// A Home Assistant that sends it also turns them off for a calibration run.
  final Map<String, String>? enhancers;

  /// The Sony's Color Temp. (e.g. "d65"), Color Space (e.g. "bt2020") and Gamma
  /// Correction (e.g. "2.4"), as Home Assistant sends them; null when not sent.
  final String? colourTemperature;
  final String? colourSpace;
  final String? gamma;

  /// How long the projector has been on at [now], or null when unknown.
  Duration? onFor(DateTime now) {
    final since = poweredOnAt;
    if (since == null || !connected) return null;
    final d = now.toUtc().difference(since.toUtc());
    return d.isNegative ? Duration.zero : d;
  }

  /// `{pictureMode, pictureModes, dynamicControl, connected, poweredOnAt,
  /// lightSourceHours, operatingHours, enhancers, colourTemperature,
  /// colourSpace, gamma}`; every key is optional and unknown keys are ignored,
  /// so Home Assistant can send more later.
  static ProjectorState? fromJson(Map<String, dynamic>? data) {
    if (data == null) return null;
    String? text(Object? v) {
      final s = v?.toString().trim();
      return s == null || s.isEmpty || s == 'unavailable' || s == 'unknown' ? null : s;
    }

    final modes = data['pictureModes'];
    final rawEnhancers = data['enhancers'];
    final enhancers = <String, String>{
      if (rawEnhancers is Map)
        for (final e in rawEnhancers.entries) ?text(e.key): ?text(e.value),
    };
    return ProjectorState(
      pictureMode: text(data['pictureMode']),
      pictureModes: modes is List ? [for (final m in modes) ?text(m)] : const [],
      dynamicControl: text(data['dynamicControl']),
      connected: data['connected'] != false,
      poweredOnAt: DateTime.tryParse(data['poweredOnAt']?.toString() ?? '')?.toUtc(),
      lightSourceHours: (data['lightSourceHours'] as num?)?.toInt(),
      operatingHours: (data['operatingHours'] as num?)?.toInt(),
      enhancers: enhancers.isEmpty ? null : Map.unmodifiable(enhancers),
      colourTemperature: text(data['colourTemperature']),
      colourSpace: text(data['colourSpace']),
      gamma: text(data['gamma']),
    );
  }

  /// This state with [modes] as its mode list.
  ProjectorState withModes(List<String> modes) => ProjectorState(
    pictureMode: pictureMode,
    pictureModes: modes,
    dynamicControl: dynamicControl,
    connected: connected,
    poweredOnAt: poweredOnAt,
    lightSourceHours: lightSourceHours,
    operatingHours: operatingHours,
    enhancers: enhancers,
    colourTemperature: colourTemperature,
    colourSpace: colourSpace,
    gamma: gamma,
  );

  Map<String, dynamic> toJson() => {
    'pictureMode': pictureMode,
    'pictureModes': pictureModes,
    'dynamicControl': dynamicControl,
    'connected': connected,
    'poweredOnAt': poweredOnAt?.toIso8601String(),
    'lightSourceHours': lightSourceHours,
    'operatingHours': operatingHours,
    'enhancers': enhancers,
    'colourTemperature': colourTemperature,
    'colourSpace': colourSpace,
    'gamma': gamma,
  };

  @override
  bool operator ==(Object other) =>
      other is ProjectorState &&
      other.pictureMode == pictureMode &&
      listEquals(other.pictureModes, pictureModes) &&
      other.dynamicControl == dynamicControl &&
      other.connected == connected &&
      other.poweredOnAt == poweredOnAt &&
      other.lightSourceHours == lightSourceHours &&
      other.operatingHours == operatingHours &&
      mapEquals(other.enhancers, enhancers) &&
      other.colourTemperature == colourTemperature &&
      other.colourSpace == colourSpace &&
      other.gamma == gamma;

  @override
  int get hashCode => Object.hash(
    pictureMode,
    Object.hashAll(pictureModes),
    dynamicControl,
    connected,
    poweredOnAt,
    lightSourceHours,
    operatingHours,
    switch (enhancers) {
      final e? => Object.hashAllUnordered([for (final entry in e.entries) Object.hash(entry.key, entry.value)]),
      null => null,
    },
    colourTemperature,
    colourSpace,
    gamma,
  );

  @override
  String toString() => 'ProjectorState($pictureMode of $pictureModes, dc=$dynamicControl, connected=$connected)';
}

/// The projector as Plezy knows it, over the companion remote (PLAN_SHA_105).
///
/// Home Assistant pushes a `projectorState` on connect and on every change;
/// Plezy asks for a change with a `projectorSet` (`{pictureMode}` or
/// `{dynamicControl}`), which Home Assistant answers with a fresh state.
///
/// [pictureMode] is what the calibration store and the picture tuner key on:
/// the last mode Home Assistant reported (remembered across starts, since the
/// projector keeps its mode while Plezy restarts), or null when no remote has
/// ever said, in which case only an "unnamed" calibration applies.
///
/// In developer mode a simulated projector ([simulate]) stands in, so a
/// several-mode calibration can be tried without Home Assistant.
class ProjectorLink {
  ProjectorLink({String? Function()? readLastMode, Future<void> Function(String? mode)? writeLastMode})
    : _readLastMode = readLastMode ?? _defaultReadLastMode,
      _writeLastMode = writeLastMode ?? _defaultWriteLastMode;

  static final ProjectorLink instance = ProjectorLink();

  static String? _defaultReadLastMode() => SettingsService.instanceOrNull?.read(SettingsService.projectorLastMode);

  static Future<void> _defaultWriteLastMode(String? mode) async {
    final settings = SettingsService.instanceOrNull;
    if (settings != null) await settings.write(SettingsService.projectorLastMode, mode);
  }

  final String? Function() _readLastMode;
  final Future<void> Function(String? mode) _writeLastMode;

  /// The latest state from Home Assistant (or the simulated projector); null
  /// until one arrives.
  final ValueNotifier<ProjectorState?> state = ValueNotifier(null);

  void Function(Map<String, dynamic> request)? _send;
  bool Function() _connected = _never;
  static bool _never() => false;
  Listenable? _changes;

  List<String>? _simulatedModes;

  /// True while the simulated projector stands in for Home Assistant.
  bool get simulated => _simulatedModes != null;

  /// The picture mode the calibration applies to: the reported one, else the
  /// last one reported before (projector off, or Plezy just started).
  String? get pictureMode => state.value?.pictureMode ?? _readLastMode();

  /// The modes to offer: from the projector, else none.
  List<String> get pictureModes => state.value?.pictureModes ?? const [];

  /// Whether Plezy can ask for a mode change now.
  bool get canSet => simulated || (_send != null && _connected());

  /// Whether Home Assistant (or the simulation) is there to tell Plezy the mode.
  bool get known => simulated || (_send != null && _connected() && state.value != null);

  /// Wires the connected remote, like the calibration's.
  void attach({
    required void Function(Map<String, dynamic> request) send,
    required bool Function() connected,
    Listenable? changes,
  }) {
    _changes?.removeListener(_onConnectionChanged);
    _send = send;
    _connected = connected;
    _changes = changes?..addListener(_onConnectionChanged);
  }

  void detach(void Function(Map<String, dynamic> request)? send) {
    if (!identical(_send, send)) return;
    _changes?.removeListener(_onConnectionChanged);
    _changes = null;
    _send = null;
    _connected = _never;
  }

  void _onConnectionChanged() {
    // A remote that drops leaves the last state in place: the projector keeps
    // its mode while Home Assistant is away.
  }

  /// Grows with every `projectorState` received, changed or not, so a wait can
  /// tell a push that came after a given moment.
  int get pushCount => _pushCount;
  int _pushCount = 0;

  /// True when Home Assistant says it can't reach the projector (it is off).
  bool get projectorOff => state.value?.connected == false;

  /// A `projectorState` from Home Assistant. The mode list only exists while
  /// the projector is on, so an empty list keeps the last one seen.
  void handle(Map<String, dynamic>? data) {
    if (simulated) return;
    var next = ProjectorState.fromJson(data);
    if (next == null) return;
    final previous = state.value;
    if (next.pictureModes.isEmpty && previous != null && previous.pictureModes.isNotEmpty) {
      next = next.withModes(previous.pictureModes);
    }
    _pushCount++;
    _apply(next);
    _pushes.value = _pushCount;
  }

  final ValueNotifier<int> _pushes = ValueNotifier(0);

  /// After a picture-mode change Home Assistant's other values (Dynamic
  /// Control) are stale until its next refresh. HA answers a projectorSet with
  /// two pushes (HAOS, 2026-12-24): the first says "accepted" (the asked mode
  /// at once, Dynamic Control still the old mode's), the second is the read-back
  /// after it refreshed the projector, sent even when nothing changed. So this
  /// waits (at most [timeout]) for the SECOND push after [after] - a
  /// [pushCount] taken before the request was sent - carrying a Dynamic Control
  /// value. True when it came; the simulated projector is always fresh.
  Future<bool> waitForFreshState({required int after, Duration timeout = const Duration(seconds: 35)}) async {
    if (simulated) return true;
    bool fresh() => _pushCount >= after + 2 && state.value?.dynamicControl != null;
    if (fresh()) return true;
    final completer = Completer<bool>();
    void listener() {
      if (fresh() && !completer.isCompleted) completer.complete(true);
    }

    _pushes.addListener(listener);
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete(false);
    });
    try {
      return await completer.future;
    } finally {
      timer.cancel();
      _pushes.removeListener(listener);
    }
  }

  void _apply(ProjectorState next) {
    final previous = state.value;
    if (previous == next) return;
    state.value = next;
    final mode = next.pictureMode;
    if (mode != null && mode != previous?.pictureMode && !simulated) {
      appLogger.i('Projector: picture mode $mode');
      unawaited(_writeLastMode(mode));
    }
  }

  /// Asks for [mode] and waits (at most [timeout]) until the projector reports
  /// it. True when it did.
  Future<bool> setPictureMode(String mode, {Duration timeout = const Duration(seconds: 20)}) async {
    if (pictureMode == mode && state.value?.pictureMode == mode) return true;
    final modes = _simulatedModes;
    if (modes != null) {
      _apply(
        ProjectorState(
          pictureMode: mode,
          pictureModes: modes,
          dynamicControl: state.value?.dynamicControl ?? 'limited',
        ),
      );
      return true;
    }
    if (!_sendRequest({'pictureMode': mode})) return false;
    return _waitFor((s) => s.pictureMode == mode, timeout);
  }

  /// Asks for a Dynamic Control value (off / limited / full).
  Future<bool> setDynamicControl(String value, {Duration timeout = const Duration(seconds: 10)}) async {
    final modes = _simulatedModes;
    if (modes != null) {
      _apply(ProjectorState(pictureMode: state.value?.pictureMode, pictureModes: modes, dynamicControl: value));
      return true;
    }
    if (!_sendRequest({'dynamicControl': value})) return false;
    return _waitFor((s) => s.dynamicControl?.toLowerCase() == value.toLowerCase(), timeout);
  }

  bool _sendRequest(Map<String, dynamic> request) {
    final send = _send;
    if (send == null || !_connected()) return false;
    try {
      send(request);
      appLogger.i('Projector: asked for $request');
      return true;
    } catch (e) {
      appLogger.w('Projector: request failed', error: e);
      return false;
    }
  }

  Future<bool> _waitFor(bool Function(ProjectorState s) done, Duration timeout) async {
    final now = state.value;
    if (now != null && done(now)) return true;
    final completer = Completer<bool>();
    void listener() {
      final s = state.value;
      if (s != null && done(s) && !completer.isCompleted) completer.complete(true);
    }

    state.addListener(listener);
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete(false);
    });
    try {
      return await completer.future;
    } finally {
      timer.cancel();
      state.removeListener(listener);
    }
  }

  /// Developer mode: a pretend projector with [modes], starting in [current].
  void simulate(List<String> modes, {String? current}) {
    _simulatedModes = List.unmodifiable(modes);
    state.value = ProjectorState(
      pictureMode: current ?? (modes.isEmpty ? null : modes.first),
      pictureModes: _simulatedModes!,
      dynamicControl: 'limited',
    );
  }

  /// Ends the simulation; the next real state takes over.
  void stopSimulating() {
    if (_simulatedModes == null) return;
    _simulatedModes = null;
    state.value = null;
  }

  @visibleForTesting
  void resetForTest() {
    _changes?.removeListener(_onConnectionChanged);
    _changes = null;
    _send = null;
    _connected = _never;
    _simulatedModes = null;
    state.value = null;
  }
}
