import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_store.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_catalog.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_controller.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';
import 'package:plezy/services/projector/projector_link.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/widgets/overlay_sheet.dart';
import 'package:plezy/widgets/video_controls/sheets/picture_tuning_panel.dart';

import '../../services/picture_tuning/fake_tuning_player.dart';
import '../../test_helpers/prefs.dart';
import '../../test_helpers/theme.dart';

void main() {
  late SettingsService settings;

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
  });

  Future<(FakeTuningPlayer, PictureTuningController)> open(
    WidgetTester tester, {
    VoidCallback? onCalibrate,
    String? Function()? itemKey,
    ProjectorLink? projector,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final player = FakeTuningPlayer();
    final controller = PictureTuningController(
      player: player,
      settings: settings,
      itemKey: itemKey,
      projector: projector,
      onNotice: projector == null ? null : ({required label, required value, note}) {},
    )..attach();
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await player.loadFile();
      await player.restart();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [testMonoTokens]),
        home: Scaffold(
          body: OverlaySheetHost(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => OverlaySheetController.of(context).show<void>(
                  alignment: Alignment.centerRight,
                  bare: true,
                  barrierDismissible: false,
                  constraints: const BoxConstraints(maxWidth: 500, maxHeight: 1080),
                  builder: (_) => PictureTuningPanel(
                    controller: controller,
                    onCalibrate: onCalibrate,
                    calibrateLabel: 'Calibrate…',
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return (player, controller);
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump();
  }

  testWidgets('shows the playing content and the rows', (tester) async {
    await open(tester);
    expect(find.text(t.pictureTuning.title), findsOneWidget);
    expect(find.textContaining('Theater · HDR10'), findsOneWidget);
    expect(find.text(t.pictureTuning.rows.targetPeak), findsOneWidget);
    expect(find.text('Default · auto'), findsWidgets);
    // No calibration until plan 95 passes a callback.
    expect(find.text('Calibrate…'), findsNothing);
  });

  testWidgets('the focused row\'s help shows at the foot; most useful rows come first', (tester) async {
    await open(tester);
    final state = tester.state<PictureTuningPanelState>(find.byType(PictureTuningPanel));
    expect(state.helpProperty, 'preset');
    expect(find.text(t.pictureTuning.help.preset), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(state.helpProperty, 'target-peak');
    expect(find.text(t.pictureTuning.help.targetPeak), findsOneWidget);
    expect(find.text(t.pictureTuning.help.preset), findsNothing);

    expect(find.text(t.pictureTuning.mostUseful.toUpperCase()), findsOneWidget);
    expect(find.text(t.pictureTuning.advanced.toUpperCase()), findsOneWidget);
    // "Most useful" lists tone mapping before the advanced target-prim row.
    final toneY = tester.getTopLeft(find.text(t.pictureTuning.rows.toneMapping)).dy;
    final primY = tester.getTopLeft(find.text(t.pictureTuning.rows.targetPrim)).dy;
    expect(toneY, lessThan(primY));
  });

  testWidgets('every row has help text', (tester) async {
    for (final property in ['preset', for (final row in pictureTuningRows) row.property]) {
      expect(PictureTuningPanelState.helpText(property), isNotEmpty, reason: property);
    }
  });

  testWidgets('down picks the next row and right changes it live', (tester) async {
    final (player, controller) = await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);

    expect(player.writes, [('target-peak', '20')]);
    expect(controller.liveValues, {'target-peak': '20'});
    expect(find.text('20 nits'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(player.writes.last, ('target-peak', '25'));
  });

  testWidgets('OK on a number puts it back to the default', (tester) async {
    final (player, controller) = await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);

    expect(player.writes.last, ('target-peak', 'auto'));
    expect(controller.liveValues, isEmpty);
  });

  testWidgets('Save stores the edits under the active preset for this content type', (tester) async {
    final state = await open(
      tester,
    ).then((_) => tester.state<PictureTuningPanelState>(find.byType(PictureTuningPanel)));
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await tester.runAsync(state.save);
    await tester.pump();

    final saved = settings.read(SettingsService.pictureTuningPresets);
    expect(saved.active, 'Theater');
    expect(saved.activePreset.valuesFor(PictureContentType.hdr), {'target-peak': '20'});
    await tester.pumpAndSettle();
  });

  // Plan 93 Amendment 3 (Adrian, 2026-12-22): closing never asks; the edits
  // stay for this playback only.
  testWidgets('Back with edits just closes and keeps them for this playback', (tester) async {
    final (player, controller) = await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);

    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(PictureTuningPanel), findsNothing);
    expect(controller.liveValues, {'target-peak': '20'});
    expect(player.writes.last, ('target-peak', '20'));
    // Nothing was saved anywhere.
    expect(settings.read(SettingsService.pictureTuningPresets).presets, isEmpty);
    expect(settings.read(SettingsService.pictureTuningFilmSettings).films, isEmpty);
  });

  // Plan 93 Amendment 2 (Adrian on the theater PC, 2026-12-22): only Save
  // looked like a way out.
  testWidgets('the Close button closes the panel', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('picture-tuning-close')));
    await tester.pumpAndSettle();
    expect(find.byType(PictureTuningPanel), findsNothing);
  });

  testWidgets('the Close button closes without asking and keeps the edits', (tester) async {
    final (_, controller) = await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);

    await tester.tap(find.byKey(const ValueKey('picture-tuning-close')));
    await tester.pumpAndSettle();

    expect(find.byType(PictureTuningPanel), findsNothing);
    expect(controller.liveValues, {'target-peak': '20'});
  });

  testWidgets('Save for this film stores the values for this film only, outside the preset list', (tester) async {
    await open(tester, itemKey: () => 'server-1:film-a');
    final state = tester.state<PictureTuningPanelState>(find.byType(PictureTuningPanel));
    expect(find.byKey(const ValueKey('picture-tuning-forget-film')), findsNothing);
    final presetsBefore = settings.read(SettingsService.pictureTuningPresets);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await tester.runAsync(state.saveForFilm);
    await tester.pump();

    final films = settings.read(SettingsService.pictureTuningFilmSettings);
    expect(films.valuesFor('server-1:film-a'), {'target-peak': '20'});
    // Never a named preset (Adrian: the list would grow without end).
    final presetsAfter = settings.read(SettingsService.pictureTuningPresets);
    expect(presetsAfter.names, presetsBefore.names);
    expect(presetsAfter.presets, isEmpty);
    expect(find.byKey(const ValueKey('picture-tuning-film-own')), findsOneWidget);
    expect(find.byKey(const ValueKey('picture-tuning-forget-film')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('Forget this film puts the preset look back and drops the film', (tester) async {
    await tester.runAsync(
      () => settings.write(
        SettingsService.pictureTuningFilmSettings,
        const PictureTuningFilmSettings().withFilm('server-1:film-a', {'target-peak': '80'}),
      ),
    );
    final (player, controller) = await open(tester, itemKey: () => 'server-1:film-a');
    expect(controller.liveValues, {'target-peak': '80'});
    expect(find.byKey(const ValueKey('picture-tuning-film-own')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('picture-tuning-forget-film')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();

    expect(settings.read(SettingsService.pictureTuningFilmSettings).films, isEmpty);
    expect(controller.liveValues, isEmpty);
    expect(player.writes.last, ('target-peak', 'auto'));
    expect(find.byKey(const ValueKey('picture-tuning-film-own')), findsNothing);
  });

  testWidgets('without an item there is no Save for this film', (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('picture-tuning-save-film')), findsNothing);
  });

  testWidgets("the theater remote's Back (browser back on Windows) closes it", (tester) async {
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.browserBack, platform: 'windows');
    await tester.pumpAndSettle();
    expect(find.byType(PictureTuningPanel), findsNothing);
  });

  testWidgets('Back with nothing changed just closes', (tester) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(PictureTuningPanel), findsNothing);
  });

  testWidgets('Compare flips between the saved look and the edits', (tester) async {
    final (player, _) = await open(tester);
    // Saved while the film plays, so what is live (nothing) differs from it.
    await tester.runAsync(
      () => settings.write(
        SettingsService.pictureTuningPresets,
        const PictureTuningPresets(
          presets: {
            'Theater': PictureTuningPreset({
              PictureContentType.hdr: {'brightness': '2'},
            }),
          },
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text(t.pictureTuning.compare));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
    expect(player.writes.last, ('brightness', '2'));
    expect(find.text(t.pictureTuning.showingSaved), findsOneWidget);

    await tester.tap(find.text(t.pictureTuning.compare));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
    expect(player.writes.last, ('brightness', '0'));
    expect(find.text(t.pictureTuning.showingEdits), findsOneWidget);
  });

  testWidgets('the calibrate button shows when plan 95 hands one in', (tester) async {
    var opened = false;
    await open(tester, onCalibrate: () => opened = true);
    await tester.tap(find.text('Calibrate…'));
    await tester.pump();
    expect(opened, isTrue);
  });

  testWidgets('an open panel shows values a remote changed (PLAN_SHA_104)', (tester) async {
    final (_, controller) = await open(tester);
    final state = tester.state<PictureTuningPanelState>(find.byType(PictureTuningPanel));
    expect(state.edits, isEmpty);
    await tester.runAsync(() => controller.applyExternal(const {'target-peak': '200'}));
    await tester.pump();
    expect(state.edits, {'target-peak': '200'});
    expect(find.text('200 nits'), findsOneWidget);
  });

  testWidgets('the picture mode row switches the projector and Save for this film keeps the mode (PLAN_SHA_105)', (
    tester,
  ) async {
    const modes = ['Reference', 'Cinema Film 2', 'Bright Cinema'];
    final asked = <Map<String, dynamic>>[];
    final link = ProjectorLink(readLastMode: () => null, writeLastMode: (_) async {});
    link
      ..attach(
        send: (request) {
          asked.add(request);
          Future<void>.microtask(() => link.handle({'pictureMode': request['pictureMode'], 'pictureModes': modes}));
        },
        connected: () => true,
      )
      ..handle({'pictureMode': 'Bright Cinema', 'pictureModes': modes});
    await open(tester, itemKey: () => 'server-1:close-encounters', projector: link);
    final row = find.byKey(const ValueKey('picture-tuning-projector-mode'));
    expect(row, findsOneWidget);
    expect(find.descendant(of: row, matching: find.textContaining('Bright Cinema')), findsOneWidget);

    final state = tester.state<PictureTuningPanelState>(find.byType(PictureTuningPanel));
    await tester.runAsync(() => state.stepProjectorMode(-1));
    await tester.pump();
    expect(asked.single, {'pictureMode': 'Cinema Film 2'});
    expect(link.pictureMode, 'Cinema Film 2');

    await tester.runAsync(state.saveForFilm);
    await tester.pump();
    expect(settings.read(SettingsService.filmProjectorModes).modeFor('server-1:close-encounters'), 'Cinema Film 2');

    await tester.runAsync(state.forgetFilm);
    await tester.pump();
    expect(settings.read(SettingsService.filmProjectorModes).modeFor('server-1:close-encounters'), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('no picture mode row without Home Assistant', (tester) async {
    await open(
      tester,
      projector: ProjectorLink(readLastMode: () => null, writeLastMode: (_) async {}),
    );
    expect(find.byKey(const ValueKey('picture-tuning-projector-mode')), findsNothing);
  });

  // tone-map-tuner.md Amendment 5 (Adrian, 2026-12-26): no wrap-around.
  testWidgets('left at the lowest number stays there; Default and auto come only with OK', (tester) async {
    final (player, controller) = await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(controller.liveValues, {'target-peak': '20'});
    for (var i = 0; i < 4; i++) {
      await press(tester, LogicalKeyboardKey.arrowLeft);
    }
    expect(controller.liveValues, {'target-peak': '20'});
    expect(find.text('20 nits'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.enter);
    expect(controller.liveValues, isEmpty);
    await press(tester, LogicalKeyboardKey.enter);
    expect(controller.liveValues, {'target-peak': 'auto'});
    await press(tester, LogicalKeyboardKey.enter);
    expect(controller.liveValues, isEmpty);
  });

  testWidgets('with a calibration, Default is the calibrated peak, marked, and steps start next to it', (tester) async {
    await tester.runAsync(
      () => settings.write(
        SettingsService.calibrationsByMode,
        ModeCalibrations.empty.withMode(
          ModeCalibration(
            mode: unnamedPictureMode,
            summary: CalibrationSummary(
              date: DateTime.utc(2026, 12, 26),
              meter: 'i1',
              target: 'bt709|gamma24',
              white: 60,
              black: 0.05,
              averageError: 0.8,
              lutPath: 'cal.cube',
              preset: 'Theater',
            ),
            values: calibrationValues(target: const CalibrationTarget(), white: 60, black: 0.05, lutPath: 'cal.cube'),
          ),
        ),
      ),
    );
    final (_, controller) = await open(
      tester,
      projector: ProjectorLink(readLastMode: () => null, writeLastMode: (_) async {}),
    );
    final state = tester.state<PictureTuningPanelState>(find.byType(PictureTuningPanel));
    final peak = pictureTuningRows.firstWhere((r) => r.property == 'target-peak');
    expect(controller.liveValues['target-peak'], '60');
    expect(find.text(t.pictureTuning.calibratedValue(value: '60 nits')), findsOneWidget);

    await tester.runAsync(() => state.stepRow(peak, -1));
    await tester.pump();
    expect(controller.liveValues['target-peak'], '55');
    expect(find.text('55 nits'), findsOneWidget);

    // OK puts the calibrated value back, never mpv's own.
    await tester.runAsync(() => state.activateRow(peak));
    await tester.pump();
    expect(controller.liveValues['target-peak'], '60');

    // OK from Default picks auto; a step from auto starts next to 60.
    await tester.runAsync(() => state.activateRow(peak));
    await tester.pump();
    expect(controller.liveValues['target-peak'], 'auto');
    await tester.runAsync(() => state.stepRow(peak, 1));
    await tester.pump();
    expect(controller.liveValues['target-peak'], '65');
    await tester.pumpAndSettle();
  });
}
