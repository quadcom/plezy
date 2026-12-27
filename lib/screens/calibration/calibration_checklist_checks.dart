import '../../services/calibration/calibration_math.dart';

/// How the checklist reads Home Assistant's projector values
/// (auto-calibration.md Amendment 15). Values are compared loosely ("BT.2020",
/// "bt2020" and "bt_2020" are the same) and shown as sent.
abstract final class ChecklistChecks {
  /// The Sony's names for the enhancer keys ha-plezy sends; an unknown key is
  /// shown as sent. Menu names are the projector's own words, not translated.
  static const _enhancerNames = {
    'contrastEnhancer': 'Contrast Enhancer',
    'dynamicHdrEnhancer': 'Dynamic HDR Enhancer',
    'motionflow': 'Motionflow',
    'realityCreation': 'Reality Creation',
    'noiseReduction': 'NR',
    'smoothGradation': 'Smooth Gradation',
  };

  static String enhancerName(String key) => _enhancerNames[key] ?? key;

  static String _plain(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static bool isOff(String value) => _plain(value) == 'off';

  /// The enhancers that are not off, as "Name (state)", in the order sent.
  static List<String> enhancersOn(Map<String, String>? enhancers) => [
    for (final e in (enhancers ?? const <String, String>{}).entries)
      if (!isOff(e.value)) '${enhancerName(e.key)} (${e.value})',
  ];

  static bool colourTempOk(String value) => _plain(value) == 'd65';

  /// True when the Sony's Color Space matches the run's target primaries.
  static bool colourSpaceOk(String value, CalibrationPrimaries primaries) {
    final plain = _plain(value).replaceFirst(RegExp('^rec'), 'bt');
    return plain == (primaries == CalibrationPrimaries.bt2020 ? 'bt2020' : 'bt709');
  }

  /// True when the Sony's Gamma Correction matches [sonyGamma] ("2.4" or "2.2").
  /// "2.4", "2_4" and "Gamma 2.40" all read as 2.4.
  static bool gammaOk(String value, String sonyGamma) {
    double? number(String s) {
      final m = RegExp(r'(\d+)(?:[._,](\d+))?').firstMatch(s);
      return m == null ? null : double.tryParse('${m.group(1)}.${m.group(2) ?? '0'}');
    }

    final have = number(value);
    final want = number(sonyGamma);
    return have != null && want != null && (have - want).abs() < 0.01;
  }
}
