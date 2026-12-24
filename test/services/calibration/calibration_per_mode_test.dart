import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_store.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';

/// One calibration per projector picture mode (PLAN_SHA_105).
void main() {
  CalibrationSummary summary(String lut, {double white = 100}) => CalibrationSummary(
    date: DateTime.utc(2026, 12, 23),
    meter: 'i1',
    target: 'bt709|gamma24',
    white: white,
    black: 0.05,
    averageError: 0.8,
    lutPath: lut,
    preset: 'Theater',
  );

  ModeCalibration calibration(String mode, String lut, {double white = 100}) => ModeCalibration(
    mode: mode,
    summary: summary(lut, white: white),
    values: calibrationValues(target: const CalibrationTarget(), white: white, black: 0.05, lutPath: lut),
  );

  group('the calibration in force', () {
    final store = ModeCalibrations.empty
        .withMode(calibration('Reference', 'ref.cube'))
        .withMode(calibration(unnamedPictureMode, 'unnamed.cube'));

    test("a known mode gets its own calibration, never another mode's", () {
      expect(store.forMode('Reference')!.values['target-lut'], 'ref.cube');
      expect(store.forMode('Bright Cinema'), isNull);
    });

    test('the unnamed calibration applies only while no mode is known', () {
      expect(store.forMode(null)!.values['target-lut'], 'unnamed.cube');
      expect(store.forMode('Reference')!.values['target-lut'], isNot('unnamed.cube'));
    });

    test('modes list the unnamed one last', () {
      expect([for (final c in store.ordered) c.mode], ['Reference', unnamedPictureMode]);
    });

    test('survives JSON, and drops entries without a LUT', () {
      final back = ModeCalibrations.fromJson(jsonDecode(jsonEncode(store.toJson())));
      expect(back.forMode('Reference')!.summary.white, 100);
      expect(back.forMode('Reference')!.values['target-prim'], 'bt.709');
      final broken = ModeCalibrations.fromJson({
        'X': {
          'mode': 'X',
          'summary': summary('x.cube').toJson(),
          'values': {'target-peak': '100'},
        },
      });
      expect(broken.isEmpty, isTrue);
    });
  });

  group('laying a calibration over a preset', () {
    final cal = calibration('Reference', 'ref.cube', white: 108);

    test('LUT, primaries and gamma always follow the calibration', () {
      final out = withCalibration({'target-prim': 'bt.2020', 'tone-mapping': 'spline'}, cal);
      expect(out['target-lut'], 'ref.cube');
      expect(out['target-prim'], 'bt.709');
      expect(out['target-trc'], 'gamma2.4');
      expect(out['tone-mapping'], 'spline');
    });

    test("peak and contrast fill in only where the preset leaves them unset or 'auto'", () {
      expect(withCalibration(const {}, cal)['target-peak'], '108');
      expect(withCalibration({'target-peak': 'auto'}, cal)['target-peak'], '108');
      expect(withCalibration({'target-peak': '80'}, cal)['target-peak'], '80');
    });

    test("without a calibration a preset's old LUT is dropped but its own colours stay", () {
      final out = withCalibration({'target-lut': 'old.cube', 'target-prim': 'bt.2020'}, null);
      expect(out.containsKey('target-lut'), isFalse);
      expect(out['target-prim'], 'bt.2020');
    });
  });

  group('moving a calibration out of the presets', () {
    PictureTuningPresets legacy() {
      final values = {
        ...calibrationValues(target: const CalibrationTarget(), white: 141, black: 0.92, lutPath: 'old.cube'),
        'tone-mapping': 'spline',
      };
      var preset = const PictureTuningPreset();
      for (final type in PictureContentType.values) {
        preset = preset.withValues(type, values);
      }
      return const PictureTuningPresets().withPreset('Theater', preset);
    }

    test('becomes the unnamed mode and leaves the preset its own values', () {
      final moved = migrateLegacyCalibration(
        presets: legacy(),
        calibrations: ModeCalibrations.empty,
        last: summary('old.cube', white: 141),
      )!;
      final unnamed = moved.calibrations.forMode(null)!;
      expect(unnamed.values['target-lut'], 'old.cube');
      expect(unnamed.values['target-peak'], '141');
      final left = moved.presets.activePreset.valuesFor(PictureContentType.hdr);
      expect(left, {'tone-mapping': 'spline'});
    });

    test('does nothing once moved, or with nothing to move', () {
      final moved = migrateLegacyCalibration(presets: legacy(), calibrations: ModeCalibrations.empty, last: null)!;
      expect(migrateLegacyCalibration(presets: moved.presets, calibrations: moved.calibrations, last: null), isNull);
      expect(
        migrateLegacyCalibration(
          presets: const PictureTuningPresets(),
          calibrations: ModeCalibrations.empty,
          last: null,
        ),
        isNull,
      );
    });
  });

  group('picture mode per film', () {
    test('stores, forgets and survives JSON', () {
      var films = FilmProjectorModes.empty.withFilm('a', 'Cinema Film 2').withFilm('b', 'Reference');
      expect(films.modeFor('a'), 'Cinema Film 2');
      films = films.withFilm('a', null);
      expect(films.modeFor('a'), isNull);
      final back = FilmProjectorModes.fromJson(jsonDecode(jsonEncode(films.toJson())));
      expect(back.modeFor('b'), 'Reference');
    });

    test('drops the oldest past the cap', () {
      var films = FilmProjectorModes.empty;
      for (var i = 0; i <= PictureTuningFilmSettings.maxFilms; i++) {
        films = films.withFilm('film$i', 'Reference');
      }
      expect(films.films.length, PictureTuningFilmSettings.maxFilms);
      expect(films.modeFor('film0'), isNull);
    });
  });
}
