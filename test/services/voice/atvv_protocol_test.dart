import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/voice/atvv_protocol.dart';

// Synthetic test vectors only: no recorded voice is committed (PLAN_SHA_94).

/// A plain IMA ADPCM encoder (high nibble first), to make test input.
Uint8List _encode(List<int> samples) {
  const steps = [
    7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, //
    118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, //
    963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, //
    5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385, //
    24623, 27086, 29794, 32767,
  ];
  const shift = [-1, -1, -1, -1, 2, 4, 6, 8];
  var pred = 0;
  var index = 0;
  int code(int sample) {
    final step = steps[index];
    var diff = sample - pred;
    var n = 0;
    if (diff < 0) {
      n = 8;
      diff = -diff;
    }
    var delta = step >> 3;
    if (diff >= step) {
      n |= 4;
      diff -= step;
      delta += step;
    }
    if (diff >= step >> 1) {
      n |= 2;
      diff -= step >> 1;
      delta += step >> 1;
    }
    if (diff >= step >> 2) {
      n |= 1;
      delta += step >> 2;
    }
    pred = (n & 8 != 0 ? pred - delta : pred + delta).clamp(-32768, 32767);
    index = (index + shift[n & 7]).clamp(0, 88);
    return n;
  }

  final out = <int>[];
  for (var i = 0; i + 1 < samples.length; i += 2) {
    out.add((code(samples[i]) << 4) | code(samples[i + 1]));
  }
  return Uint8List.fromList(out);
}

List<int> _sine(int count, int rate, {double freq = 440, int amplitude = 8000}) => [
  for (var i = 0; i < count; i++) (amplitude * sin(2 * pi * freq * i / rate)).round(),
];

Uint8List _b(List<int> bytes) => Uint8List.fromList(bytes);

void main() {
  group('AtvvCaps', () {
    test('parses the Google TV Streamer remote answer (v1.0)', () {
      final caps = AtvvCaps.parse(_b([0x0b, 0x01, 0x00, 0x03, 0x03, 0x00, 0xc8, 0x00, 0x00]))!;
      expect(caps.version, 0x0100);
      expect(caps.codecs, 3);
      expect(caps.interactionModel, 3);
      expect(caps.frameSize, 200);
      expect(caps.isV04, isFalse);
    });

    test('v0.4 answer is marked v0.4', () {
      final caps = AtvvCaps.parse(_b([0x0b, 0x00, 0x04, 0x00, 0x01, 0x00, 0x86]))!;
      expect(caps.isV04, isTrue);
    });

    test('not a caps answer', () {
      expect(AtvvCaps.parse(_b([0x04, 0x03, 0x02, 0x01])), isNull);
    });
  });

  group('ImaAdpcmDecoder', () {
    test('first nibbles from a zero state', () {
      final decoder = ImaAdpcmDecoder();
      final out = <int>[];
      // 0x70: nibble 7 (step 7: 0 + 7 + 3 + 1 = +11, index 8), then nibble 0
      // (step 16: +2).
      decoder.decodeInto([0x70], out);
      expect(out, [11, 13]);
      expect(decoder.index, 7);
    });

    test('decodes what a standard encoder produced, closely', () {
      final source = _sine(1600, 16000);
      final decoder = ImaAdpcmDecoder();
      final out = <int>[];
      decoder.decodeInto(_encode(source), out);
      expect(out.length, source.length);
      // ADPCM settles within the first cycles; after that it tracks well.
      var maxError = 0;
      for (var i = 200; i < source.length; i++) {
        maxError = max(maxError, (out[i] - source[i]).abs());
      }
      expect(maxError, lessThan(800));
    });
  });

  group('AtvvSession (v1.0, Streamer remote)', () {
    late AtvvSession session;

    setUp(() {
      session = AtvvSession();
      session.onControl(_b([0x0b, 0x01, 0x00, 0x03, 0x03, 0x00, 0xc8]));
    });

    test('hold to talk: start, audio, stop gives a clip and closes the mic', () {
      final started = session.onControl(_b([0x04, 0x03, 0x02, 0x01]));
      expect(started.single, isA<AtvvUtteranceStarted>().having((a) => a.sampleRate, 'rate', 16000));
      expect(session.streaming, isTrue);

      final audio = _encode(_sine(800, 16000));
      for (var i = 0; i < audio.length; i += 200) {
        session.onAudio(audio.sublist(i, min(i + 200, audio.length)));
      }
      final stopped = session.onControl(_b([0x00, 0x02]));
      final clip = stopped.whereType<AtvvUtteranceEnded>().single;
      expect(clip.samples.length, 800);
      expect(clip.sampleRate, 16000);
      expect(clip.duration, const Duration(milliseconds: 50));
      final close = stopped.whereType<AtvvWrite>().single;
      expect(close.bytes, [0x0d, 0x01]);
      expect(session.streaming, isFalse);
    });

    test('audio outside a clip is ignored', () {
      session.onAudio(_b(List.filled(200, 0x11)));
      expect(session.onControl(_b([0x00, 0x02])), isEmpty);
    });

    test('START_SEARCH while idle asks to open the mic (v1.0 form)', () {
      final actions = session.onControl(_b([0x08]));
      expect(actions.whereType<AtvvWrite>().single.bytes, [0x0c, 0x00]);
    });

    test('AUDIO_SYNC resets the decoder', () {
      session.onControl(_b([0x04, 0x00, 0x01, 0x00]));
      session.onControl(_b([0x0a, 0x01, 0x00, 0x05, 0x03, 0xe8, 0x0a]));
      session.onAudio(_b([0x00]));
      final clip = session.onControl(_b([0x00])).whereType<AtvvUtteranceEnded>().single;
      // Predictor 1000, index 10 (step 19): nibble 0 adds 19 >> 3 = 2.
      expect(clip.samples.first, 1002);
      expect(clip.sampleRate, 8000);
    });

    test('a mic held past the limit is closed', () {
      final t0 = DateTime(2026, 12, 21, 12);
      session.onControl(_b([0x04, 0x03, 0x02, 0x01]), now: t0);
      expect(session.checkTimeout(t0.add(const Duration(seconds: 5))), isEmpty);
      final actions = session.checkTimeout(t0.add(const Duration(seconds: 16)));
      expect(actions.whereType<AtvvUtteranceEnded>(), hasLength(1));
      expect(actions.whereType<AtvvWrite>().single.bytes, [0x0d, 0x01]);
      expect(session.streaming, isFalse);
    });
  });

  group('AtvvSession (v0.4)', () {
    late AtvvSession session;

    setUp(() {
      session = AtvvSession();
      session.onControl(_b([0x0b, 0x00, 0x04, 0x00, 0x01, 0x00, 0x86]));
    });

    test('START_SEARCH opens the mic with a big-endian codec, again closes it', () {
      expect(session.onControl(_b([0x08])).whereType<AtvvWrite>().single.bytes, [0x0c, 0x00, 0x01]);
      session.onControl(_b([0x04]));
      final second = session.onControl(_b([0x08]));
      expect(second.whereType<AtvvUtteranceEnded>(), hasLength(1));
      expect(second.whereType<AtvvWrite>().single.bytes, [0x0d]);
    });

    test('134-byte frames: header resets the decoder, split across notifications', () {
      session.onControl(_b([0x04]));
      final frame = <int>[0x00, 0x01, 0x00, 0x03, 0xe8, 0x0a, ...List.filled(128, 0x00)];
      session.onAudio(_b(frame.sublist(0, 20)));
      session.onAudio(_b(frame.sublist(20)));
      final clip = session.onControl(_b([0x00])).whereType<AtvvUtteranceEnded>().single;
      expect(clip.samples.length, 256);
      expect(clip.samples.first, 1002);
      expect(clip.sampleRate, 8000);
    });
  });

  group('pcmToWav', () {
    test('writes a 16-bit mono WAV header and raises a quiet clip', () {
      final wav = pcmToWav(Int16List.fromList([0, 1000, -1000]), 16000);
      final data = ByteData.sublistView(wav);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(data.getUint16(22, Endian.little), 1);
      expect(data.getUint32(24, Endian.little), 16000);
      expect(data.getUint16(34, Endian.little), 16);
      expect(data.getUint32(40, Endian.little), 6);
      // Peak 1000 -> gain capped at 10x.
      expect(data.getInt16(46, Endian.little), 10000);
      expect(data.getInt16(48, Endian.little), -10000);
    });
  });
}
