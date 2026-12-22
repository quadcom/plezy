import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_catalog.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_controller.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';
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

  Future<(FakeTuningPlayer, PictureTuningController)> open(WidgetTester tester, {VoidCallback? onCalibrate}) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final player = FakeTuningPlayer();
    final controller = PictureTuningController(player: player, settings: settings)..attach();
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

    expect(player.writes, [('target-peak', '50')]);
    expect(controller.liveValues, {'target-peak': '50'});
    expect(find.text('50 nits'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(player.writes.last, ('target-peak', '55'));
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
    expect(saved.activePreset.valuesFor(PictureContentType.hdr), {'target-peak': '50'});
    await tester.pumpAndSettle();
  });

  testWidgets('Back with unsaved edits asks first; Discard puts the saved look back', (tester) async {
    final (player, controller) = await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);

    await press(tester, LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text(t.pictureTuning.unsavedTitle), findsOneWidget);
    expect(find.byType(PictureTuningPanel), findsOneWidget);

    await tester.tap(find.text(t.pictureTuning.discard));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();

    expect(player.writes.last, ('target-peak', 'auto'));
    expect(controller.liveValues, isEmpty);
    expect(find.byType(PictureTuningPanel), findsNothing);
  });

  // Plan 93 Amendment 2 (Adrian on the theater PC, 2026-12-22): only Save
  // looked like a way out.
  testWidgets('the Close button closes the panel', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('picture-tuning-close')));
    await tester.pumpAndSettle();
    expect(find.byType(PictureTuningPanel), findsNothing);
  });

  testWidgets('the Close button asks first when there are unsaved edits', (tester) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);

    await tester.tap(find.byKey(const ValueKey('picture-tuning-close')));
    await tester.pump();

    expect(find.text(t.pictureTuning.unsavedTitle), findsOneWidget);
    expect(find.text(t.pictureTuning.keepForFilm), findsOneWidget);
    expect(find.byType(PictureTuningPanel), findsOneWidget);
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
}
