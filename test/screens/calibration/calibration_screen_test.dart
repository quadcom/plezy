import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/calibration/calibration_checklist.dart';
import 'package:plezy/screens/calibration/calibration_environment.dart';
import 'package:plezy/screens/calibration/calibration_screen.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_meter.dart';
import 'package:plezy/services/calibration/calibration_remote.dart';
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

  final reports = <String, String>{};

  @override
  Future<String> saveReport(String fileName, String contents) async {
    reports[fileName] = contents;
    return 'C:/reports/$fileName';
  }
}

void main() {
  late SettingsService settings;

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
  });

  Future<void> open(
    WidgetTester tester,
    _FakeEnvironment env, {
    bool pastChecklist = true,
    CalibrationRemote? remote,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [testMonoTokens]),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CalibrationScreen(environment: env, allowSimulated: true, remote: remote),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    if (pastChecklist) {
      await tester.tap(find.text(t.calibration.checklist.continueAction));
      await tester.pumpAndSettle();
    }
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
    final use = find.text(t.calibration.use).evaluate().isNotEmpty
        ? find.text(t.calibration.use)
        : find.text(t.calibration.useAnyway);
    expect(use, findsOneWidget);

    await tester.tap(use);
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

  testWidgets('while measuring the screen is see-through, so the native patch video shows', (tester) async {
    // On Windows mpv's video sits below Flutter's UI layer; an opaque
    // Scaffold hid every patch on the theater PC (2026-12-22).
    final env = _FakeEnvironment();
    await open(tester, env);
    await tester.tap(find.text(t.calibration.start));
    await tester.pump(const Duration(seconds: 1));
    final scaffold = tester.widget<Scaffold>(
      find.descendant(of: find.byType(CalibrationScreen), matching: find.byType(Scaffold)).first,
    );
    expect(scaffold.backgroundColor, Colors.transparent);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await pumpUntilFound(tester, find.text(t.calibration.title));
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

  group('Home Assistant and laser dimming (Amendment 9)', () {
    late List<Map<String, dynamic>> sent;
    late CalibrationRemote remote;
    late void Function(Map<String, dynamic>) send;

    setUp(() {
      sent = [];
      send = (m) => sent.add(m);
      remote = CalibrationRemote(settle: Duration.zero, readOpenRun: () => null, writeOpenRun: (_) async {})
        ..attach(send: send, connected: () => true);
    });

    testWidgets('the checklist ticks "Laser dimming off" when Home Assistant says off, and idle goes out on close', (
      tester,
    ) async {
      await open(tester, _FakeEnvironment(), pastChecklist: false, remote: remote);
      final c = t.calibration.checklist;
      expect(sent.single['state'], 'preparing');
      expect(find.text(c.dynamicHaWaiting), findsOneWidget);
      final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
      expect(state.ticked.contains(CalibrationChecklistItem.dynamicControl), isFalse);

      remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'off'});
      await tester.pump();
      expect(find.text(c.dynamicHaOff), findsOneWidget);
      expect(state.ticked.contains(CalibrationChecklistItem.dynamicControl), isTrue);

      await tester.tap(find.text(t.calibration.cancel));
      await tester.pumpAndSettle();
      expect(sent.last['state'], 'idle');
      expect(sent.last['runId'], sent.first['runId']);
    });

    testWidgets('a "still on" answer unticks the item and says so', (tester) async {
      await settings.write(SettingsService.calibrationChecklistDone, true);
      await open(tester, _FakeEnvironment(), pastChecklist: false, remote: remote);
      final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
      expect(state.ticked.contains(CalibrationChecklistItem.dynamicControl), isTrue);
      remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'limited'});
      await tester.pump();
      expect(state.ticked.contains(CalibrationChecklistItem.dynamicControl), isFalse);
      expect(find.text(t.calibration.checklist.dynamicHaNotOff(value: 'limited')), findsOneWidget);
      remote.end();
    });

    testWidgets('no answer in 10 s leaves the tick to OK', (tester) async {
      await open(tester, _FakeEnvironment(), pastChecklist: false, remote: remote);
      await tester.pump(const Duration(seconds: 11));
      expect(find.text(t.calibration.checklist.dynamicHaNoAnswer), findsOneWidget);
      remote.end();
    });

    testWidgets('a run tells Home Assistant measuring and verifying', (tester) async {
      await open(tester, _FakeEnvironment(), remote: remote);
      remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'off'});
      await tester.tap(find.text(t.calibration.start));
      await tester.pump();
      await pumpUntilFound(tester, find.text(t.calibration.resultTitle));
      expect([for (final m in sent) m['state']], containsAllInOrder(['preparing', 'measuring', 'verifying']));
      remote.end();
    });
  });

  group('Before you start checklist', () {
    testWidgets('opens first, ticks with OK, and Continue goes on to set-up', (tester) async {
      await open(tester, _FakeEnvironment(), pastChecklist: false);
      expect(find.text(t.calibration.beforeYouStart), findsOneWidget);
      expect(find.text(t.calibration.checklist.dynamicTitle), findsOneWidget);
      expect(find.textContaining('Dynamic Control › Off'), findsOneWidget);
      // The simulated meter counts as found, so the meter item starts ticked.
      final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
      expect(state.ticked, {CalibrationChecklistItem.meter});

      // The meter row has focus; OK unticks it, OK again ticks it back.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(state.ticked, isEmpty);
      await tester.ensureVisible(find.text(t.calibration.checklist.dynamicTitle));
      await tester.tap(find.text(t.calibration.checklist.dynamicTitle));
      await tester.pump();
      expect(state.ticked, {CalibrationChecklistItem.dynamicControl});
      expect(find.text(t.calibration.checklist.ticked(done: 1, count: 10)), findsOneWidget);

      await tester.tap(find.text(t.calibration.checklist.continueAction));
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.title), findsOneWidget);
      expect(settings.read(SettingsService.calibrationChecklistDone), isTrue);

      // Back on set-up returns to the checklist.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.checklist.dynamicTitle), findsOneWidget);
    });

    testWidgets('once done, it opens fully ticked and one OK carries on', (tester) async {
      await settings.write(SettingsService.calibrationChecklistDone, true);
      await open(tester, _FakeEnvironment(), pastChecklist: false);
      final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
      expect(state.ticked, hasLength(CalibrationChecklistItem.values.length));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.title), findsOneWidget);
    });

    testWidgets('Check again downloads ArgyllCMS first, then looks for meters', (tester) async {
      final env = _FakeEnvironment(installed: false);
      await open(tester, env, pastChecklist: false);
      await tester.tap(find.text(t.calibration.checklist.checkAgain));
      await tester.pumpAndSettle();
      expect(env.installed, isTrue);
    });

    testWidgets('names the Sony colour space and gamma of the last target', (tester) async {
      await open(tester, _FakeEnvironment(), pastChecklist: false);
      expect(find.text(t.calibration.checklist.spaceTitle(space: 'BT.709', gamma: '2.4')), findsOneWidget);
      expect(CalibrationChecklist.sonyGamma(CalibrationGamma.gamma22), '2.2');
      expect(CalibrationChecklist.sonyGamma(CalibrationGamma.bt1886), '2.4');
      expect(CalibrationChecklist.sonyColourSpace(CalibrationPrimaries.bt2020), 'BT.2020');
    });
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

  testWidgets('a run verifies by default, shows the checks and the gamut, and saves a report', (tester) async {
    final env = _FakeEnvironment();
    await open(tester, env);
    await tester.tap(find.text(t.calibration.start));
    await tester.pump();
    await pumpUntilFound(tester, find.text(t.calibration.resultTitle));
    // Verify ran on its own: the legend names the "after" run, not "pending".
    expect(find.textContaining(t.calibration.after), findsWidgets);
    expect(find.textContaining(t.calibration.afterPending), findsNothing);
    expect(find.text(t.calibration.checks.title), findsOneWidget);
    expect(find.text(t.calibration.report.gamutTitle), findsOneWidget);
    expect(find.textContaining('BT.2020'), findsWidgets);

    await tester.tap(find.text(t.calibration.report.save));
    await tester.pumpAndSettle();
    expect(env.reports, hasLength(2));
    final html = env.reports.entries.singleWhere((e) => e.key.endsWith('.html')).value;
    expect(html, contains('<svg'));
    expect(html, contains('grey100'));
    final csv = env.reports.entries.singleWhere((e) => e.key.endsWith('.csv')).value;
    expect(csv, startsWith('set,patch,codes,X,Y,Z,x,y'));
    expect(csv, contains(',grey100,255/255/255,'));
    expect(find.textContaining('C:/reports/'), findsWidgets);
  });
}
