import 'dart:typed_data';

/// Google Voice over BLE ("ATVV"), the voice protocol of Google TV remotes,
/// host side (PLAN_SHA_94, local/plans/remote-voice-windows.md).
///
/// Byte layouts follow the open-source ATVVoice project (github.com/b0o/ATVVoice)
/// and were confirmed on a Google TV Streamer remote on Windows, 2026-12-20:
/// GET_CAPS `0a 01 00 00 03 03` -> CAPS_RESP `0b 01 00 03 03 00 c8` (v1.0, 8 and
/// 16 kHz, hold-to-talk, 200-byte frames); holding the mic sends AUDIO_START
/// `04 03 02 01` by itself, letting go sends AUDIO_STOP `00 02`; audio is IMA
/// ADPCM, high nibble first.
///
/// Pure Dart: the Windows runner only moves bytes (windows/runner/voice/).

/// Commands written to the remote (characteristic AB5E0002).
abstract final class AtvvCommand {
  /// Always asks as v1.0 with both codecs and both talk models; v0.4 remotes
  /// accept the extra byte.
  static final getCaps = Uint8List.fromList([0x0A, 0x01, 0x00, 0x00, 0x03, 0x03]);

  static Uint8List micOpen({required bool v04}) =>
      // v0.4 takes the codec big-endian (0x00 0x01 = 8 kHz ADPCM); v1.0 takes a
      // mode byte (0x00 = playback).
      Uint8List.fromList(v04 ? [0x0C, 0x00, 0x01] : [0x0C, 0x00]);

  static Uint8List micClose({required bool v04, int streamId = 0}) =>
      Uint8List.fromList(v04 ? [0x0D] : [0x0D, streamId]);
}

/// Control signals from the remote (characteristic AB5E0004), first byte.
abstract final class AtvvControl {
  static const audioStop = 0x00;
  static const audioStart = 0x04;
  static const startSearch = 0x08;
  static const audioSync = 0x0A;
  static const capsResp = 0x0B;
  static const micOpenError = 0x0C;
}

class AtvvCaps {
  /// Protocol version as on the wire, e.g. 0x0100 for v1.0, 0x0004 for v0.4.
  final int version;
  final int codecs;
  final int? interactionModel;
  final int? frameSize;

  const AtvvCaps({required this.version, required this.codecs, this.interactionModel, this.frameSize});

  bool get isV04 => version < 0x0100;

  static AtvvCaps? parse(Uint8List data) {
    if (data.length < 4 || data[0] != AtvvControl.capsResp) return null;
    final version = (data[1] << 8) | data[2];
    if (version >= 0x0100 && data.length >= 7) {
      return AtvvCaps(
        version: version,
        codecs: data[3],
        interactionModel: data[4],
        frameSize: (data[5] << 8) | data[6],
      );
    }
    return AtvvCaps(version: version, codecs: data.length >= 5 ? data[4] : data[3]);
  }
}

/// Standard IMA/DVI ADPCM, 4 bits per sample, high nibble first.
class ImaAdpcmDecoder {
  static const _steps = <int>[
    7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, //
    118, 130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, //
    963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, //
    5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385, //
    24623, 27086, 29794, 32767,
  ];
  static const _indexShift = <int>[-1, -1, -1, -1, 2, 4, 6, 8];

  int predictor = 0;
  int index = 0;

  void reset([int predictor = 0, int index = 0]) {
    this.predictor = predictor.clamp(-32768, 32767);
    this.index = index.clamp(0, 88);
  }

  int _nibble(int n) {
    final step = _steps[index];
    var diff = step >> 3;
    if (n & 4 != 0) diff += step;
    if (n & 2 != 0) diff += step >> 1;
    if (n & 1 != 0) diff += step >> 2;
    predictor = (n & 8 != 0 ? predictor - diff : predictor + diff).clamp(-32768, 32767);
    index = (index + _indexShift[n & 7]).clamp(0, 88);
    return predictor;
  }

  /// Decodes [bytes] into [out] (two samples per byte).
  void decodeInto(List<int> bytes, List<int> out) {
    for (final b in bytes) {
      out.add(_nibble(b >> 4));
      out.add(_nibble(b & 0x0F));
    }
  }
}

/// What the host must do after the remote said something.
sealed class AtvvAction {
  const AtvvAction();
}

/// Write these bytes to the remote's command characteristic.
class AtvvWrite extends AtvvAction {
  final Uint8List bytes;
  final String label;
  const AtvvWrite(this.bytes, this.label);
}

/// The remote started streaming the mic.
class AtvvUtteranceStarted extends AtvvAction {
  final int sampleRate;
  const AtvvUtteranceStarted(this.sampleRate);
}

/// The remote stopped; [samples] is 16-bit mono PCM at [sampleRate].
class AtvvUtteranceEnded extends AtvvAction {
  final Int16List samples;
  final int sampleRate;
  const AtvvUtteranceEnded(this.samples, this.sampleRate);

  Duration get duration => Duration(microseconds: samples.length * 1000000 ~/ sampleRate);
}

/// Something worth a log line.
class AtvvNote extends AtvvAction {
  final String message;
  const AtvvNote(this.message);
}

/// One remote's voice session state machine. Feed it control and audio
/// notifications; it answers with the [AtvvAction]s to carry out.
class AtvvSession {
  /// A held mic is cut off after this long, in case AUDIO_STOP never comes.
  static const maxUtterance = Duration(seconds: 15);

  /// v0.4 frames: 6-byte header (seq, pad, predictor, step index) + 128 bytes.
  static const _v04FrameSize = 134;

  AtvvCaps? caps;
  final _decoder = ImaAdpcmDecoder();
  final _samples = <int>[];
  final _pendingV04 = <int>[];
  bool _streaming = false;
  int _sampleRate = 8000;
  int _streamId = 0;
  DateTime? _startedAt;

  bool get streaming => _streaming;
  bool get _v04 => caps?.isV04 ?? false;

  List<AtvvAction> onControl(Uint8List data, {DateTime? now}) {
    if (data.isEmpty) return const [];
    switch (data[0]) {
      case AtvvControl.capsResp:
        final parsed = AtvvCaps.parse(data);
        if (parsed == null) return const [];
        caps = parsed;
        return [
          AtvvNote(
            'caps: version 0x${parsed.version.toRadixString(16).padLeft(4, '0')}, '
            'codecs 0x${parsed.codecs.toRadixString(16)}, model ${parsed.interactionModel}, frame ${parsed.frameSize}',
          ),
        ];
      case AtvvControl.startSearch:
        // Some remotes (v0.4) send START_SEARCH again on release instead of
        // AUDIO_STOP: treat it as the end.
        if (_streaming) {
          return [..._finish(), AtvvWrite(AtvvCommand.micClose(v04: _v04, streamId: _streamId), 'MIC_CLOSE')];
        }
        return [AtvvWrite(AtvvCommand.micOpen(v04: _v04), 'MIC_OPEN')];
      case AtvvControl.audioStart:
        var codec = 1;
        if (!_v04 && data.length >= 4) {
          codec = data[2];
          _streamId = data[3];
        }
        _sampleRate = codec == 2 ? 16000 : 8000;
        _decoder.reset();
        _samples.clear();
        _pendingV04.clear();
        _streaming = true;
        _startedAt = now ?? DateTime.now();
        return [AtvvUtteranceStarted(_sampleRate)];
      case AtvvControl.audioSync:
        if (!_v04 && data.length >= 7) {
          final predictor = ByteData.sublistView(data, 4, 6).getInt16(0);
          _decoder.reset(predictor, data[6]);
        }
        return const [];
      case AtvvControl.audioStop:
        if (!_streaming) return const [];
        return [..._finish(), AtvvWrite(AtvvCommand.micClose(v04: _v04, streamId: _streamId), 'MIC_CLOSE')];
      case AtvvControl.micOpenError:
        return [AtvvNote('MIC_OPEN refused: ${_hex(data)}')];
      default:
        return [AtvvNote('unknown control ${_hex(data)}')];
    }
  }

  List<AtvvAction> onAudio(Uint8List data) {
    if (!_streaming) return const [];
    if (_v04) {
      _pendingV04.addAll(data);
      while (_pendingV04.length >= _v04FrameSize) {
        final frame = _pendingV04.sublist(0, _v04FrameSize);
        _pendingV04.removeRange(0, _v04FrameSize);
        final predictor = ByteData.sublistView(Uint8List.fromList(frame.sublist(3, 5))).getInt16(0);
        _decoder.reset(predictor, frame[5]);
        _decoder.decodeInto(frame.sublist(6), _samples);
      }
    } else {
      _decoder.decodeInto(data, _samples);
    }
    return const [];
  }

  /// Ends a mic that has been held too long (or whose AUDIO_STOP was lost).
  List<AtvvAction> checkTimeout(DateTime now) {
    final started = _startedAt;
    if (!_streaming || started == null || now.difference(started) < maxUtterance) return const [];
    return [
      const AtvvNote('mic held past the limit; closing'),
      ..._finish(),
      AtvvWrite(AtvvCommand.micClose(v04: _v04, streamId: _streamId), 'MIC_CLOSE'),
    ];
  }

  List<AtvvAction> _finish() {
    _streaming = false;
    _startedAt = null;
    final pcm = Int16List.fromList(_samples);
    _samples.clear();
    _pendingV04.clear();
    return [AtvvUtteranceEnded(pcm, _sampleRate)];
  }

  static String _hex(Uint8List data) => data.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
}

/// 16-bit mono PCM -> WAV. The remote's mic is quiet, so [normalise] raises the
/// level so the peak sits near full scale (at most 10x).
Uint8List pcmToWav(Int16List samples, int sampleRate, {bool normalise = true}) {
  var gain = 1.0;
  if (normalise) {
    var peak = 0;
    for (final s in samples) {
      final a = s.abs();
      if (a > peak) peak = a;
    }
    if (peak > 0) gain = (30000 / peak).clamp(1.0, 10.0);
  }
  final dataBytes = samples.length * 2;
  final out = ByteData(44 + dataBytes);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      out.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  out.setUint32(4, 36 + dataBytes, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  out.setUint32(16, 16, Endian.little);
  out.setUint16(20, 1, Endian.little); // PCM
  out.setUint16(22, 1, Endian.little); // mono
  out.setUint32(24, sampleRate, Endian.little);
  out.setUint32(28, sampleRate * 2, Endian.little);
  out.setUint16(32, 2, Endian.little);
  out.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  out.setUint32(40, dataBytes, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    out.setInt16(44 + i * 2, (samples[i] * gain).round().clamp(-32768, 32767), Endian.little);
  }
  return out.buffer.asUint8List();
}
