import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../i18n/strings.g.dart';
import '../../utils/app_logger.dart';
import '../../utils/snackbar_helper.dart';
import '../settings_service.dart';
import 'eiscp.dart';

/// A volume button on a remote or keyboard.
enum VolumeKey { up, down, mute }

/// How Windows handed the press over: a volume key (caught before Windows
/// acts on it), a WM_APPCOMMAND, or the remote's own HID report.
enum VolumeKeySource { key, appCommand, hid }

/// What the receiver reported after one of Plezy's commands, for the badge.
/// Each report is a new object, so the badge shows again even when the
/// number didn't change (the top of the range).
class ReceiverVolumeBadge {
  final int? volume;
  final bool muted;

  /// Volume Up was dropped: the receiver is at Plezy's maximum.
  final bool atMax;

  /// Windows' own volume, 0-100, when Plezy changed it itself (the kiosk,
  /// no Explorer); then [volume] is null.
  final int? percent;

  /// The film's sound goes to the receiver untouched (passthrough), so only
  /// the receiver can change its volume.
  final bool receiverControls;
  ReceiverVolumeBadge({
    required this.volume,
    required this.muted,
    this.atMax = false,
    this.percent,
    this.receiverControls = false,
  });
}

/// The film playing now, so the kiosk's volume keys change the player's own
/// volume (onkyo-volume.md, note 2026-12-22 evening): with audio passthrough
/// on, mpv holds the speakers in exclusive mode and Windows' volume doesn't
/// reach the sound.
abstract class PlaybackVolumeTarget {
  /// The player's volume, 0-100 (mpv's scale).
  double get volume;

  void adjust(double delta);

  void toggleMute();

  /// Whether the sound goes out untouched (bitstream) to a receiver.
  Future<bool> bitstreaming();
}

/// The answer to "Test" in settings.
@immutable
class ReceiverTestResult {
  final bool reached;
  final int? volume;
  final bool? muted;
  const ReceiverTestResult({required this.reached, this.volume, this.muted});
}

/// The theater remote's volume buttons -> the Onkyo receiver over the network
/// (PLAN_SHA_100, local/plans/onkyo-volume.md). Windows only.
///
/// When on (setting + address), the runner catches Volume +, Volume - and
/// Mute before Windows acts on them ("setCapture" on
/// `com.plezy/receiver_volume`) and hands them here; Plezy sends `MVLUP`,
/// `MVLDOWN` or `AMTTG` on one connection it keeps open, repeating while a
/// button is held. When off, the runner leaves the keys to Windows.
///
/// With the receiver switch off the keys belong to Windows. On a PC whose
/// Windows desktop (Explorer) isn't running - the theater kiosk, where Plezy is
/// the shell - nothing turns them into a volume change, so Plezy catches them
/// and changes Windows' volume itself (Amendment 1). With Explorer running it
/// leaves them alone.
class ReceiverVolumeService {
  ReceiverVolumeService();

  static final ReceiverVolumeService instance = ReceiverVolumeService();

  static const _channel = MethodChannel('com.plezy/receiver_volume');

  /// A held button repeats after [repeatDelay], every [repeatEvery], at most
  /// [maxRepeats] times (a lost release can't run the volume up for ever).
  static const repeatDelay = Duration(milliseconds: 400);
  static const repeatEvery = Duration(milliseconds: 150);
  static const maxRepeats = 40;

  /// Never send faster than this, and drop steps beyond [maxQueued].
  static const minGap = Duration(milliseconds: 80);
  static const maxQueued = 4;

  /// The same button from two sources this close together is one press.
  static const duplicateWindow = Duration(milliseconds: 300);

  /// How long after Plezy's own command a receiver report shows the badge.
  static const badgeWindow = Duration(seconds: 2);

  static const connectTimeout = Duration(seconds: 3);
  static const maxBackoff = Duration(seconds: 60);

  @visibleForTesting
  Future<Socket> Function(String host, int port, Duration timeout) connect = (host, port, timeout) =>
      Socket.connect(host, port, timeout: timeout);

  @visibleForTesting
  Future<bool?> Function(bool capture) setNativeCapture = (capture) =>
      _channel.invokeMethod<bool>('setCapture', capture);

  /// Whether Explorer's desktop is running (the runner looks for its taskbar).
  /// When unsure, assume it is, so the keys stay with Windows.
  @visibleForTesting
  Future<bool> Function() shellRunning = () async {
    try {
      return await _channel.invokeMethod<bool>('shellRunning') ?? true;
    } on Object {
      return true;
    }
  };

  /// Changes Windows' volume ("up", "down", "mute") and answers
  /// {volume: 0-100, muted}; null when Windows has no speakers.
  @visibleForTesting
  Future<Map<Object?, Object?>?> Function(String action) systemVolume = (action) =>
      _channel.invokeMethod<Map<Object?, Object?>>('systemVolume', action);

  /// How often Plezy looks again whether Explorer is running.
  static const shellCheckEvery = Duration(seconds: 15);

  @visibleForTesting
  void Function(String message) showFailure = showGlobalErrorSnackBar;

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  /// Each command as it leaves the queue (tests).
  @visibleForTesting
  void Function(String command)? debugOnCommand;

  /// The last volume / mute state the receiver reported after Plezy's own
  /// command; null when there is nothing to show.
  final badge = ValueNotifier<ReceiverVolumeBadge?>(null);

  /// While another source (the SHIELD) has the screen the badge stays hidden;
  /// the volume still goes to the receiver.
  bool away = false;

  /// The film playing now, set by the player screen; null when nothing plays.
  PlaybackVolumeTarget? playback;

  /// How far one press moves the player's volume (mpv's 0-100 scale).
  static const playbackStep = 2.0;

  bool _started = false;
  bool _active = false;
  bool _windowsMode = false;
  bool _captured = false;
  Timer? _shellTimer;
  String _host = '';
  int _port = Eiscp.defaultPort;

  Socket? _socket;
  StreamSubscription<List<int>>? _socketSub;
  Future<Socket?>? _connecting;
  Timer? _reconnectTimer;
  Duration _backoff = const Duration(seconds: 1);
  bool _failureLogged = false;
  DateTime? _lastToast;

  final _queue = <String>[];
  Timer? _sendTimer;
  DateTime? _lastSent;
  DateTime? _lastCommand;

  final _held = <VolumeKey, VolumeKeySource>{};
  final _lastPress = <VolumeKey, (VolumeKeySource, DateTime)>{};
  final _repeatTimers = <VolumeKey, Timer>{};
  final _seenSources = <VolumeKeySource>{};

  int? _volume;
  bool _muted = false;

  /// The highest raw (half-step) level Plezy turns the receiver up to.
  int _maxRaw = 70 * 2;

  /// Ups sent since the receiver's last volume report. Each counts as a
  /// whole step (2 raw), so a fast hold stops at or just under the maximum.
  int _upsInFlight = 0;

  /// Raw half-steps one Volume Up is assumed to add before the receiver says.
  static const _assumedUpStep = 2;

  /// Whether volume goes to the receiver now (setting on, address set).
  bool get active => _active;

  /// Whether Plezy changes Windows' volume itself now (receiver off, no
  /// Explorer desktop).
  bool get windowsMode => _windowsMode;

  /// Whether a connection to the receiver is open.
  bool get connected => _socket != null;

  /// The receiver's last reported level, raw half-steps (tests).
  @visibleForTesting
  int? get debugVolume => _volume;

  /// Pretends the receiver reported [raw] (tests without a network).
  @visibleForTesting
  set debugVolume(int? raw) {
    _volume = raw;
    _upsInFlight = 0;
  }

  /// Starts following the settings. Windows only; safe to call more than once.
  Future<void> start() async {
    if (_started || (!Platform.isWindows && !debugForceWindows)) return;
    _started = true;
    _channel.setMethodCallHandler(_onNativeCall);
    final settings = await SettingsService.getInstance();
    Listenable.merge([
      settings.listenableOf(SettingsService.receiverVolumeEnabled),
      settings.listenableOf(SettingsService.receiverAddress),
      settings.listenableOf(SettingsService.receiverPort),
      settings.listenableOf(SettingsService.receiverMaxVolume),
    ]).addListener(() => unawaited(applySettings()));
    settings.listenableOf(SettingsService.keepWindowsVolumeFull).addListener(() => unawaited(keepWindowsVolumeFull()));
    await applySettings();
    await keepWindowsVolumeFull();
    // Explorer can come and go (a fix-up desktop in the kiosk); the same check
    // puts a drifted Windows volume back when "Keep at 100%" is on.
    _shellTimer = Timer.periodic(shellCheckEvery, (_) {
      unawaited(applySettings());
      unawaited(keepWindowsVolumeFull());
    });
  }

  /// Lets tests run the Windows-only volume paths on any platform.
  @visibleForTesting
  bool debugForceWindows = false;

  /// With [SettingsService.keepWindowsVolumeFull] on: puts Windows' master
  /// volume back to 100% and unmuted when it isn't (cheap: one read, a write
  /// only when it drifted). Off, or not Windows: never touches it. Returns true
  /// when it had to change something.
  Future<bool> keepWindowsVolumeFull() async {
    if (!Platform.isWindows && !debugForceWindows) return false;
    final settings = await SettingsService.getInstance();
    if (!settings.read(SettingsService.keepWindowsVolumeFull)) return false;
    try {
      final now = await systemVolume('get');
      if (now != null && now['volume'] == 100 && now['muted'] != true) return false;
      await systemVolume('set:100');
      appLogger.i('Windows volume: back to 100% (was ${now?['volume']}%${now?['muted'] == true ? ', muted' : ''})');
      return true;
    } on Object catch (e) {
      appLogger.w('Windows volume: keeping it at 100% failed', error: e);
      return false;
    }
  }

  Future<void> _onNativeCall(MethodCall call) async {
    if (call.method != 'onVolumeKey') return;
    final args = call.arguments;
    if (args is! Map) return;
    final key = switch (args['key']) {
      'up' => VolumeKey.up,
      'down' => VolumeKey.down,
      'mute' => VolumeKey.mute,
      _ => null,
    };
    final source = switch (args['source']) {
      'key' => VolumeKeySource.key,
      'appcommand' => VolumeKeySource.appCommand,
      'hid' => VolumeKeySource.hid,
      _ => null,
    };
    if (key == null || source == null) return;
    handleKey(key, pressed: args['pressed'] == true, source: source);
  }

  /// Reads the settings and turns capture and the connection on or off.
  Future<void> applySettings() async {
    final settings = await SettingsService.getInstance();
    final host = settings.read(SettingsService.receiverAddress).trim();
    final port = settings.read(SettingsService.receiverPort);
    final receiverOn = settings.read(SettingsService.receiverVolumeEnabled);
    final active = receiverOn && host.isNotEmpty;
    final windowsMode = !receiverOn && !await shellRunning();
    _maxRaw = settings.read(SettingsService.receiverMaxVolume) * 2;
    final moved = host != _host || port != _port;
    _host = host;
    _port = port;
    if (moved) _disconnect();
    if (active != _active) {
      _active = active;
      appLogger.i('Receiver volume: ${active ? 'on ($host:$port)' : 'off'}');
    }
    if (windowsMode != _windowsMode) {
      _windowsMode = windowsMode;
      if (!windowsMode) _stopAllRepeats();
      appLogger.i(
        windowsMode
            ? 'Volume keys: no Windows desktop running, Plezy changes Windows volume itself'
            : 'Volume keys: left to Windows',
      );
    }
    final capture = active || windowsMode;
    if (capture != _captured) {
      _captured = capture;
      try {
        final hooked = await setNativeCapture(capture);
        if (capture && hooked != true) appLogger.w('Receiver volume: the runner could not catch the volume keys');
      } on MissingPluginException {
        appLogger.w('Receiver volume: runner has no receiver_volume channel');
      } on PlatformException catch (e) {
        appLogger.w('Receiver volume: setCapture failed', error: e);
      }
    }
    if (_active) {
      _backoff = const Duration(seconds: 1);
      unawaited(_ensureConnected());
    } else {
      if (!_windowsMode) _stopAllRepeats();
      _queue.clear();
      _disconnect();
    }
  }

  /// One press or release of a volume button. A source that can't report the
  /// release (WM_APPCOMMAND) is a single step per press.
  void handleKey(VolumeKey key, {required bool pressed, required VolumeKeySource source}) {
    if (!_active && !_windowsMode) return;
    if (_seenSources.add(source)) {
      // Stage 0 of the plan: which form the remote's volume arrives in.
      appLogger.i('Receiver volume: first ${key.name} from ${source.name}');
    }
    final now = clock();
    if (!pressed) {
      if (_held[key] == source) {
        _held.remove(key);
        _repeatTimers.remove(key)?.cancel();
      }
      return;
    }
    if (_held.containsKey(key)) return; // auto-repeat of a held key, or its twin from another source
    final last = _lastPress[key];
    if (last != null && last.$1 != source && now.difference(last.$2) < duplicateWindow) return;
    _lastPress[key] = (source, now);
    _press(key);
    if (source == VolumeKeySource.appCommand) return;
    _held[key] = source;
    if (key == VolumeKey.mute) return;
    var repeats = 0;
    _repeatTimers[key] = Timer(repeatDelay, () {
      if (_held[key] != source) return;
      _press(key);
      _repeatTimers[key] = Timer.periodic(repeatEvery, (timer) {
        if (_held[key] != source || ++repeats >= maxRepeats) {
          timer.cancel();
          if (_held[key] == source) _held.remove(key);
          return;
        }
        _press(key);
      });
    });
  }

  /// One step of [key]. Volume Up is dropped at Plezy's maximum, and until
  /// the receiver has said where it is (Plezy asks first). Down and Mute
  /// always go. Plezy never sets a level itself.
  void _press(VolumeKey key) {
    if (_windowsMode && !_active) {
      unawaited(_pressWindows(key));
      return;
    }
    if (key == VolumeKey.up) {
      final volume = _volume;
      if (volume == null) {
        _askVolume();
        return;
      }
      if (volume + _upsInFlight * _assumedUpStep >= _maxRaw) {
        _lastCommand = clock();
        if (!away) badge.value = ReceiverVolumeBadge(volume: volume, muted: _muted, atMax: true);
        return;
      }
      _upsInFlight++;
    }
    _send(_commandFor(key));
  }

  /// One step of Windows' own volume, and the badge with the new level.
  /// While a film plays the player's own volume moves instead, and with the
  /// sound passed through untouched the badge says the receiver controls it.
  Future<void> _pressWindows(VolumeKey key) async {
    final film = playback;
    if (film != null) {
      try {
        if (await film.bitstreaming()) {
          if (!away) badge.value = ReceiverVolumeBadge(volume: null, muted: false, receiverControls: true);
          return;
        }
        switch (key) {
          case VolumeKey.up:
            film.adjust(playbackStep);
          case VolumeKey.down:
            film.adjust(-playbackStep);
          case VolumeKey.mute:
            film.toggleMute();
        }
        final level = film.volume;
        if (!away) badge.value = ReceiverVolumeBadge(volume: null, percent: level.round(), muted: level <= 0);
        return;
      } on Object catch (e) {
        appLogger.w('Volume keys: changing the player volume failed', error: e);
        return;
      }
    }
    try {
      final result = await systemVolume(key.name);
      if (result == null || away) return;
      final volume = result['volume'];
      badge.value = ReceiverVolumeBadge(
        volume: null,
        percent: volume is int ? volume : null,
        muted: result['muted'] == true,
      );
    } on Object catch (e) {
      appLogger.w('Volume keys: changing Windows volume failed', error: e);
    }
  }

  /// Asks the receiver for its volume (an Up waits for the answer).
  void _askVolume() {
    if (_socket == null) {
      // A new connection asks on its own; no receiver = the usual toast.
      unawaited(
        _ensureConnected().then((socket) {
          if (socket == null) _toastFailure();
        }),
      );
      return;
    }
    if (!_queue.contains(Eiscp.volumeQuery)) _send(Eiscp.volumeQuery);
  }

  static String _commandFor(VolumeKey key) => switch (key) {
    VolumeKey.up => Eiscp.volumeUp,
    VolumeKey.down => Eiscp.volumeDown,
    VolumeKey.mute => Eiscp.muteToggle,
  };

  void _stopAllRepeats() {
    for (final timer in _repeatTimers.values) {
      timer.cancel();
    }
    _repeatTimers.clear();
    _held.clear();
  }

  void _send(String command) {
    _lastCommand = clock();
    if (_queue.length >= maxQueued) return;
    _queue.add(command);
    _pump();
  }

  void _pump() {
    if (_sendTimer != null || _queue.isEmpty) return;
    final now = clock();
    final wait = _lastSent == null ? Duration.zero : minGap - now.difference(_lastSent!);
    if (wait > Duration.zero) {
      _sendTimer = Timer(wait, () {
        _sendTimer = null;
        _pump();
      });
      return;
    }
    final command = _queue.removeAt(0);
    _lastSent = now;
    debugOnCommand?.call(command);
    unawaited(_write(command));
    if (_queue.isNotEmpty) _pump();
  }

  Future<void> _write(String command) async {
    // The shared connection; closed by _disconnect.
    // ignore: close_sinks
    final socket = await _ensureConnected();
    if (socket == null) {
      _queue.clear();
      _toastFailure();
      return;
    }
    try {
      socket.add(Eiscp.encode(command));
    } on Object catch (e) {
      appLogger.w('Receiver volume: send failed', error: e);
      _disconnect();
    }
  }

  void _toastFailure() {
    final now = clock();
    if (_lastToast != null && now.difference(_lastToast!) < const Duration(seconds: 30)) return;
    _lastToast = now;
    showFailure(t.receiverVolume.unreachable);
  }

  Future<Socket?> _ensureConnected() {
    if (_socket != null) return Future.value(_socket);
    if (!_active || _host.isEmpty) return Future.value(null);
    return _connecting ??= _open().whenComplete(() => _connecting = null);
  }

  Future<Socket?> _open() async {
    final host = _host;
    final port = _port;
    try {
      final socket = await connect(host, port, connectTimeout);
      if (!_active || host != _host || port != _port) {
        socket.destroy();
        return null;
      }
      _socket = socket;
      // A write to a connection the receiver reset fails here, not in
      // listen(); the listener below already handles the close.
      unawaited(socket.done.then<void>((_) {}, onError: (Object _) {}));
      _failureLogged = false;
      _backoff = const Duration(seconds: 1);
      _reconnectTimer?.cancel();
      final reader = EiscpReader();
      _socketSub = socket.listen(
        (chunk) => reader.add(chunk).forEach(_onMessage),
        onError: (Object e) => _onClosed(socket, e),
        onDone: () => _onClosed(socket, null),
        cancelOnError: true,
      );
      appLogger.i('Receiver volume: connected to $host:$port');
      socket.add(Eiscp.encode(Eiscp.volumeQuery));
      socket.add(Eiscp.encode(Eiscp.muteQuery));
      return socket;
    } on Object catch (e) {
      if (!_failureLogged) appLogger.w('Receiver volume: $host:$port not reachable', error: e);
      _failureLogged = true;
      _scheduleReconnect();
      return null;
    }
  }

  void _onClosed(Socket socket, Object? error) {
    if (!identical(socket, _socket)) return;
    appLogger.d('Receiver volume: connection closed${error == null ? '' : ' ($error)'}');
    _disconnect();
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (!_active) return;
    _reconnectTimer?.cancel();
    final wait = _backoff;
    _backoff = _backoff * 2 > maxBackoff ? maxBackoff : _backoff * 2;
    _reconnectTimer = Timer(wait, () => unawaited(_ensureConnected()));
  }

  void _disconnect() {
    // The level may change while Plezy isn't listening (HA, the front knob).
    _volume = null;
    _upsInFlight = 0;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    unawaited(_socketSub?.cancel());
    _socketSub = null;
    _socket?.destroy();
    _socket = null;
  }

  void _onMessage(String message) {
    final volume = Eiscp.volumeOf(message);
    final muted = Eiscp.mutedOf(message);
    if (volume == null && muted == null) return;
    if (volume != null) {
      _volume = volume;
      _upsInFlight = 0;
    }
    if (muted != null) _muted = muted;
    final last = _lastCommand;
    if (away || last == null || clock().difference(last) > badgeWindow) return;
    badge.value = ReceiverVolumeBadge(volume: _volume, muted: _muted);
  }

  /// Settings' "Test": opens its own short connection to [host]:[port] and
  /// asks for the volume.
  Future<ReceiverTestResult> test(String host, int port, {Duration timeout = connectTimeout}) async {
    Socket? socket;
    try {
      socket = await connect(host, port, timeout);
      final reader = EiscpReader();
      final done = Completer<ReceiverTestResult>();
      bool? muted;
      final sub = socket.listen(
        (chunk) {
          for (final message in reader.add(chunk)) {
            muted = Eiscp.mutedOf(message) ?? muted;
            final volume = Eiscp.volumeOf(message);
            if (message.startsWith('MVL') && !done.isCompleted) {
              done.complete(ReceiverTestResult(reached: true, volume: volume, muted: muted));
            }
          }
        },
        onError: (_) {},
        cancelOnError: true,
      );
      socket.add(Eiscp.encode(Eiscp.muteQuery));
      socket.add(Eiscp.encode(Eiscp.volumeQuery));
      final result = await done.future.timeout(timeout, onTimeout: () => const ReceiverTestResult(reached: false));
      await sub.cancel();
      return result;
    } on Object catch (e) {
      appLogger.w('Receiver volume: test of $host:$port failed', error: e);
      return const ReceiverTestResult(reached: false);
    } finally {
      socket?.destroy();
    }
  }

  /// Settings' "Find receiver": the eISCP discovery broadcast on the LAN;
  /// every Onkyo / Integra / Pioneer receiver answers with its model.
  static Future<List<FoundReceiver>> discover({Duration timeout = const Duration(seconds: 2)}) async {
    final found = <String, FoundReceiver>{};
    RawDatagramSocket? socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;
      final udp = socket;
      final sub = udp.listen((event) {
        if (event != RawSocketEvent.read) return;
        final datagram = udp.receive();
        if (datagram == null) return;
        for (final message in EiscpReader().add(datagram.data)) {
          final receiver = FoundReceiver.parse(message, datagram.address.address);
          if (receiver != null) found[receiver.address] = receiver;
        }
      });
      udp.send(Eiscp.discoveryPacket(), InternetAddress('255.255.255.255'), Eiscp.defaultPort);
      await Future<void>.delayed(timeout);
      await sub.cancel();
    } on Object catch (e) {
      appLogger.w('Receiver volume: discovery failed', error: e);
    } finally {
      socket?.close();
    }
    return found.values.toList();
  }

  /// Ends everything (tests).
  @visibleForTesting
  Future<void> reset() async {
    _active = false;
    _windowsMode = false;
    _captured = false;
    _shellTimer?.cancel();
    _shellTimer = null;
    _stopAllRepeats();
    _queue.clear();
    _sendTimer?.cancel();
    _sendTimer = null;
    _lastSent = null;
    _lastCommand = null;
    _lastPress.clear();
    _seenSources.clear();
    _disconnect();
    badge.value = null;
    away = false;
  }
}
