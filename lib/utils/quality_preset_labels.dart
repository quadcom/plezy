import 'package:flutter/widgets.dart';

import '../i18n/strings.g.dart';
import '../media/download_conversion.dart';
import '../media/server_conversion.dart';
import '../models/transcode_quality_preset.dart';
import 'codec_utils.dart';
import 'dialogs.dart';
import 'formatters.dart';
import 'resolution_label.dart';

const int _audioBitrateEstimateKbps = 192;

/// User-facing label for a quality preset.
///
/// Examples:
/// - [TranscodeQualityPreset.original] → "Original"
/// - [TranscodeQualityPreset.p720_2mbps] → "720p 2 Mbps"
/// - [TranscodeQualityPreset.p480_1_5mbps] → "480p 1.5 Mbps"
String qualityPresetLabel(TranscodeQualityPreset preset, {int? sourceBitrateKbps}) {
  if (preset.isOriginal) {
    final bitrate = sourceBitrateKbps != null && sourceBitrateKbps > 0
        ? ByteFormatter.formatBitrate(sourceBitrateKbps)
        : null;
    return [t.videoControls.qualityOriginal, ?bitrate].join(' ');
  }
  final height = preset.resolutionHeight?.toString() ?? '';
  final bitrate = _formatBitrate(preset.videoBitrateKbps!);
  return t.videoControls.qualityPresetLabel(resolution: height, bitrate: bitrate);
}

/// Download audio setting label (plan 85): Original / Surround 5.1 / Stereo.
String downloadAudioFormatLabel(DownloadAudioFormat format) => switch (format) {
  DownloadAudioFormat.original => t.settings.downloadAudioOriginal,
  DownloadAudioFormat.surround => t.settings.downloadAudioSurround,
  DownloadAudioFormat.stereo => t.settings.downloadAudioStereo,
};

/// Words for a converted download's stored tag (plan 85), e.g. `720p 3 Mbps · Stereo`.
/// Null for an original file.
String? downloadConversionLabel(String? tag) {
  if (tag == null || tag.isEmpty) return null;
  final conversion = DownloadConversion.fromStorageTag(tag);
  final parts = [
    if (!conversion.quality.isOriginal) qualityPresetLabel(conversion.quality),
    if (!conversion.audio.isOriginal) downloadAudioFormatLabel(conversion.audio),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// What the server is sending, e.g. `Converted by server: 1080p HEVC, 7.1 Mbps`.
///
/// [width], [height] and [codec] are the player's own view of the stream and
/// win over the caps in the server's URL; any of them may still be unknown.
/// With [withReasons] the plain-word reasons follow, e.g. `— outside the house limit`.
String serverConversionLabel(
  ServerConversion conversion, {
  int? width,
  int? height,
  String? codec,
  bool withReasons = true,
}) {
  final resolution = resolutionLabelFromDimensions(
    width != null && width > 0 ? width : conversion.maxWidth,
    height != null && height > 0 ? height : conversion.maxHeight,
  );
  final picture = [
    if (resolution != null) resolutionDisplayLabel(resolution),
    if (codec != null && codec.isNotEmpty) codec,
  ].join(' ');
  final bitrate = conversion.bitrateKbps;
  final details = [
    if (picture.isNotEmpty) picture,
    if (bitrate != null) ByteFormatter.formatBitrate(bitrate),
  ].join(', ');
  final label = details.isEmpty ? t.videoControls.serverConverted : '${t.videoControls.serverConverted}: $details';
  final reasons = withReasons ? conversion.reasons.map(serverConversionReasonLabel).join(', ') : '';
  return reasons.isEmpty ? label : '$label — $reasons';
}

String serverConversionReasonLabel(ServerConversionReason reason) => switch (reason) {
  ServerConversionReason.bitrateLimit => t.videoControls.conversionReasonBitrateLimit,
  ServerConversionReason.sound => t.videoControls.conversionReasonSound,
  ServerConversionReason.picture => t.videoControls.conversionReasonPicture,
  ServerConversionReason.subtitles => t.videoControls.conversionReasonSubtitles,
  ServerConversionReason.discImage => t.videoControls.conversionReasonDiscImage,
};

/// A player's codec name (mpv's `hevc`, ExoPlayer's `video/hevc` or `hvc1.2.4…`)
/// as the short name the picker shows, or null when it says nothing usable.
String? streamVideoCodecLabel(String? codec) {
  if (codec == null || codec.trim().isEmpty) return null;
  final lower = codec.trim().toLowerCase();
  final name = lower.startsWith('video/') ? lower.substring('video/'.length) : lower;
  if (name.contains('hevc') || name.contains('h265') || name.startsWith('hvc1') || name.startsWith('hev1')) {
    return 'HEVC';
  }
  if (name.contains('h264') || name.startsWith('avc')) return 'H.264';
  if (name.startsWith('av01') || name == 'av1') return 'AV1';
  if (name.contains('vp9') || name.startsWith('vp09')) return 'VP9';
  return CodecUtils.formatVideoCodec(name.split(RegExp(r'[\s.(]')).first);
}

String _formatBitrate(int kbps) {
  final mbps = kbps / 1000.0;
  if (mbps >= 10) return mbps.toStringAsFixed(0);
  if (mbps == mbps.roundToDouble()) return mbps.toStringAsFixed(0);
  return mbps.toStringAsFixed(1);
}

/// File-size hint for a quality row, e.g. `3.6 GB (45%)`. Transcode presets
/// append the ratio vs. source so the user can compare at a glance; Original
/// returns the raw source size. Prefers [sourceSizeBytes] when known (the
/// actual file size, matches what File Info shows) and falls back to
/// `bitrate × duration` when only bitrate is available. Returns `null`
/// when inputs are missing.
String? qualityPresetSizeEstimate({
  required TranscodeQualityPreset preset,
  required int? sourceBitrateKbps,
  required int? sourceDurationMs,
  int? sourceSizeBytes,
}) {
  if (preset.isOriginal) {
    if (sourceSizeBytes != null && sourceSizeBytes > 0) {
      return ByteFormatter.formatBytes(sourceSizeBytes);
    }
    if (sourceDurationMs == null || sourceDurationMs <= 0) return null;
    if (sourceBitrateKbps == null || sourceBitrateKbps <= 0) return null;
    return ByteFormatter.formatBytes(sourceBitrateKbps * sourceDurationMs ~/ 8);
  }

  if (sourceDurationMs == null || sourceDurationMs <= 0) return null;
  final videoKbps = preset.videoBitrateKbps;
  if (videoKbps == null) return null;
  final totalKbps = videoKbps + _audioBitrateEstimateKbps;
  final estimatedBytes = totalKbps * sourceDurationMs ~/ 8;
  final size = ByteFormatter.formatBytes(estimatedBytes);

  // Percentage compares estimated transcode size to the same source figure
  // the "Original" row displays — the real file size when known, otherwise
  // the bitrate × duration estimate. Mixing the two bases (real file size
  // vs. bitrate-based estimate) was causing visible mismatches.
  int? sourceBytes;
  if (sourceSizeBytes != null && sourceSizeBytes > 0) {
    sourceBytes = sourceSizeBytes;
  } else if (sourceBitrateKbps != null && sourceBitrateKbps > 0) {
    sourceBytes = sourceBitrateKbps * sourceDurationMs ~/ 8;
  }
  if (sourceBytes != null && sourceBytes > 0) {
    final pct = (estimatedBytes * 100 / sourceBytes).round();
    return '$size ($pct%)';
  }
  return size;
}

/// Quality-preset picker dialog — shares [TranscodeQualityPreset.displayOrder]
/// with the in-player sheet. Returns the selected preset, or `null` if dismissed.
Future<TranscodeQualityPreset?> showQualityPickerDialog(
  BuildContext context, {
  String? title,
  int? sourceBitrateKbps,
  int? sourceDurationMs,
  int? sourceSizeBytes,
}) {
  String labelFor(TranscodeQualityPreset p) {
    final base = qualityPresetLabel(p);
    final size = qualityPresetSizeEstimate(
      preset: p,
      sourceBitrateKbps: sourceBitrateKbps,
      sourceDurationMs: sourceDurationMs,
      sourceSizeBytes: sourceSizeBytes,
    );
    return size == null ? base : toBulletedString([base, size]);
  }

  return showOptionPickerDialog<TranscodeQualityPreset>(
    context,
    title: title ?? t.videoControls.qualityColumnHeader,
    options: TranscodeQualityPreset.displayOrder.map((p) => (icon: null, label: labelFor(p), value: p)).toList(),
  );
}
