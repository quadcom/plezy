/// What a new video download should be converted to (local/plans/download-quality-and-folder.md).
///
/// Two device settings feed it: Download quality (a short list of
/// [TranscodeQualityPreset]s) and Download audio ([DownloadAudioFormat]).
/// Original + Original is today's byte-for-byte download.
library;

import '../models/transcode_quality_preset.dart';

/// Sound choice for downloads.
enum DownloadAudioFormat {
  /// The sound track exactly as it is in the file.
  original(null, null),

  /// AAC 5.1: smaller than TrueHD/DTS and plays everywhere.
  surround(6, 384),

  /// AAC stereo: the smallest, for phones, headphones and the car.
  stereo(2, 192);

  const DownloadAudioFormat(this.maxChannels, this.bitrateKbps);

  /// Channel ceiling of the converted track; null for [original].
  final int? maxChannels;

  /// AAC bitrate asked for when the track is converted; null for [original].
  final int? bitrateKbps;

  bool get isOriginal => this == DownloadAudioFormat.original;
}

/// The short quality list Adrian chose (2026-12-11): Original, 1080p 8 Mbps,
/// 720p 3 Mbps, 480p 1.5 Mbps. The player keeps its full list.
const List<TranscodeQualityPreset> downloadQualityChoices = [
  TranscodeQualityPreset.original,
  TranscodeQualityPreset.p1080_8mbps,
  TranscodeQualityPreset.p720_3mbps,
  TranscodeQualityPreset.p480_1_5mbps,
];

/// The pair of download settings in force when a download starts.
class DownloadConversion {
  final TranscodeQualityPreset quality;
  final DownloadAudioFormat audio;

  const DownloadConversion({this.quality = TranscodeQualityPreset.original, this.audio = DownloadAudioFormat.original});

  static const DownloadConversion original = DownloadConversion();

  /// Rebuild the settings a download was converted with from its stored
  /// [DownloadConversionPlan.storageTag]; null or unknown parts read as Original.
  static DownloadConversion fromStorageTag(String? tag) {
    if (tag == null || tag.isEmpty) return original;
    var quality = TranscodeQualityPreset.original;
    var audio = DownloadAudioFormat.original;
    for (final part in tag.split('+')) {
      for (final q in TranscodeQualityPreset.values) {
        if (q.name == part) quality = q;
      }
      for (final a in DownloadAudioFormat.values) {
        if (a.name == part) audio = a;
      }
    }
    return DownloadConversion(quality: quality, audio: audio);
  }

  bool get isOriginal => quality.isOriginal && audio.isOriginal;

  @override
  bool operator ==(Object other) => other is DownloadConversion && other.quality == quality && other.audio == audio;

  @override
  int get hashCode => Object.hash(quality, audio);

  @override
  String toString() => 'DownloadConversion(${quality.name}, ${audio.name})';
}

/// The facts about the chosen file that decide whether converting it helps.
class DownloadSourceFacts {
  /// Video stream bitrate, else the file's overall bitrate, in kbps.
  final int? videoBitrateKbps;
  final int? heightPx;
  final String? audioCodec;
  final int? audioChannels;
  final int? audioBitrateKbps;
  final Duration? runtime;

  const DownloadSourceFacts({
    this.videoBitrateKbps,
    this.heightPx,
    this.audioCodec,
    this.audioChannels,
    this.audioBitrateKbps,
    this.runtime,
  });
}

/// What the download will actually ask the server for, after comparing the
/// settings with the file. Null from [planDownloadConversion] means "download
/// the original file".
class DownloadConversionPlan {
  /// Re-encode the picture to H.264 at [quality]'s caps; false copies it.
  final bool convertVideo;

  /// Re-encode the sound to AAC at [audio]'s caps; false copies it.
  final bool convertAudio;
  final TranscodeQualityPreset quality;
  final DownloadAudioFormat audio;

  /// Rough final size, for the progress bar (the server sends no length).
  final int? estimatedBytes;

  const DownloadConversionPlan({
    required this.convertVideo,
    required this.convertAudio,
    required this.quality,
    required this.audio,
    this.estimatedBytes,
  });

  /// Short label for the download's details, e.g. "720p 3 Mbps · Stereo".
  /// Built by the UI layer from these fields; kept here as stable ids.
  String get storageTag => [if (convertVideo) quality.name, if (convertAudio) audio.name].join('+');
}

/// Codecs a 5.1 download may keep: compact and decoded everywhere.
const _compactSurroundCodecs = {'aac', 'ac3', 'eac3'};

/// Codecs a stereo download may keep when the track is already stereo.
const _compactStereoCodecs = {'aac', 'ac3', 'eac3', 'mp3', 'opus', 'vorbis'};

/// Decide what to convert. Returns null when the original file already meets
/// the settings, so it downloads byte for byte (and can pause and resume).
DownloadConversionPlan? planDownloadConversion(DownloadConversion settings, DownloadSourceFacts source) {
  if (settings.isOriginal) return null;

  final convertVideo =
      !settings.quality.isOriginal &&
      !settings.quality.coversSource(bitrateKbps: source.videoBitrateKbps, heightPx: source.heightPx);

  final codec = source.audioCodec?.toLowerCase();
  final channels = source.audioChannels;
  final bool convertAudio;
  switch (settings.audio) {
    case DownloadAudioFormat.original:
      convertAudio = false;
    case DownloadAudioFormat.surround:
      convertAudio = codec == null || !_compactSurroundCodecs.contains(codec) || (channels != null && channels > 6);
    case DownloadAudioFormat.stereo:
      convertAudio = codec == null || channels == null || channels > 2 || !_compactStereoCodecs.contains(codec);
  }

  if (!convertVideo && !convertAudio) return null;

  return DownloadConversionPlan(
    convertVideo: convertVideo,
    convertAudio: convertAudio,
    quality: settings.quality,
    audio: settings.audio,
    estimatedBytes: _estimateBytes(settings, source, convertVideo: convertVideo, convertAudio: convertAudio),
  );
}

int? _estimateBytes(
  DownloadConversion settings,
  DownloadSourceFacts source, {
  required bool convertVideo,
  required bool convertAudio,
}) {
  final runtime = source.runtime;
  if (runtime == null || runtime <= Duration.zero) return null;
  final videoKbps = convertVideo ? settings.quality.videoBitrateKbps : source.videoBitrateKbps;
  final audioKbps = convertAudio ? settings.audio.bitrateKbps : (source.audioBitrateKbps ?? 640);
  if (videoKbps == null || audioKbps == null) return null;
  return ((videoKbps + audioKbps) * 1000 / 8 * runtime.inMilliseconds / 1000).round();
}
