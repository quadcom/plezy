/// Reads the facts [planDownloadConversion] needs out of a Jellyfin
/// `MediaSource` JSON object (local/plans/download-quality-and-folder.md).
library;

import '../media/download_conversion.dart';
import '../models/transcode_quality_preset.dart';
import '../utils/json_utils.dart';

/// The audio stream a converted download keeps: the source's
/// `DefaultAudioStreamIndex`, else the first default-flagged audio stream,
/// else the first audio stream. Null when the source lists none.
Map<String, dynamic>? jellyfinDownloadAudioStream(Map<String, dynamic> source) {
  final streams = source['MediaStreams'];
  if (streams is! List) return null;
  final audio = [
    for (final s in streams)
      if (s is Map<String, dynamic> && s['Type'] == 'Audio') s,
  ];
  if (audio.isEmpty) return null;
  final defaultIndex = flexibleInt(source['DefaultAudioStreamIndex']);
  if (defaultIndex != null) {
    for (final s in audio) {
      if (flexibleInt(s['Index']) == defaultIndex) return s;
    }
  }
  for (final s in audio) {
    if (flexibleBool(s['IsDefault'])) return s;
  }
  return audio.first;
}

Map<String, dynamic>? _videoStream(Map<String, dynamic> source) {
  final streams = source['MediaStreams'];
  if (streams is! List) return null;
  for (final s in streams) {
    if (s is Map<String, dynamic> && s['Type'] == 'Video') return s;
  }
  return null;
}

int? _kbps(Object? bps) {
  final value = flexibleInt(bps);
  if (value == null || value <= 0) return null;
  return (value / 1000).round();
}

DownloadSourceFacts jellyfinDownloadSourceFacts(Map<String, dynamic> source) {
  final video = _videoStream(source);
  final audio = jellyfinDownloadAudioStream(source);
  final ticks = flexibleInt(source['RunTimeTicks']);
  return DownloadSourceFacts(
    videoBitrateKbps: _kbps(video?['BitRate']) ?? _kbps(source['Bitrate']),
    heightPx: flexibleInt(video?['Height']),
    audioCodec: audio?['Codec'] as String?,
    audioChannels: flexibleInt(audio?['Channels']),
    audioBitrateKbps: _kbps(audio?['BitRate']),
    // Jellyfin ticks are 100 ns.
    runtime: ticks == null || ticks <= 0 ? null : Duration(microseconds: ticks ~/ 10),
  );
}

/// The size a download at [preset] is capped to. Same as the player's preset except 480p,
/// which downloads at 854x480 so a 16:9 film comes out 854x480 rather than 720x405
/// (agreed with PlezyFin PLAN_PFN_141, 2026-12-11; plan 86).
String? downloadResolutionFor(TranscodeQualityPreset preset) =>
    preset == TranscodeQualityPreset.p480_1_5mbps ? '854x480' : preset.videoResolution;

/// Width/height caps for a preset's `"1920x1080"` resolution string.
({int? width, int? height}) downloadPresetCaps(String? resolution) {
  if (resolution == null) return (width: null, height: null);
  final parts = resolution.split('x');
  if (parts.length != 2) return (width: null, height: null);
  return (width: int.tryParse(parts[0]), height: int.tryParse(parts[1]));
}
