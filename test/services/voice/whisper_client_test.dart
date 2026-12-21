import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plezy/services/voice/whisper_client.dart';

void main() {
  final endpoint = Uri.parse('http://127.0.0.1:8178/inference');
  final wav = Uint8List.fromList(List.filled(64, 0));

  WhisperClient clientAnswering(http.Response Function(http.Request) answer) =>
      WhisperClient(endpoint, clientFactory: () => MockClient((request) async => answer(request)));

  test('posts the clip as multipart and returns the cleaned words', () async {
    late http.Request seen;
    final client = clientAnswering((request) {
      seen = request;
      return http.Response(jsonEncode({'text': ' Blade Runner.\n'}), 200);
    });
    expect(await client.transcribe(wav), 'Blade Runner');
    expect(seen.method, 'POST');
    expect(seen.url, endpoint);
    expect(seen.headers['content-type'], startsWith('multipart/form-data'));
    final body = latin1.decode(seen.bodyBytes);
    expect(body, contains('name="file"; filename="voice.wav"'));
    expect(body, contains('name="response_format"'));
  });

  test('silence tags mean nothing was heard', () async {
    final client = clientAnswering((_) => http.Response(jsonEncode({'text': ' [BLANK_AUDIO]\n'}), 200));
    expect(await client.transcribe(wav), isNull);
  });

  test('a server error is reported as unavailable', () async {
    final client = clientAnswering((_) => http.Response('boom', 500));
    expect(client.transcribe(wav), throwsA(isA<WhisperUnavailableException>()));
  });

  test('an answer that is not JSON is reported as unavailable', () async {
    final client = clientAnswering((_) => http.Response('<html>', 200));
    expect(client.transcribe(wav), throwsA(isA<WhisperUnavailableException>()));
  });

  test('a connection failure is reported as unavailable', () async {
    final client = WhisperClient(
      endpoint,
      clientFactory: () => MockClient((_) async => throw http.ClientException('refused')),
    );
    expect(client.transcribe(wav), throwsA(isA<WhisperUnavailableException>()));
  });

  group('cleanTranscript', () {
    test('drops tags, quotes and end punctuation', () {
      expect(WhisperClient.cleanTranscript(' (music) The Matrix! '), 'The Matrix');
      expect(WhisperClient.cleanTranscript('"Alien."'), 'Alien');
      expect(WhisperClient.cleanTranscript('*laughs* Star Wars...'), 'Star Wars');
    });

    test('keeps punctuation inside a title', () {
      expect(WhisperClient.cleanTranscript('Mission: Impossible.'), 'Mission: Impossible');
    });

    test('nothing left is null', () {
      expect(WhisperClient.cleanTranscript('[BLANK_AUDIO]'), isNull);
      expect(WhisperClient.cleanTranscript('  .  '), isNull);
    });
  });
}
