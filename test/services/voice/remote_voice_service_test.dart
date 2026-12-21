import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/services/voice/remote_voice_service.dart';
import 'package:plezy/services/voice/whisper_client.dart';
import 'package:plezy/services/voice_search_service.dart';

import '../../test_helpers/prefs.dart';

Uint8List _b(List<int> bytes) => Uint8List.fromList(bytes);

void main() {
  late RemoteVoiceService service;
  late List<List<int>> writes;
  late List<Uri> endpointsAsked;
  late String spoken;

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
    service = RemoteVoiceService.instance;
    writes = [];
    endpointsAsked = [];
    spoken = ' Blade Runner.\n';
    service.writeToRemote = (bytes) async => writes.add(bytes.toList());
    service.whisperFactory = (endpoint) {
      endpointsAsked.add(endpoint);
      return WhisperClient(
        endpoint,
        clientFactory: () => MockClient((_) async => http.Response(jsonEncode({'text': spoken}), 200)),
      );
    };
    // A fresh session per test: caps first, as after a subscribe.
    await service.handleNativeEvent(kind: 'ctl', data: _b([0x0b, 0x01, 0x00, 0x03, 0x03, 0x00, 0xc8]));
  });

  Future<void> holdAndSpeak(Duration length) async {
    await service.handleNativeEvent(kind: 'ctl', data: _b([0x04, 0x03, 0x02, 0x01]));
    // 16 kHz, two samples per byte.
    final bytes = 16000 * length.inMilliseconds ~/ 1000 ~/ 2;
    for (var sent = 0; sent < bytes; sent += 200) {
      await service.handleNativeEvent(kind: 'rx', data: _b(List.filled(min(200, bytes - sent), 0x71)));
    }
    await service.handleNativeEvent(kind: 'ctl', data: _b([0x00, 0x02]));
  }

  test('subscribing asks the remote for its capabilities', () async {
    await service.handleNativeEvent(kind: 'subscribed', value: 1);
    expect(writes.last, [0x0a, 0x01, 0x00, 0x00, 0x03, 0x03]);
  });

  test('a held mic becomes words from the speech server', () async {
    final events = <RemoteVoiceEvent>[];
    final sub = service.events.listen(events.add);
    final result = service.nextResult();
    await holdAndSpeak(const Duration(seconds: 1));
    expect((await result).text, 'Blade Runner');
    expect((await result).outcome, VoiceSearchOutcome.heard);
    expect(events.first, isA<RemoteVoiceStarted>());
    expect(events, contains(isA<RemoteVoiceTranscribing>()));
    expect(writes.last, [0x0d, 0x01]);
    expect(endpointsAsked.single.toString(), 'http://127.0.0.1:8178/inference');
    await sub.cancel();
  });

  test('a tap too short for speech is nothing, without asking the server', () async {
    final result = service.nextResult();
    await holdAndSpeak(const Duration(milliseconds: 200));
    expect((await result).outcome, VoiceSearchOutcome.nothing);
    expect(endpointsAsked, isEmpty);
  });

  test('silence from the server is nothing', () async {
    spoken = ' [BLANK_AUDIO]\n';
    final result = service.nextResult();
    await holdAndSpeak(const Duration(seconds: 1));
    expect((await result).outcome, VoiceSearchOutcome.nothing);
  });

  test('a speech server address from settings is used', () async {
    final settings = await SettingsService.getInstance();
    await settings.write(SettingsService.voiceSpeechServer, 'http://192.0.2.5:9000/inference');
    final result = service.nextResult();
    await holdAndSpeak(const Duration(seconds: 1));
    await result;
    expect(endpointsAsked.single.toString(), 'http://192.0.2.5:9000/inference');
  });

  test('a remote button Windows has no key for is reported with its usage', () async {
    final next = service.events.firstWhere((e) => e is RemoteButtonPressed);
    await service.handleNativeEvent(kind: 'button', value: RemoteButtonPressed.netflix);
    expect((await next as RemoteButtonPressed).usage, 0x78);
  });

  test('a bad speech server address fails cleanly', () async {
    final settings = await SettingsService.getInstance();
    await settings.write(SettingsService.voiceSpeechServer, 'not a url');
    final result = service.nextResult();
    await holdAndSpeak(const Duration(seconds: 1));
    expect((await result).outcome, VoiceSearchOutcome.failed);
  });
}
