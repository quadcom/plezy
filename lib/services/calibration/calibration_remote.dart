import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../utils/app_logger.dart';
import '../settings_service.dart';

/// What the calibration is doing, as told to a paired remote
/// (auto-calibration.md Amendment 9).
enum CalibrationRemoteState { preparing, measuring, verifying, idle }

/// What the checklist's "Laser dimming off" item knows from Home Assistant.
enum CalibrationProjectorKind {
  /// No paired remote is connected: the item stays a manual tick.
  notConnected,

  /// A remote is connected and Plezy asked; no answer yet.
  waiting,

  /// The remote says Dynamic Control is off.
  off,

  /// The remote answered, but Dynamic Control isn't off (or it couldn't set it).
  notOff,

  /// A remote is connected but didn't answer within the timeout.
  noAnswer,
}

@immutable
class CalibrationProjectorStatus {
  const CalibrationProjectorStatus(this.kind, {this.dynamicControl, this.reason});

  static const notConnected = CalibrationProjectorStatus(CalibrationProjectorKind.notConnected);

  final CalibrationProjectorKind kind;

  /// The projector's Dynamic Control value as the remote reported it.
  final String? dynamicControl;

  /// Why the remote couldn't set it, when it said.
  final String? reason;

  @override
  bool operator ==(Object other) =>
      other is CalibrationProjectorStatus &&
      other.kind == kind &&
      other.dynamicControl == dynamicControl &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(kind, dynamicControl, reason);

  @override
  String toString() => 'CalibrationProjectorStatus($kind, $dynamicControl, $reason)';
}

/// The calibration over the companion remote (auto-calibration.md Amendment 9).
///
/// Plezy only says what it is doing: a `calibrationState` push
/// (`{runId, state}`) when the wizard opens (preparing), starts measuring,
/// verifies, and closes (idle). Home Assistant does the projector part (turns
/// the Sony's Dynamic Control off, puts it back on idle) and answers with a
/// `calibrationProjector` command (`{runId, dynamicControl, restored}`). No Home
/// Assistant token ever lives in Plezy.
///
/// The open run id is remembered, so a run that never reached idle (the app
/// closed or crashed mid-run) is closed with an idle push on the next start.
class CalibrationRemote {
  CalibrationRemote({
    this.answerTimeout = const Duration(seconds: 10),
    this.settle = const Duration(seconds: 5),
    DateTime Function()? clock,
    Future<void> Function(Duration)? delay,
    String? Function()? readOpenRun,
    Future<void> Function(String? runId)? writeOpenRun,
  }) : _clock = clock ?? DateTime.now,
       _delay = delay ?? Future<void>.delayed,
       _readOpenRun = readOpenRun ?? _defaultReadOpenRun,
       _writeOpenRun = writeOpenRun ?? _defaultWriteOpenRun;

  static final CalibrationRemote instance = CalibrationRemote();

  static String? _defaultReadOpenRun() => SettingsService.instanceOrNull?.read(SettingsService.calibrationOpenRun);

  static Future<void> _defaultWriteOpenRun(String? runId) async {
    final settings = SettingsService.instanceOrNull;
    if (settings != null) await settings.write(SettingsService.calibrationOpenRun, runId);
  }

  /// How long Plezy waits for the remote's answer before measuring anyway.
  final Duration answerTimeout;

  /// How long the laser gets to settle after Dynamic Control is switched off.
  final Duration settle;

  final DateTime Function() _clock;
  final Future<void> Function(Duration) _delay;
  final String? Function() _readOpenRun;
  final Future<void> Function(String? runId) _writeOpenRun;

  void Function(Map<String, dynamic> state)? _send;
  bool Function() _connected = _never;
  static bool _never() => false;

  /// What the checklist shows for "Laser dimming off".
  final ValueNotifier<CalibrationProjectorStatus> status = ValueNotifier(CalibrationProjectorStatus.notConnected);

  String? _runId;
  CalibrationRemoteState _state = CalibrationRemoteState.idle;
  DateTime? _offAt;
  Timer? _answerTimer;
  Completer<void>? _answered;
  int _counter = 0;

  /// The run in progress, if any.
  String? get runId => _runId;
  CalibrationRemoteState get state => _state;

  /// Wires the connected remote: [send] delivers a `calibrationState`,
  /// [connected] says whether a remote is connected now, and [changes] (the
  /// companion remote provider) fires when that may have changed. The
  /// receiving screen wires it, like the picture tuner's.
  void attach({
    required void Function(Map<String, dynamic> state) send,
    required bool Function() connected,
    Listenable? changes,
  }) {
    _changes?.removeListener(_onConnectionChanged);
    _send = send;
    _connected = connected;
    _changes = changes?..addListener(_onConnectionChanged);
    _wasConnected = false;
    _onConnectionChanged();
  }

  /// Unwires [send] only if it is still the one wired (a newer screen may
  /// have replaced it).
  void detach(void Function(Map<String, dynamic> state)? send) {
    if (!identical(_send, send)) return;
    _changes?.removeListener(_onConnectionChanged);
    _changes = null;
    _send = null;
    _connected = _never;
    _wasConnected = false;
  }

  Listenable? _changes;
  bool _wasConnected = false;

  /// A remote connected: close a run an earlier start left open, and tell it
  /// about the run open now (it may have connected mid-checklist).
  void _onConnectionChanged() {
    final now = _remoteReady;
    final cameUp = now && !_wasConnected;
    _wasConnected = now;
    if (!cameUp) {
      if (!now && _runId != null && status.value.kind == CalibrationProjectorKind.waiting) {
        _answerTimer?.cancel();
        status.value = CalibrationProjectorStatus.notConnected;
      }
      return;
    }
    final stale = _readOpenRun();
    if (stale != null && stale != _runId) {
      appLogger.i('Calibration remote: closing run $stale left open by an earlier start');
      if (_push(stale, CalibrationRemoteState.idle) && _runId == null) unawaited(_writeOpenRun(null));
    }
    final runId = _runId;
    if (runId == null) return;
    _push(runId, _state);
    if (_offAt == null && status.value.kind != CalibrationProjectorKind.notOff) _askForAnswer();
  }

  void _askForAnswer() {
    status.value = const CalibrationProjectorStatus(CalibrationProjectorKind.waiting);
    final answered = _answered;
    if (answered == null || answered.isCompleted) _answered = Completer<void>();
    _answerTimer?.cancel();
    _answerTimer = Timer(answerTimeout, () {
      if (status.value.kind == CalibrationProjectorKind.waiting) {
        status.value = const CalibrationProjectorStatus(CalibrationProjectorKind.noAnswer);
      }
    });
  }

  bool get _remoteReady => _send != null && _connected();

  /// Whether a paired remote (Home Assistant) is connected now.
  bool get connected => _remoteReady;

  /// The wizard opened: a new run starts and the remote is asked to get the
  /// projector ready.
  String begin() {
    if (_runId != null) end();
    final runId = '${_clock().millisecondsSinceEpoch}-${++_counter}';
    _runId = runId;
    _offAt = null;
    _answered = Completer<void>();
    unawaited(_writeOpenRun(runId));
    _set(CalibrationRemoteState.preparing);
    if (_remoteReady) {
      _askForAnswer();
    } else {
      status.value = CalibrationProjectorStatus.notConnected;
    }
    return runId;
  }

  /// Measuring or verifying started.
  void update(CalibrationRemoteState state) {
    if (_runId == null || state == CalibrationRemoteState.idle) return;
    _set(state);
  }

  /// The wizard closed (finished, cancelled or failed): the remote puts the
  /// projector back.
  void end() {
    final runId = _runId;
    if (runId == null) return;
    _answerTimer?.cancel();
    _answerTimer = null;
    _push(runId, CalibrationRemoteState.idle);
    _state = CalibrationRemoteState.idle;
    _runId = null;
    _offAt = null;
    final answered = _answered;
    if (answered != null && !answered.isCompleted) answered.complete();
    _answered = null;
    status.value = CalibrationProjectorStatus.notConnected;
    unawaited(_writeOpenRun(null));
  }

  /// A `calibrationProjector` command from the remote:
  /// `{runId?, dynamicControl, restored?, reason?}`. An answer naming another
  /// run is ignored; one without a run id counts for the run open now.
  void handle(Map<String, dynamic>? data) {
    if (data == null) return;
    final runId = data['runId'];
    if (runId != null && runId.toString() != _runId) {
      appLogger.d('Calibration remote: answer for run $runId ignored (open: $_runId)');
      return;
    }
    if (data['restored'] == true) {
      appLogger.i('Calibration remote: projector restored (${data['dynamicControl']})');
      return;
    }
    if (_runId == null) return;
    final dynamicControl = data['dynamicControl']?.toString();
    final reason = data['reason']?.toString();
    final off = dynamicControl?.toLowerCase() == 'off';
    _answerTimer?.cancel();
    _answerTimer = null;
    if (off) {
      _offAt ??= _clock();
      status.value = CalibrationProjectorStatus(CalibrationProjectorKind.off, dynamicControl: dynamicControl);
    } else {
      _offAt = null;
      status.value = CalibrationProjectorStatus(
        CalibrationProjectorKind.notOff,
        dynamicControl: dynamicControl,
        reason: reason,
      );
    }
    appLogger.i(
      'Calibration remote: projector says Dynamic Control = $dynamicControl${reason == null ? '' : ' ($reason)'}',
    );
    final answered = _answered;
    if (answered != null && !answered.isCompleted) answered.complete();
  }

  /// Call just before the first reading: waits (at most [answerTimeout] from
  /// now) for the remote's answer, then lets the laser settle for [settle]
  /// after it went off. Returns at once when no remote is connected.
  Future<void> readyToMeasure() async {
    if (_runId == null || !_remoteReady) return;
    final answered = _answered;
    if (status.value.kind == CalibrationProjectorKind.waiting && answered != null && !answered.isCompleted) {
      await Future.any([answered.future, _delay(answerTimeout)]);
    }
    final offAt = _offAt;
    if (offAt == null) return;
    final left = settle - _clock().difference(offAt);
    if (left > Duration.zero) await _delay(left);
  }

  void _set(CalibrationRemoteState state) {
    _state = state;
    final runId = _runId;
    if (runId != null) _push(runId, state);
  }

  /// Sends one `calibrationState`; false when nobody is connected or it failed.
  bool _push(String runId, CalibrationRemoteState state) {
    final send = _send;
    if (send == null || !_connected()) return false;
    try {
      send({'runId': runId, 'state': state.name});
      return true;
    } catch (e) {
      appLogger.w('Calibration remote: send failed', error: e);
      return false;
    }
  }

  @visibleForTesting
  void resetForTest() {
    _answerTimer?.cancel();
    _answerTimer = null;
    _changes?.removeListener(_onConnectionChanged);
    _changes = null;
    _wasConnected = false;
    _send = null;
    _connected = _never;
    _runId = null;
    _offAt = null;
    _answered = null;
    _state = CalibrationRemoteState.idle;
    status.value = CalibrationProjectorStatus.notConnected;
  }
}
