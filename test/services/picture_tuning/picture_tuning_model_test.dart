import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_catalog.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';

void main() {
  PictureTuningRow row(String property) => pictureTuningRows.firstWhere((r) => r.property == property);

  group('rows', () {
    test('every row starts with "not set" and has a unique property', () {
      expect(pictureTuningRows.map((r) => r.property).toSet(), hasLength(pictureTuningRows.length));
      for (final r in pictureTuningRows) {
        expect(r.values.first, isNull, reason: r.property);
        expect(r.values.skip(1).every((v) => v != null), isTrue, reason: r.property);
      }
    });

    test('ranges follow the plan', () {
      final peak = row('target-peak');
      expect(peak.values, containsAll(['auto', '50', '400']));
      expect(peak.values.where((v) => v != null && v != 'auto'), hasLength(71)); // 50..400 step 5
      expect(row('hdr-contrast-recovery').values.last, '2.00');
      expect(row('brightness').values, containsAll(['-20', '0', '20']));
      expect(row('tone-mapping').values, contains('st2094-40'));
      expect(row('gamut-mapping-mode').values, contains('warn'));
    });

    test('a first nudge on a number starts next to what mpv holds now', () {
      final brightness = row('brightness');
      expect(brightness.step(null, 1, baseline: '0'), '1');
      expect(brightness.step(null, -1, baseline: '0'), '-1');
      final recovery = row('hdr-contrast-recovery');
      // mpv reports 0.300000; the list holds 0.30.
      expect(recovery.step(null, 1, baseline: '0.300000'), '0.35');
      expect(recovery.step(null, -1, baseline: '0.300000'), '0.25');
    });

    test('stepping stops at the ends and left of the first value is "not set"', () {
      final brightness = row('brightness');
      expect(brightness.step('20', 1), '20');
      expect(brightness.step('-20', -1), isNull);
      final peak = row('target-peak');
      expect(peak.step(null, 1, baseline: 'auto'), '50');
      expect(peak.step('auto', -1), isNull);
    });

    test('OK on a choice cycles round through "not set"', () {
      final deband = row('deband');
      expect(deband.cycle(null), 'no');
      expect(deband.cycle('no'), 'yes');
      expect(deband.cycle('yes'), isNull);
    });

    test('a value missing from the list lands on the nearest one', () {
      expect(row('target-peak').indexOf('112'), row('target-peak').values.indexOf('110'));
      expect(row('tone-mapping').indexOf('something-new'), 0);
    });

    test('values read cleanly', () {
      expect(formatPictureTuningValue(row('target-peak'), '110'), '110 nits');
      expect(formatPictureTuningValue(row('target-contrast'), '4000'), '4000 : 1');
      expect(formatPictureTuningValue(row('hdr-peak-percentile'), '99.995000'), '99.995');
      expect(formatPictureTuningValue(row('hdr-contrast-recovery'), '0.300000'), '0.3');
      expect(formatPictureTuningValue(row('target-peak'), 'auto'), 'auto');
      expect(formatPictureTuningValue(row('tone-mapping'), 'spline'), 'spline');
    });
  });

  group('content type', () {
    test('SDR, HDR10, HDR10+ and Dolby Vision are told apart', () {
      expect(
        detectPictureContentType(gamma: 'bt.1886', dolbyVisionProfile: null, sceneMax: const []),
        PictureContentType.sdr,
      );
      expect(
        detectPictureContentType(gamma: 'pq', dolbyVisionProfile: null, sceneMax: const ['0', '0', '0']),
        PictureContentType.hdr,
      );
      expect(
        detectPictureContentType(gamma: 'hlg', dolbyVisionProfile: null, sceneMax: const []),
        PictureContentType.hdr,
      );
      expect(
        detectPictureContentType(gamma: 'pq', dolbyVisionProfile: null, sceneMax: const ['0', '812.5', '0']),
        PictureContentType.hdr10Plus,
      );
      expect(
        detectPictureContentType(gamma: 'pq', dolbyVisionProfile: '8', sceneMax: const []),
        PictureContentType.dolbyVision,
      );
      // Profile 7 isn't reshaped by this libmpv, so it counts as plain HDR10.
      expect(
        detectPictureContentType(gamma: 'pq', dolbyVisionProfile: '7', sceneMax: const []),
        PictureContentType.hdr,
      );
    });

    test('nothing known yet reads as SDR', () {
      expect(
        detectPictureContentType(gamma: null, dolbyVisionProfile: null, sceneMax: const []),
        PictureContentType.sdr,
      );
    });
  });

  group('presets', () {
    test('round trip through JSON', () {
      const presets = PictureTuningPresets(
        active: 'Dark films',
        presets: {
          'Theater': PictureTuningPreset({
            PictureContentType.hdr: {'target-peak': '110', 'tone-mapping': 'spline'},
            PictureContentType.sdr: {'brightness': '2'},
          }),
          'Dark films': PictureTuningPreset({
            PictureContentType.dolbyVision: {'hdr-compute-peak': 'no'},
          }),
        },
      );
      final decoded = PictureTuningPresets.fromJson(json.decode(json.encode(presets.toJson())));
      expect(decoded.active, 'Dark films');
      expect(decoded.presets.keys, containsAll(['Theater', 'Dark films']));
      expect(decoded.presets['Theater']!.valuesFor(PictureContentType.hdr), {
        'target-peak': '110',
        'tone-mapping': 'spline',
      });
      expect(decoded.activePreset.valuesFor(PictureContentType.dolbyVision), {'hdr-compute-peak': 'no'});
      expect(decoded.activePreset.valuesFor(PictureContentType.sdr), isEmpty);
    });

    test('a stored file can only set tuner properties', () {
      final decoded = PictureTuningPresets.fromJson({
        'active': 'Theater',
        'presets': {
          'Theater': {
            'hdr': {'target-peak': '120', 'vo': 'gpu', 'script': 'evil.lua'},
            'nonsense': {'brightness': '3'},
          },
        },
      });
      expect(decoded.activePreset.valuesFor(PictureContentType.hdr), {'target-peak': '120'});
      expect(decoded.activePreset.values.keys, [PictureContentType.hdr]);
    });

    test('broken input falls back to an empty store', () {
      expect(PictureTuningPresets.fromJson('nope').presets, isEmpty);
      expect(PictureTuningPresets.fromJson(null).active, PictureTuningPresets.defaultPresetName);
      expect(PictureTuningPresets.fromJson({'active': '  ', 'presets': 3}).active, 'Theater');
    });

    test('the active preset is listed even before anything is saved', () {
      expect(PictureTuningPresets.empty.names, ['Theater']);
      const presets = PictureTuningPresets(
        active: 'Theater',
        presets: {'bright': PictureTuningPreset(), 'Anime': PictureTuningPreset()},
      );
      expect(presets.names, ['Theater', 'Anime', 'bright']);
      expect(presets.withActive('Night').names, ['Night', 'Anime', 'bright']);
    });

    test('saving empty values for a type drops that type', () {
      const preset = PictureTuningPreset({
        PictureContentType.hdr: {'target-peak': '110'},
      });
      final cleared = preset.withValues(PictureContentType.hdr, const {});
      expect(cleared.isEmpty, isTrue);
      expect(cleared.toJson(), isEmpty);
    });
  });
}
