import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// The speech-to-text server could not be reached or answered with an error.
class WhisperUnavailableException implements Exception {
  final String message;
  const WhisperUnavailableException(this.message);

  @override
  String toString() => 'WhisperUnavailableException: $message';
}

/// Talks to a whisper.cpp-compatible server's `/inference` endpoint: POST the
/// clip as multipart `file` with `response_format=json`, get `{"text": ...}`.
///
/// On Adrian's desk PC that is the server OpenWhispr starts
/// (`whisper-server ... --host 127.0.0.1 --port 8178`), PLAN_SHA_94.
class WhisperClient {
  static const defaultEndpoint = 'http://127.0.0.1:8178/inference';

  final Uri endpoint;
  final http.Client Function() _clientFactory;

  WhisperClient(this.endpoint, {http.Client Function()? clientFactory})
    : _clientFactory = clientFactory ?? http.Client.new;

  /// The words in [wav], cleaned (see [cleanTranscript]), or null when nothing
  /// usable was heard. Throws [WhisperUnavailableException] when the server
  /// can't be reached or fails.
  Future<String?> transcribe(Uint8List wav, {Duration timeout = const Duration(seconds: 15)}) async {
    final client = _clientFactory();
    try {
      final request = http.MultipartRequest('POST', endpoint)
        ..fields['response_format'] = 'json'
        ..fields['temperature'] = '0'
        ..files.add(http.MultipartFile.fromBytes('file', wav, filename: 'voice.wav'));
      final http.StreamedResponse streamed;
      try {
        streamed = await client.send(request).timeout(timeout);
      } on TimeoutException {
        throw WhisperUnavailableException('no answer from $endpoint within ${timeout.inSeconds} s');
      } on Exception catch (e) {
        throw WhisperUnavailableException('could not reach $endpoint: $e');
      }
      final body = await streamed.stream.bytesToString().timeout(timeout);
      if (streamed.statusCode != 200) {
        throw WhisperUnavailableException('$endpoint answered ${streamed.statusCode}');
      }
      final Object? decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        throw WhisperUnavailableException('$endpoint answered something that is not JSON');
      }
      final text = decoded is Map ? decoded['text'] : null;
      return text is String ? cleanTranscript(text) : null;
    } finally {
      client.close();
    }
  }

  /// Whisper adds sentence punctuation and, on silence or noise, bracketed tags
  /// such as `[BLANK_AUDIO]` or `(music)`. A search wants just the words.
  static String? cleanTranscript(String raw) {
    var text = raw.replaceAll(RegExp(r'\[[^\]]*\]|\([^)]*\)|\*[^*]*\*'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    text = text.replaceAll(RegExp(r'^["“”]+|["“”]+$'), '').trim();
    text = text.replaceAll(RegExp(r'[.!?,;:…]+$'), '').trim();
    return text.isEmpty ? null : text;
  }
}
