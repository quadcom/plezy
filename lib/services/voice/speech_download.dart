import 'package:flutter/foundation.dart';

/// One file the built-in speech engine downloads, pinned by size and SHA-256
/// so a changed or damaged file is refused (PLAN_SHA_94 option B).
@immutable
class SpeechDownload {
  final String name;
  final String address;
  final int size;
  final String sha256;

  const SpeechDownload({required this.name, required this.address, required this.size, required this.sha256});

  Uri get url => Uri.parse(address);

  /// Size in whole megabytes, for the settings rows.
  int get megabytes => (size / 1000000).round();
}

/// The speech model the built-in engine loads. Both are English-only
/// whisper.cpp models from the whisper.cpp project's own model repository,
/// pinned to one revision.
enum SpeechModel {
  /// base.en: fast on any CPU, fine for titles.
  standard(
    SpeechDownload(
      name: 'ggml-base.en.bin',
      address:
          'https://huggingface.co/ggerganov/whisper.cpp/resolve/5359861c739e955e79d9a303bcbc70fb988958b1/ggml-base.en.bin',
      size: 147964211,
      sha256: 'a03779c86df3323075f5e796cb2ce5029f00ec8869eee3fdfb897afe36c6d002',
    ),
  ),

  /// small.en, 5-bit: hears odd names better, about twice the work.
  accurate(
    SpeechDownload(
      name: 'ggml-small.en-q5_1.bin',
      address:
          'https://huggingface.co/ggerganov/whisper.cpp/resolve/5359861c739e955e79d9a303bcbc70fb988958b1/ggml-small.en-q5_1.bin',
      size: 190098681,
      sha256: 'bfdff4894dcb76bbf647d56263ea2a96645423f1669176f4844a1bf8e478ad30',
    ),
  );

  final SpeechDownload download;

  const SpeechModel(this.download);
}

/// whisper.cpp's own Windows x64 CPU build (release b5907, 2026-11-20). The
/// CUDA builds are 735 MB and predate the RTX 50 series, so the CPU build is
/// used everywhere: a short search phrase takes well under a second on it.
const speechEngineBinary = SpeechDownload(
  name: 'whisper-bin-x64.zip',
  address: 'https://github.com/ggml-org/whisper.cpp/releases/download/b5907/whisper-bin-x64.zip',
  size: 9168428,
  sha256: 'ecca07b277d943e9b9f4712856a144b857271a6b333104e511e1988e80db582b',
);

/// The folder name the binary unpacks into; a new pin gets a new folder.
const speechEngineRelease = 'whisper-b5907';
