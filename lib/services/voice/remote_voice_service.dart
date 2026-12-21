import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../utils/app_logger.dart';
import '../settings_service.dart';
import '../voice_search_service.dart';
import 'atvv_protocol.dart';
import 'whisper_client.dart';

/// What happened with one press of the remote's mic.
sealed class RemoteVoiceEvent {
  const RemoteVoiceEvent();
}

/// The remote started sending the mic (the button is held).
class RemoteVoiceStarted extends RemoteVoiceEvent {
  const RemoteVoiceStarted();
}

/// The button was let go; the clip is with the speech server.
class RemoteVoiceTranscribing extends RemoteVoiceEvent {
  const RemoteVoiceTranscribing();
}

/// The words that were said.
class RemoteVoiceHeard extends RemoteVoiceEvent {
  final String text;
  const RemoteVoiceHeard(this.text);
}

/// Too short, silence, or nothing recognisable.
class RemoteVoiceNothing extends RemoteVoiceEvent {
  const RemoteVoiceNothing();
}

/// The speech server could not be reached or failed.
class RemoteVoiceFailed extends RemoteVoiceEvent {
  final String reason;
  const RemoteVoiceFailed(this.reason);
}

/// A remote button Windows does not turn into a key (PLAN_SHA_94b): Home,
/// Search, the YouTube and Netflix buttons, Power, Mute. [usage] is the HID
/// consumer-page usage.
class RemoteButtonPressed extends RemoteVoiceEvent {
  final int usage;
  const RemoteButtonPressed(this.usage);

  static const home = 0x223;
  static const search = 0x221;
  static const youtube = 0x77;
  static const netflix = 0x78;
  static const power = 0x30;
  static const mute = 0xE2;
}

/// Voice search from a Google TV remote on Windows (PLAN_SHA_94,
/// local/plans/remote-voice-windows.md).
///
/// The runner (windows/runner/voice/atvv_remote.cpp) holds the Bluetooth link
/// and hands over raw notifications on `com.plezy/atvv_remote`; this service
/// runs the ATVV protocol ([AtvvSession]), turns the clip into a WAV and asks a
/// whisper.cpp-compatible server ([WhisperClient]) for the words.
///
/// The remote pushes: holding the mic starts a clip whatever Plezy is showing.
/// [events] reports each press; MainScreen decides whether to show it (not
/// during playback - Adrian, 2026-12-21: "Ignore it").
class RemoteVoiceService {
  RemoteVoiceService._();

  static final RemoteVoiceService instance = RemoteVoiceService._();

  static const _channel = MethodChannel('com.plezy/atvv_remote');

  /// Clips shorter than this are a tap, not speech; the tiny Whisper model
  /// invents words on near-silence.
  static const minSpeech = Duration(milliseconds: 400);

  final _events = StreamController<RemoteVoiceEvent>.broadcast();
  final _session = AtvvSession();
  bool _started = false;
  Timer? _timeoutTimer;

  /// Each press of the remote's mic, from start to words.
  Stream<RemoteVoiceEvent> get events => _events.stream;

  /// Whether the remote is streaming the mic right now.
  bool get listening => _session.streaming;

  @visibleForTesting
  WhisperClient Function(Uri endpoint) whisperFactory = WhisperClient.new;

  @visibleForTesting
  Future<void> Function(Uint8List bytes) writeToRemote = (bytes) async {
    await _channel.invokeMethod<bool>('write', bytes);
  };

  /// Starts looking for a paired remote with Google's voice service. Windows
  /// only; safe to call more than once.
  Future<void> start() async {
    if (_started || !Platform.isWindows) return;
    _started = true;
    _channel.setMethodCallHandler(_onNativeCall);
    try {
      await _channel.invokeMethod<bool>('start');
      appLogger.i('Remote voice: looking for a Google TV remote');
    } on MissingPluginException {
      appLogger.w('Remote voice: runner has no ATVV channel');
    } on PlatformException catch (e) {
      appLogger.w('Remote voice: start failed', error: e);
    }
  }

  Future<void> _onNativeCall(MethodCall call) async {
    if (call.method != 'onEvent') return;
    final args = call.arguments;
    if (args is! Map) return;
    await handleNativeEvent(
      kind: args['kind'] as String? ?? '',
      data: args['data'] is Uint8List ? args['data'] as Uint8List : Uint8List(0),
      text: args['text'] as String? ?? '',
      value: args['value'] is int ? args['value'] as int : 0,
    );
  }

  /// While another source (the SHIELD) is on screen, the runner stops turning
  /// the remote's d-pad into keys so Plezy's focus doesn't move unseen.
  Future<void> setAway(bool away) async {
    if (!_started) return;
    try {
      await _channel.invokeMethod<bool>('setAway', away);
    } on Exception catch (e) {
      appLogger.w('Remote voice: setAway failed', error: e);
    }
  }

  /// One notification from the runner. Public for tests.
  @visibleForTesting
  Future<void> handleNativeEvent({
    required String kind,
    Uint8List? data,
    String text = '',
    int value = 0,
    DateTime? now,
  }) async {
    final bytes = data ?? Uint8List(0);
    switch (kind) {
      case 'attached':
        appLogger.i('Remote voice: found "$text"');
      case 'subscribed':
        if (value == 1) {
          // Asking for the capabilities also tells the remote a voice host is
          // here; done after each (re)subscribe.
          await _write(AtvvCommand.getCaps, 'GET_CAPS');
        }
      case 'conn':
        appLogger.d('Remote voice: remote ${value == 1 ? 'connected' : 'asleep/disconnected'}');
      case 'log':
        appLogger.w('Remote voice: $text');
      case 'ctl':
        await _run(_session.onControl(bytes, now: now));
      case 'rx':
        await _run(_session.onAudio(bytes));
      case 'button':
        appLogger.d('Remote voice: button 0x${value.toRadixString(16)}');
        _events.add(RemoteButtonPressed(value));
    }
  }

  Future<void> _run(List<AtvvAction> actions) async {
    for (final action in actions) {
      switch (action) {
        case AtvvWrite(:final bytes, :final label):
          await _write(bytes, label);
        case AtvvUtteranceStarted(:final sampleRate):
          appLogger.i('Remote voice: mic open ($sampleRate Hz)');
          _armTimeout();
          _events.add(const RemoteVoiceStarted());
        case AtvvUtteranceEnded():
          _timeoutTimer?.cancel();
          unawaited(_transcribe(action));
        case AtvvNote(:final message):
          appLogger.d('Remote voice: $message');
      }
    }
  }

  void _armTimeout() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_session.streaming) {
        timer.cancel();
        return;
      }
      unawaited(_run(_session.checkTimeout(DateTime.now())));
    });
  }

  Future<void> _write(Uint8List bytes, String label) async {
    try {
      await writeToRemote(bytes);
    } on Exception catch (e) {
      appLogger.w('Remote voice: $label write failed', error: e);
    }
  }

  Future<void> _transcribe(AtvvUtteranceEnded clip) async {
    appLogger.i('Remote voice: mic closed after ${clip.duration.inMilliseconds} ms');
    if (clip.duration < minSpeech) {
      _events.add(const RemoteVoiceNothing());
      return;
    }
    _events.add(const RemoteVoiceTranscribing());
    final settings = await SettingsService.getInstance();
    final endpoint = Uri.tryParse(settings.read(SettingsService.voiceSpeechServer).trim());
    if (endpoint == null || !endpoint.hasScheme) {
      _events.add(const RemoteVoiceFailed('the speech server address is not a URL'));
      return;
    }
    final started = DateTime.now();
    try {
      final text = await whisperFactory(endpoint).transcribe(pcmToWav(clip.samples, clip.sampleRate));
      // Length only: what someone says stays out of the log.
      appLogger.i(
        'Remote voice: speech server answered in ${DateTime.now().difference(started).inMilliseconds} ms, '
        '${text == null ? 'nothing' : '${text.length} chars'}',
      );
      _events.add(text == null ? const RemoteVoiceNothing() : RemoteVoiceHeard(text));
    } on WhisperUnavailableException catch (e) {
      appLogger.w('Remote voice: speech server failed: ${e.message}');
      _events.add(RemoteVoiceFailed(e.message));
    }
  }

  /// The listening card's view of the current press: a pulse while the mic is
  /// open (and at once if it already is), then the end.
  Stream<VoiceSearchEvent> cardEvents() async* {
    if (listening) yield const VoiceSearchEvent(VoiceSearchEventType.speech);
    await for (final event in events) {
      switch (event) {
        case RemoteVoiceStarted():
          yield const VoiceSearchEvent(VoiceSearchEventType.speech);
        case RemoteVoiceTranscribing():
          yield const VoiceSearchEvent(VoiceSearchEventType.end);
        case RemoteVoiceHeard(:final text):
          yield VoiceSearchEvent(VoiceSearchEventType.partial, text);
        case RemoteVoiceNothing() || RemoteVoiceFailed() || RemoteButtonPressed():
          break;
      }
    }
  }

  /// Resolves with the outcome of the current (or next) press, or nothing
  /// after [timeout].
  Future<VoiceSearchResult> nextResult({Duration timeout = const Duration(seconds: 30)}) {
    return events
        .where((e) => e is RemoteVoiceHeard || e is RemoteVoiceNothing || e is RemoteVoiceFailed)
        .first
        .timeout(timeout, onTimeout: () => const RemoteVoiceNothing())
        .then(
          (event) => switch (event) {
            RemoteVoiceHeard(:final text) => VoiceSearchResult(VoiceSearchOutcome.heard, text),
            RemoteVoiceFailed() => const VoiceSearchResult(VoiceSearchOutcome.failed),
            _ => const VoiceSearchResult(VoiceSearchOutcome.nothing),
          },
        );
  }
}
