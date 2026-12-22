import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_controller.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';
import 'package:plezy/services/settings_service.dart';

import '../../test_helpers/prefs.dart';
import 'fake_tuning_player.dart';

void main() {
  late SettingsService settings;

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
  });

  Future<PictureTuningController> attach(FakeTuningPlayer player) async {
    final controller = PictureTuningController(player: player, settings: settings)..attach();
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
}
