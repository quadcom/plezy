import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/calibration/calibration_environment.dart';
import 'package:plezy/screens/calibration/calibration_screen.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_meter.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';
import 'package:plezy/services/settings_service.dart';

import '../../test_helpers/prefs.dart';
import '../../test_helpers/theme.dart';

class _FakeEnvironment implements CalibrationEnvironment {
  _FakeEnvironment({this.installed = true});

  bool installed;
  final saved = <String, String>{};
  final deleted = <String>[];

  @override
  Future<bool> toolInstalled() async => installed;

  @override
  Future<void> installTool(void Function(double progress) progress) async {
    progress(1);
    installed = true;
  }

  @override
  Future<List<SpotreadPort>> findMeters() async => const [];

  @override
  CalibrationMeter meter(SpotreadPort port) => SimulatedMeter(delay: Duration.zero);

  @override
  Future<PatchStage> openStage(CalibrationTarget target, {String? lutPath}) async => FlutterPatchStage();

  @override
  Future<String> saveLut(String fileName, String contents) async {
    saved[fileName] = contents;
    return 'C:/luts/$fileName';
  }

  @override
  Future<void> deleteLut(String path) async => deleted.add(path);
}

void main() {
  late SettingsService settings;

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
  });

  Future<void> open(WidgetTester tester, _FakeEnvironment env) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [testMonoTokens]),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => CalibrationScreen(environment: env, allowSimulated: true))),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(finder, findsOneWidget);
  }

  testWidgets('set-up says ArgyllCMS will be downloaded when it is missing', (tester) async {
    await open(tester, _FakeEnvironment(installed: false));
    expect(find.text(t.calibration.title), findsOneWidget);
    expect(find.text(t.calibration.toolMissing(mb: ArgyllRelease.megabytes)), findsOneWidget);
    expect(find.text(t.calibration.noneYet), findsOneWidget);
  });

  testWidgets('a simulated run ends on the result and "Use" writes the preset', (tester) async {
    final env = _FakeEnvironment();
    await open(tester, env);
    expect(find.textContaining(t.calibration.meterSimulated), findsOneWidget);

    await tester.tap(find.text(t.calibration.start));
    await tester.pump();
    expect(find.text(t.calibration.backCancels), findsOneWidget);

    await pumpUntilFound(tester, find.text(t.calibration.resultTitle));
    expect(env.saved, hasLength(1));
    expect(find.text(t.calibration.use), findsOneWidget);

    await tester.tap(find.text(t.calibration.use));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);

    final presets = settings.read(SettingsService.pictureTuningPresets);
    final values = presets.activePreset.valuesFor(PictureContentType.sdr);
    expect(values['target-lut'], 'C:/luts/${env.saved.keys.single}');
    expect(values['target-prim'], 'bt.709');
    expect(values['target-trc'], 'gamma2.4');
    final last = settings.read(SettingsService.lastCalibration);
    expect(last, isNotNull);
    expect(last!.preset, presets.active);
  });

  testWidgets('Back while measuring cancels and returns to set-up without saving', (tester) async {
    final env = _FakeEnvironment();
    await open(tester, env);
    await tester.tap(find.text(t.calibration.start));
    await tester.pump(const Duration(seconds: 3));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await pumpUntilFound(tester, find.text(t.calibration.title));
    expect(env.saved, isEmpty);
    expect(settings.read(SettingsService.lastCalibration), isNull);
  });

  testWidgets('Discard on the result deletes the LUT and saves nothing', (tester) async {
    final env = _FakeEnvironment();
    await open(tester, env);
    await tester.tap(find.text(t.calibration.start));
    await tester.pump();
    await pumpUntilFound(tester, find.text(t.calibration.resultTitle));
    await tester.tap(find.text(t.calibration.discard));
    await tester.pumpAndSettle();
    expect(env.deleted, hasLength(1));
    expect(settings.read(SettingsService.lastCalibration), isNull);
  });
}
