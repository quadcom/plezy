/// On-screen names for the picture tuner's content kinds, groups and rows,
/// shared by the side panel and the remote / corner readout (PLAN_SHA_104).
library;

import '../../i18n/strings.g.dart';
import 'picture_tuning_catalog.dart';
import 'picture_tuning_presets.dart';

String pictureTuningTypeLabel(PictureContentType type) => switch (type) {
  PictureContentType.sdr => t.pictureTuning.typeSdr,
  PictureContentType.hdr => t.pictureTuning.typeHdr,
  PictureContentType.hdr10Plus => t.pictureTuning.typeHdr10Plus,
  PictureContentType.dolbyVision => t.pictureTuning.typeDolbyVision,
};

String pictureTuningGroupLabel(PictureTuningGroup group) => switch (group) {
  PictureTuningGroup.output => t.pictureTuning.groups.output,
  PictureTuningGroup.toneCurve => t.pictureTuning.groups.toneCurve,
  PictureTuningGroup.sceneMeasuring => t.pictureTuning.groups.sceneMeasuring,
  PictureTuningGroup.contrast => t.pictureTuning.groups.contrast,
  PictureTuningGroup.colour => t.pictureTuning.groups.colour,
  PictureTuningGroup.cleanUp => t.pictureTuning.groups.cleanUp,
  PictureTuningGroup.basic => t.pictureTuning.groups.basic,
};

/// A row's value as the panel and the corner readout show it
/// (tone-map-tuner.md Amendment 5). A value equal to [calibrated] (the
/// calibration's own, which is this row's Default) is marked "(calibrated)";
/// "not set" shows the number mpv uses then ([defaultNumber]) when known.
String pictureTuningValueText(PictureTuningRow row, String? value, {String? defaultNumber, String? calibrated}) {
  if (value != null) {
    final text = formatPictureTuningValue(row, value);
    return value == calibrated ? t.pictureTuning.calibratedValue(value: text) : text;
  }
  if (defaultNumber == null) return t.pictureTuning.notSet;
  return '${t.pictureTuning.notSet} · ${formatPictureTuningValue(row, defaultNumber)}';
}

String pictureTuningRowLabel(String property) {
  return switch (property) {
    'target-peak' => t.pictureTuning.rows.targetPeak,
    'target-contrast' => t.pictureTuning.rows.targetContrast,
    'target-prim' => t.pictureTuning.rows.targetPrim,
    'target-trc' => t.pictureTuning.rows.targetTrc,
    'tone-mapping' => t.pictureTuning.rows.toneMapping,
    'tone-mapping-param' => t.pictureTuning.rows.toneMappingParam,
    'hdr-compute-peak' => t.pictureTuning.rows.hdrComputePeak,
    'hdr-peak-percentile' => t.pictureTuning.rows.hdrPeakPercentile,
    'hdr-peak-decay-rate' => t.pictureTuning.rows.hdrPeakDecayRate,
    'hdr-scene-threshold-low' => t.pictureTuning.rows.hdrSceneThresholdLow,
    'hdr-scene-threshold-high' => t.pictureTuning.rows.hdrSceneThresholdHigh,
    'hdr-contrast-recovery' => t.pictureTuning.rows.hdrContrastRecovery,
    'hdr-contrast-smoothness' => t.pictureTuning.rows.hdrContrastSmoothness,
    'gamut-mapping-mode' => t.pictureTuning.rows.gamutMappingMode,
    'deband' => t.pictureTuning.rows.deband,
    'deband-iterations' => t.pictureTuning.rows.debandIterations,
    'deband-threshold' => t.pictureTuning.rows.debandThreshold,
    'brightness' => t.pictureTuning.rows.brightness,
    'contrast' => t.pictureTuning.rows.contrast,
    'saturation' => t.pictureTuning.rows.saturation,
    'gamma' => t.pictureTuning.rows.gamma,
    _ => property,
  };
}
