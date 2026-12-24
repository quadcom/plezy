import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_store.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_controller.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';
import 'package:plezy/services/projector/projector_link.dart';
import 'package:plezy/services/settings_service.dart';

import '../../test_helpers/prefs.dart';
import 'fake_tuning_player.dart';

void main() {
  late SettingsService settings;

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
  });

  Future<PictureTuningController> attach(FakeTuningPlayer player, {String? Function()? itemKey}) async {
    final controller = PictureTuningController(player: player, settings: settings, itemKey: itemKey)..attach();
    addTearDown(controller.dispose);
    await Future<void>.delayed(Duration.zero);
    return controller;
  }

  Future<void> savePreset(Map<PictureContentType, Map<String, String>> values, {String name = 'Theater'}) =>
      settings.write(
        SettingsService.pictureTuningPresets,
        PictureTuningPresets(active: name, presets: {name: PictureTuningPreset(values)}),
      );

  test('the settings default to off and empty', () {
    expect(settings.read(SettingsService.advancedPicture), isFalse);
    expect(settings.read(SettingsService.pictureTuningPresets).presets, isEmpty);
  });

  test('with no preset nothing is ever written to mpv', () async {
    final player = FakeTuningPlayer();
    final controller = await attach(player);
    await player.loadFile();
    await player.restart();
    await controller.applyLive(const {});

    expect(controller.available.value, isTrue);
    expect(controller.contentType.value, PictureContentType.hdr);
    expect(player.writes, isEmpty);
  });

  test('the active preset for the playing content type is applied once per file', () async {
    await savePreset({
      PictureContentType.hdr: {'target-peak': '110', 'tone-mapping': 'spline'},
      PictureContentType.sdr: {'brightness': '3'},
    });
    final player = FakeTuningPlayer();
    await attach(player);

    await player.loadFile();
    await player.restart();
    expect(player.writes, containsAll([('target-peak', '110'), ('tone-mapping', 'spline')]));
    expect(player.writes.where((w) => w.$1 == 'brightness'), isEmpty);

    // A seek restarts playback again: no second apply.
    player.writes.clear();
    await player.restart();
    expect(player.writes, isEmpty);
  });

  test('the next file of another type gets its own values and the old ones go back', () async {
    await savePreset({
      PictureContentType.hdr: {'target-peak': '110'},
      PictureContentType.sdr: {'brightness': '3'},
    });
    final player = FakeTuningPlayer();
    final controller = await attach(player);
    await player.loadFile();
    await player.restart();

    player.writes.clear();
    player.properties['video-params/gamma'] = 'bt.1886';
    await player.loadFile();
    await player.restart();

    expect(controller.contentType.value, PictureContentType.sdr);
    expect(player.writes, containsAll([('brightness', '3'), ('target-peak', 'auto')]));
  });

  test('live edits restore what mpv held before when a row goes back to default', () async {
    final player = FakeTuningPlayer();
    final controller = await attach(player);
    await player.loadFile();
    await player.restart();

    await controller.applyLive({'hdr-contrast-recovery': '0.50', 'brightness': '2'});
    expect(player.writes, [('hdr-contrast-recovery', '0.50'), ('brightness', '2')]);

    player.writes.clear();
    await controller.applyLive({'brightness': '2'});
    expect(player.writes, [('hdr-contrast-recovery', '0.300000')]);
    expect(controller.liveValues, {'brightness': '2'});
  });

  test('a Dolby Vision file uses the Dolby Vision values', () async {
    await savePreset({
      PictureContentType.hdr: {'target-peak': '110'},
      PictureContentType.dolbyVision: {'hdr-compute-peak': 'no'},
    });
    final player = FakeTuningPlayer()..properties['current-tracks/video/dolby-vision-profile'] = '8';
    final controller = await attach(player);
    await player.loadFile();
    await player.restart();

    expect(controller.contentType.value, PictureContentType.dolbyVision);
    expect(player.writes, [('hdr-compute-peak', 'no')]);
  });

  test('stays hidden and silent when the output is not gpu-next', () async {
    await savePreset({
      PictureContentType.hdr: {'target-peak': '110'},
    });
    final player = FakeTuningPlayer()..properties['current-vo'] = 'libmpv';
    final controller = await attach(player);
    await player.loadFile();
    await player.restart();

    expect(controller.available.value, isFalse);
    expect(player.writes, isEmpty);
  });

  test('is found from its player and forgotten when disposed', () async {
    final player = FakeTuningPlayer();
    final controller = PictureTuningController(player: player, settings: settings)..attach();
    expect(PictureTuningController.forPlayer(player), same(controller));
    controller.dispose();
    expect(PictureTuningController.forPlayer(player), isNull);
  });

  test('Show curve toggles mpv\'s tone-curve drawing', () async {
    final player = FakeTuningPlayer();
    final controller = await attach(player);
    await controller.setShowCurve(true);
    await controller.setShowCurve(false);
    expect(player.writes, [('tone-mapping-visualize', 'yes'), ('tone-mapping-visualize', 'no')]);
  });

  // Plan 93 Amendment 3: edits are for this playback; per-film values come back.
  test('edits made during one file are gone when the next file starts', () async {
    await savePreset({
      PictureContentType.hdr: {'target-peak': '110'},
    });
    final player = FakeTuningPlayer();
    final controller = await attach(player);
    await player.loadFile();
    await player.restart();
    await controller.applyLive({'target-peak': '200'});
    expect(controller.liveValues, {'target-peak': '200'});

    await player.loadFile();
    await player.restart();
    await Future<void>.delayed(Duration.zero);
    expect(controller.liveValues, {'target-peak': '110'});
  });

  test("a film's own values apply over the preset for that film and not another", () async {
    await savePreset({
      PictureContentType.hdr: {'target-peak': '110', 'brightness': '1'},
    });
    await settings.write(
      SettingsService.pictureTuningFilmSettings,
      const PictureTuningFilmSettings().withFilm('s:film-a', {'target-peak': '90'}),
    );
    var key = 's:film-a';
    final player = FakeTuningPlayer();
    final controller = await attach(player, itemKey: () => key);
    await player.loadFile();
    await player.restart();
    await Future<void>.delayed(Duration.zero);
    expect(controller.liveValues, {'target-peak': '90', 'brightness': '1'});
    expect(controller.currentFilmHasOwnSettings, isTrue);
    expect(controller.presetValuesForCurrent(), {'target-peak': '110', 'brightness': '1'});

    key = 's:film-b';
    await player.loadFile();
    await player.restart();
    await Future<void>.delayed(Duration.zero);
    expect(controller.liveValues, {'target-peak': '110', 'brightness': '1'});
    expect(controller.currentFilmHasOwnSettings, isFalse);
  });

  test('film settings keep only tuner properties and drop the oldest past the cap', () {
    final parsed = PictureTuningFilmSettings.fromJson({
      'a': {'target-peak': '90', 'vf': 'evil'},
      'b': 'broken',
    });
    expect(parsed.films, {
      'a': {'target-peak': '90'},
    });
    var films = PictureTuningFilmSettings.empty;
    for (var i = 0; i <= PictureTuningFilmSettings.maxFilms; i++) {
      films = films.withFilm('f$i', {'target-peak': '90'});
    }
    expect(films.films.length, PictureTuningFilmSettings.maxFilms);
    expect(films.has('f0'), isFalse);
    expect(films.has('f${PictureTuningFilmSettings.maxFilms}'), isTrue);
    expect(PictureTuningFilmSettings.fromJson(films.toJson()).films.length, PictureTuningFilmSettings.maxFilms);
  });

  group('picture modes (PLAN_SHA_105)', () {
    late ProjectorLink link;
    late List<Map<String, dynamic>> asked;
    late List<String> notices;
    String? remembered;

    setUp(() {
      asked = [];
      notices = [];
      remembered = null;
      link = ProjectorLink(readLastMode: () => remembered, writeLastMode: (m) async => remembered = m)
        ..attach(send: asked.add, connected: () => true);
    });

    ModeCalibration cal(String mode, String lut, double white) => ModeCalibration(
      mode: mode,
      summary: CalibrationSummary(
        date: DateTime.utc(2026, 12, 23),
        meter: 'i1',
        target: 'bt709|gamma24',
        white: white,
        black: 0.05,
        averageError: 0.8,
        lutPath: lut,
        preset: mode,
      ),
      values: calibrationValues(target: const CalibrationTarget(), white: white, black: 0.05, lutPath: lut),
    );

    Future<PictureTuningController> attachWithLink(FakeTuningPlayer player, {String? Function()? itemKey}) async {
      final controller = PictureTuningController(
        player: player,
        settings: settings,
        itemKey: itemKey,
        projector: link,
        onNotice: ({required label, required value, note}) => notices.add('$label|$value|${note ?? ''}'),
      )..attach();
      addTearDown(controller.dispose);
      await Future<void>.delayed(Duration.zero);
      return controller;
    }

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    test("the projector's mode picks its own calibration, and a mode change swaps it live", () async {
      await settings.write(
        SettingsService.calibrationsByMode,
        ModeCalibrations.empty
            .withMode(cal('Reference', 'ref.cube', 100))
            .withMode(cal('Bright Cinema', 'bright.cube', 180)),
      );
      link.handle({
        'pictureMode': 'Reference',
        'pictureModes': ['Reference', 'Bright Cinema', 'TV'],
      });
      final player = FakeTuningPlayer();
      final controller = await attachWithLink(player);
      await player.loadFile();
      await player.restart();
      await settle();
      expect(controller.liveValues['target-lut'], 'ref.cube');
      expect(controller.liveValues['target-peak'], '100');

      // A playback edit survives the swap; the LUT and peak follow the mode.
      await controller.applyLive({...controller.liveValues, 'brightness': '2'});
      link.handle({
        'pictureMode': 'Bright Cinema',
        'pictureModes': ['Reference', 'Bright Cinema', 'TV'],
      });
      await settle();
      expect(controller.liveValues['target-lut'], 'bright.cube');
      expect(controller.liveValues['target-peak'], '180');
      expect(controller.liveValues['brightness'], '2');
      expect(notices.last, contains('Bright Cinema'));

      // A mode never calibrated gets no correction at all, and says so.
      link.handle({
        'pictureMode': 'TV',
        'pictureModes': ['Reference', 'Bright Cinema', 'TV'],
      });
      await settle();
      expect(controller.liveValues.containsKey('target-lut'), isFalse);
      expect(player.writes.last, ('target-lut', ''));
      expect(notices.last, contains(t.pictureTuning.projector.notCalibrated));
    });

    test('without Home Assistant only the unnamed calibration applies', () async {
      await settings.write(
        SettingsService.calibrationsByMode,
        ModeCalibrations.empty
            .withMode(cal(unnamedPictureMode, 'unnamed.cube', 120))
            .withMode(cal('Reference', 'ref.cube', 100)),
      );
      final player = FakeTuningPlayer();
      final controller = await attachWithLink(player);
      await player.loadFile();
      await player.restart();
      await settle();
      expect(controller.liveValues['target-lut'], 'unnamed.cube');
    });

    test("a film's own picture mode is asked for on play and put back when it stops", () async {
      link.handle({
        'pictureMode': 'Bright Cinema',
        'pictureModes': ['Reference', 'Cinema Film 2', 'Bright Cinema'],
      });
      await settings.write(
        SettingsService.filmProjectorModes,
        FilmProjectorModes.empty.withFilm('s:close-encounters', 'Cinema Film 2'),
      );
      final player = FakeTuningPlayer();
      final controller = await attachWithLink(player, itemKey: () => 's:close-encounters');
      await player.loadFile();
      await player.restart();
      await settle();
      expect(asked.single, {'pictureMode': 'Cinema Film 2'});
      expect(notices.last, contains('Cinema Film 2'));
      link.handle({
        'pictureMode': 'Cinema Film 2',
        'pictureModes': ['Reference', 'Cinema Film 2', 'Bright Cinema'],
      });
      await settle();

      controller.dispose();
      expect(asked.last, {'pictureMode': 'Bright Cinema'});
    });

    test("without Home Assistant a film's picture mode is ignored with a notice", () async {
      final unpaired = ProjectorLink(readLastMode: () => null, writeLastMode: (_) async {});
      await settings.write(
        SettingsService.filmProjectorModes,
        FilmProjectorModes.empty.withFilm('s:film', 'Reference'),
      );
      final player = FakeTuningPlayer();
      final controller = PictureTuningController(
        player: player,
        settings: settings,
        itemKey: () => 's:film',
        projector: unpaired,
        onNotice: ({required label, required value, note}) => notices.add('$label|$value|${note ?? ''}'),
      )..attach();
      addTearDown(controller.dispose);
      await player.loadFile();
      await player.restart();
      await settle();
      expect(notices.single, contains(t.pictureTuning.projector.needsHomeAssistant));
    });
  });
}
