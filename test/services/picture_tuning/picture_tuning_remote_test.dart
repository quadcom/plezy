import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_controller.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_remote.dart';
import 'package:plezy/services/settings_service.dart';

import '../../test_helpers/prefs.dart';
import 'fake_tuning_player.dart';

void main() {
  late SettingsService settings;
  late ValueNotifier<PictureTuningController?> source;
  late PictureTuningRemote remote;
  late List<Map<String, dynamic>> sent;
  var tunerOn = true;

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
    source = ValueNotifier(null);
    tunerOn = true;
    sent = [];
    remote = PictureTuningRemote(
      source: source,
      debounce: const Duration(milliseconds: 20),
      pushThrottle: const Duration(milliseconds: 20),
      tunerEnabled: () => tunerOn,
    )..send = sent.add;
    addTearDown(remote.dispose);
  });

  Future<void> settle([int ms = 60]) => Future<void>.delayed(Duration(milliseconds: ms));

  Future<(FakeTuningPlayer, PictureTuningController)> play({String? Function()? itemKey}) async {
    final player = FakeTuningPlayer();
    final controller = PictureTuningController(player: player, settings: settings, itemKey: itemKey)..attach();
    addTearDown(controller.dispose);
    await player.loadFile();
    await player.restart();
    await controller.ensureBaseline();
    await settle(10);
    source.value = controller;
    await settle();
    sent.clear();
    return (player, controller);
  }

  group('nothing playing', () {
    test('get answers with the rows and playing false', () async {
      final state = await remote.handle({'op': 'get', 'id': 7});
      expect(state['op'], 'get');
      expect(state['id'], 7);
      expect(state['ok'], isTrue);
      expect(state['playing'], isFalse);
      final rows = state['rows'] as List;
      final peak = rows.cast<Map<String, dynamic>>().firstWhere((r) => r['property'] == 'target-peak');
      expect(peak['label'], t.pictureTuning.rows.targetPeak);
      expect(peak['mostUseful'], isTrue);
      expect(peak['unit'], 'nits');
      final options = (peak['options'] as List).cast<Map<String, dynamic>>();
      expect(options.first, {'value': null, 'label': t.pictureTuning.notSet});
      expect(options.any((o) => o['value'] == '200' && o['label'] == '200 nits'), isTrue);
      // The answer also went to the remote.
      expect(sent.single, same(state));
    });

    test('changes are refused with the reason', () async {
      var state = await remote.handle({'op': 'set', 'property': 'target-peak', 'value': '200'});
      expect(state['ok'], isFalse);
      expect(state['reason'], 'not_playing');
      tunerOn = false;
      state = await remote.handle({'op': 'resetAll'});
      expect(state['reason'], 'tuner_off');
    });

    test('a bad request is refused', () async {
      expect((await remote.handle(null))['reason'], 'bad_request');
      expect((await remote.handle({'op': 'explode'}))['reason'], 'bad_request');
    });
  });

  group('playing', () {
    test('set changes the value, answers at once and writes to mpv after the debounce', () async {
      final (player, controller) = await play();
      final state = await remote.handle({'op': 'set', 'property': 'target-peak', 'value': '200'});
      expect(state['ok'], isTrue);
      expect(state['contentKind'], 'hdr');
      expect((state['values'] as Map)['target-peak'], '200');
      expect(player.writes, isEmpty);

      await settle();
      expect(player.writes, contains(('target-peak', '200')));
      expect(controller.liveValues['target-peak'], '200');

      final readout = remote.readout.value!;
      expect(readout.label, t.pictureTuning.rows.targetPeak);
      expect(readout.value, '200 nits');
      expect(readout.group, isNotNull);
      expect(readout.fraction, inInclusiveRange(0, 1));
    });

    test('numbers may come as numbers; values off the list and unknown rows are refused', () async {
      await play();
      expect((await remote.handle({'op': 'set', 'property': 'target-peak', 'value': 150}))['ok'], isTrue);
      expect(
        (await remote.handle({'op': 'set', 'property': 'target-peak', 'value': '151'}))['reason'],
        'value_not_allowed',
      );
      expect(
        (await remote.handle({'op': 'set', 'property': 'video-sync', 'value': 'audio'}))['reason'],
        'unknown_property',
      );
    });

    test('null puts a row back to its default', () async {
      final (_, controller) = await play();
      await remote.handle({'op': 'set', 'property': 'brightness', 'value': '4'});
      await settle();
      final state = await remote.handle({'op': 'set', 'property': 'brightness', 'value': null});
      expect((state['values'] as Map)['brightness'], isNull);
      await settle();
      expect(controller.liveValues.containsKey('brightness'), isFalse);
      expect(remote.readout.value!.value, '${t.pictureTuning.notSet} · 0');
    });

    test('quick steps are coalesced: mpv only gets the last one', () async {
      final (player, controller) = await play();
      await remote.handle({'op': 'step', 'property': 'brightness', 'delta': 1});
      final state = await remote.handle({'op': 'step', 'property': 'brightness', 'delta': 1});
      expect((state['values'] as Map)['brightness'], '2');
      await settle();
      expect(player.writes.where((w) => w.$1 == 'brightness').toList(), [('brightness', '2')]);
      expect(controller.liveValues['brightness'], '2');
    });

    test('a step stops at the end of the range', () async {
      await play();
      await remote.handle({'op': 'set', 'property': 'brightness', 'value': '20'});
      final state = await remote.handle({'op': 'step', 'property': 'brightness', 'delta': 1});
      expect((state['values'] as Map)['brightness'], '20');
      expect(remote.readout.value!.fraction, 1.0);
    });

    // tone-map-tuner.md Amendment 5: the remote's step follows the panel's
    // rule - stops at the ends, never onto Default or auto.
    test('a step never reaches Default or auto and never wraps', () async {
      await play();
      var state = await remote.handle({'op': 'step', 'property': 'target-peak', 'delta': -1});
      // mpv's auto on HDR output has no known number: Default sits below the list.
      expect((state['values'] as Map)['target-peak'], isNull);
      state = await remote.handle({'op': 'step', 'property': 'target-peak', 'delta': 1});
      expect((state['values'] as Map)['target-peak'], '20');
      for (var i = 0; i < 3; i++) {
        state = await remote.handle({'op': 'step', 'property': 'target-peak', 'delta': -1});
      }
      expect((state['values'] as Map)['target-peak'], '20');
      expect(remote.readout.value!.fraction, 0.0);
      await remote.handle({'op': 'set', 'property': 'brightness', 'value': '-20'});
      state = await remote.handle({'op': 'step', 'property': 'brightness', 'delta': -1});
      expect((state['values'] as Map)['brightness'], '-20');
    });

    test('with SDR output the first step from Default starts next to mpv\'s 203 nits', () async {
      await settings.write(SettingsService.enableHDR, false);
      await play();
      var state = await remote.handle({'op': 'step', 'property': 'target-peak', 'delta': -1});
      expect((state['values'] as Map)['target-peak'], '200');
      await remote.handle({'op': 'set', 'property': 'target-peak', 'value': null});
      state = await remote.handle({'op': 'step', 'property': 'target-peak', 'delta': 1});
      expect((state['values'] as Map)['target-peak'], '205');
      expect((state['defaults'] as Map)['target-peak'], {'value': '203', 'label': '203 nits'});
    });

    test('a change from the panel is pushed', () async {
      final (_, controller) = await play();
      await controller.applyLive(const {'deband': 'yes'});
      await settle();
      final push = sent.lastWhere((s) => s['op'] == 'push');
      expect((push['values'] as Map)['deband'], 'yes');
      expect(push.containsKey('rows'), isFalse);
    });

    test('remote edits tell an open panel', () async {
      final (_, controller) = await play();
      final before = controller.externalEdits.value;
      await remote.handle({'op': 'set', 'property': 'deband', 'value': 'yes'});
      await settle();
      expect(controller.externalEdits.value, greaterThan(before));
    });

    test('playback ending is pushed as playing false', () async {
      await play();
      source.value = null;
      await settle();
      expect(sent.last['op'], 'push');
      expect(sent.last['playing'], isFalse);
    });

    test('presets: unknown refused, known switched and applied', () async {
      await settings.write(
        SettingsService.pictureTuningPresets,
        const PictureTuningPresets(
          active: 'Theater',
          presets: {
            'Theater': PictureTuningPreset(),
            'Bright': PictureTuningPreset({
              PictureContentType.hdr: {'target-peak': '300'},
            }),
          },
        ),
      );
      final (_, controller) = await play();
      expect((await remote.handle({'op': 'preset', 'name': 'Nope'}))['reason'], 'unknown_preset');
      final state = await remote.handle({'op': 'preset', 'name': 'Bright'});
      expect(state['ok'], isTrue);
      expect(state['preset'], 'Bright');
      expect((state['values'] as Map)['target-peak'], '300');
      expect(controller.presets.active, 'Bright');
      expect(remote.readout.value!.value, 'Bright');
    });

    test('save for this film keeps the edits; forget drops them', () async {
      final (_, controller) = await play(itemKey: () => 'srv:film1');
      await remote.handle({'op': 'set', 'property': 'saturation', 'value': '5'});
      var state = await remote.handle({'op': 'saveForFilm'});
      expect(state['ok'], isTrue);
      expect(state['filmHasOwn'], isTrue);
      expect(controller.filmSettings.valuesFor('srv:film1'), {'saturation': '5'});

      state = await remote.handle({'op': 'forgetFilm'});
      expect(state['ok'], isTrue);
      expect(state['filmHasOwn'], isFalse);
      expect((state['values'] as Map)['saturation'], isNull);
    });

    test('no film key: save for this film is refused', () async {
      await play();
      expect((await remote.handle({'op': 'saveForFilm'}))['reason'], 'no_film');
    });

    test('reset all clears every edit', () async {
      final (_, controller) = await play();
      await remote.handle({'op': 'set', 'property': 'saturation', 'value': '5'});
      final state = await remote.handle({'op': 'resetAll'});
      expect((state['values'] as Map).values.every((v) => v == null), isTrue);
      expect(controller.liveValues, isEmpty);
    });

    test('the state lists defaults read from mpv', () async {
      await play();
      final state = await remote.handle({'op': 'get'});
      final defaults = state['defaults'] as Map;
      expect(defaults['brightness'], {'value': '0', 'label': '0'});
      expect(state['presets'], isA<List<String>>());
      expect(state['available'], isTrue);
    });
  });
}
