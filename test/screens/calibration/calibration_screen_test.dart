import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/dev/agent_bridges.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/calibration/calibration_checklist.dart';
import 'package:plezy/screens/calibration/calibration_environment.dart';
import 'package:plezy/screens/calibration/calibration_screen.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_meter.dart';
import 'package:plezy/services/calibration/calibration_remote.dart';
import 'package:plezy/services/calibration/calibration_store.dart';
import 'package:plezy/services/projector/projector_link.dart';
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
  Future<PatchStage> openStage(CalibrationTarget target, {String? lutPath, bool blackSurround = false}) async =>
      FlutterPatchStage();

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

  /// Ticks every checklist item OK can tick: Continue needs them all green
  /// (auto-calibration.md Amendment 15).
  Future<void> tickAll(WidgetTester tester) async {
    final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
    for (final item in CalibrationChecklistItem.values) {
      if (state.ticked.contains(item) || !state.canTick(item)) continue;
      final row = find.byKey(ValueKey('calibration-checklist-${item.name}'));
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pump();
    }
    expect(state.ticked, hasLength(CalibrationChecklistItem.values.length));
  }

  Future<void> open(
    WidgetTester tester,
    _FakeEnvironment env, {
    bool pastChecklist = true,
    CalibrationRemote? remote,
    ProjectorLink? projector,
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
                builder: (_) => CalibrationScreen(
                  environment: env,
                  allowSimulated: true,
                  remote: remote,
                  projector: projector,
                  modeSettle: Duration.zero,
                  freshStateWait: Duration.zero,
                ),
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
      await tickAll(tester);
      await tester.tap(find.text(t.calibration.checklist.continueAction));
      await tester.pumpAndSettle();
    }
  }

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder, {int maxPumps = 200}) async {
    for (var i = 0; i < maxPumps && finder.evaluate().isEmpty; i++) {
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

  testWidgets('a simulated run ends on the result and "Use" saves it for the picture mode', (tester) async {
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

    // Developer mode without Home Assistant: the pretend projector is in
    // "Bright Cinema" (PLAN_SHA_105); the presets are left alone.
    final saved = settings.read(SettingsService.calibrationsByMode).forMode('Bright Cinema')!;
    expect(saved.values['target-lut'], 'C:/luts/${env.saved.keys.single}');
    expect(saved.values['target-prim'], 'bt.709');
    expect(saved.values['target-trc'], 'gamma2.4');
    expect(settings.read(SettingsService.pictureTuningPresets).presets, isEmpty);
    final last = settings.read(SettingsService.lastCalibration);
    expect(last, isNotNull);
    expect(last!.preset, 'Bright Cinema');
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

    testWidgets('nothing is asked until Continue; then dimming status shows on set-up and idle goes out on close', (
      tester,
    ) async {
      // Amendment 9a (in PLAN_SHA_105): the picture mode is chosen first.
      await open(tester, _FakeEnvironment(), pastChecklist: false, remote: remote);
      final c = t.calibration.checklist;
      expect(sent, isEmpty);
      // Home Assistant turns dimming off for the run, so the item is green
      // and can't be ticked by hand (Amendment 15 change).
      expect(find.text(c.haHandles), findsOneWidget);
      final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
      expect(state.ticked, contains(CalibrationChecklistItem.dynamicControl));
      expect(state.canTick(CalibrationChecklistItem.dynamicControl), isFalse);

      await tickAll(tester);
      await tester.tap(find.text(c.continueAction));
      await tester.pumpAndSettle();
      expect(sent.single['state'], 'preparing');
      expect(find.text('${t.calibration.modes.dimming}: ${c.dynamicHaWaiting}'), findsOneWidget);

      remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'off'});
      await tester.pump();
      expect(find.text('${t.calibration.modes.dimming}: ${c.dynamicHaOff}'), findsOneWidget);

      await tester.tap(find.text(t.calibration.cancel));
      await tester.pumpAndSettle();
      expect(sent.last['state'], 'idle');
      expect(sent.last['runId'], sent.first['runId']);
    });

    testWidgets('Back to the checklist puts dimming back; Continue again opens a new run', (tester) async {
      await open(tester, _FakeEnvironment(), remote: remote);
      final first = sent.single['runId'];
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.beforeYouStart), findsOneWidget);
      expect(sent.last, {'runId': first, 'state': 'idle'});
      // The ticks made on this visit are kept.
      expect(
        tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist)).ticked,
        hasLength(CalibrationChecklistItem.values.length),
      );
      await tester.tap(find.text(t.calibration.checklist.continueAction));
      await tester.pumpAndSettle();
      expect(sent.last['state'], 'preparing');
      expect(sent.last['runId'], isNot(first));
      remote.end();
    });

    testWidgets('a "still on" answer says so on set-up', (tester) async {
      await open(tester, _FakeEnvironment(), remote: remote);
      remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'limited'});
      await tester.pump();
      expect(
        find.text('${t.calibration.modes.dimming}: ${t.calibration.checklist.dynamicHaNotOff(value: 'limited')}'),
        findsOneWidget,
      );
      remote.end();
    });

    testWidgets('dimming still on after the hand-off stops the run before measuring (Amendment 15 change)', (
      tester,
    ) async {
      await open(tester, _FakeEnvironment(), remote: remote);
      remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'limited'});
      await tester.pump();
      await tester.tap(find.text(t.calibration.start));
      await tester.pump();
      await pumpUntilFound(
        tester,
        find.text(t.calibration.stopped(error: t.calibration.checklist.dynamicHaNotOff(value: 'limited'))),
      );
      remote.end();
    });

    group('enhancers turned off for the run', () {
      late ProjectorLink link;

      setUp(() {
        link = ProjectorLink(readLastMode: () => null, writeLastMode: (_) async {})
          ..attach(send: (_) {}, connected: () => true)
          ..handle({
            'pictureMode': 'Reference',
            'pictureModes': ['Reference'],
            'dynamicControl': 'limited',
            'enhancers': {'contrastEnhancer': 'High', 'motionflow': 'off'},
          });
      });

      testWidgets('the checklist is green for them while Home Assistant handles them', (tester) async {
        await open(tester, _FakeEnvironment(), pastChecklist: false, remote: remote, projector: link);
        final c = t.calibration.checklist;
        expect(find.text(c.enhancersHaHandlesNow(names: 'Contrast Enhancer (High)')), findsOneWidget);
        expect(find.text(c.haHandlesNow(value: 'limited')), findsOneWidget);
        final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
        expect(state.ticked, containsAll([CalibrationChecklistItem.enhancers, CalibrationChecklistItem.preset]));
      });

      testWidgets('one still on after the wait stops the run with a red line', (tester) async {
        await open(tester, _FakeEnvironment(), remote: remote, projector: link);
        remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'off'});
        await tester.tap(find.text(t.calibration.start));
        await tester.pump();
        await pumpUntilFound(
          tester,
          find.text(
            t.calibration.stopped(error: t.calibration.checklist.enhancersStillOn(names: 'Contrast Enhancer (High)')),
          ),
        );
        remote.end();
      });

      testWidgets('turned off during the wait, the run goes on', (tester) async {
        await open(tester, _FakeEnvironment(), remote: remote, projector: link);
        remote.handle({'runId': sent.single['runId'], 'dynamicControl': 'off'});
        await tester.tap(find.text(t.calibration.start));
        await tester.pump(const Duration(seconds: 2));
        link.handle({
          'pictureMode': 'Reference',
          'dynamicControl': 'off',
          'enhancers': {'contrastEnhancer': 'off', 'motionflow': 'off'},
        });
        await pumpUntilFound(tester, find.text(t.calibration.resultTitle));
        remote.end();
      });
    });

    testWidgets('no answer in 10 s says so', (tester) async {
      await open(tester, _FakeEnvironment(), remote: remote);
      await tester.pump(const Duration(seconds: 11));
      expect(find.text('${t.calibration.modes.dimming}: ${t.calibration.checklist.dynamicHaNoAnswer}'), findsOneWidget);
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

  group('picture modes (PLAN_SHA_105)', () {
    const modes = ['Reference', 'Cinema Film 2', 'Bright Cinema'];
    late List<Map<String, dynamic>> asked;
    late ProjectorLink link;
    late bool autoAnswer;

    setUp(() {
      asked = [];
      autoAnswer = true;
      link = ProjectorLink(readLastMode: () => null, writeLastMode: (_) async {});
      link
        ..attach(
          send: (request) {
            asked.add(request);
            final mode = request['pictureMode'];
            if (autoAnswer && mode != null) {
              Future<void>.microtask(() => link.handle({'pictureMode': mode, 'pictureModes': modes}));
            }
          },
          connected: () => true,
        )
        ..handle({'pictureMode': 'Bright Cinema', 'pictureModes': modes});
    });

    testWidgets('an agent cannot skip a checklist Home Assistant reports red (Amendment 15)', (tester) async {
      link.handle({'pictureMode': 'Bright Cinema', 'pictureModes': modes, 'colourTemperature': 'D75'});
      await open(tester, _FakeEnvironment(), pastChecklist: false, projector: link);
      final agent = tester.state(find.byType(CalibrationScreen)) as CalibrationAgentControl;
      await expectLater(agent.agentSkipChecklist(), throwsA(isA<StateError>()));
      expect(agent.agentStage, 'checklist');
    });

    testWidgets('the checklist shows the mode the projector reports', (tester) async {
      await open(tester, _FakeEnvironment(), pastChecklist: false, projector: link);
      expect(find.text(t.calibration.modes.projectorSays(mode: 'Bright Cinema')), findsOneWidget);
    });

    testWidgets('a projector that is off says so, and keeps the last mode list', (tester) async {
      link.handle({'pictureMode': 'unavailable', 'pictureModes': <String>[], 'connected': false});
      expect(link.pictureModes, modes);
      await open(tester, _FakeEnvironment(), pastChecklist: false, projector: link);
      expect(find.text(t.calibration.modes.projectorOff), findsOneWidget);
    });

    testWidgets('a one-mode run is saved for the mode the projector is in', (tester) async {
      final env = _FakeEnvironment();
      await open(tester, env, projector: link);
      expect(find.textContaining(t.calibration.modes.thisMode(mode: 'Bright Cinema')), findsOneWidget);
      await tester.tap(find.text(t.calibration.start));
      await tester.pump();
      await pumpUntilFound(tester, find.text(t.calibration.resultTitle));
      final use = find.text(t.calibration.use).evaluate().isNotEmpty
          ? find.text(t.calibration.use)
          : find.text(t.calibration.useAnyway);
      await tester.tap(use);
      await tester.pumpAndSettle();
      final store = settings.read(SettingsService.calibrationsByMode);
      expect(store.forMode('Bright Cinema'), isNotNull);
      expect(store.forMode('Reference'), isNull);
      expect(asked, isEmpty);
    });

    testWidgets('all modes run back to back, each with its own report, then the projector goes back', (tester) async {
      final env = _FakeEnvironment();
      await open(tester, env, projector: link);
      await tester.tap(find.byKey(const ValueKey('calibration-modes')));
      await tester.pump();
      expect(find.textContaining(t.calibration.modes.all(count: 3)), findsOneWidget);

      await tester.tap(find.text(t.calibration.start));
      await tester.pump();
      await pumpUntilFound(tester, find.text(t.calibration.modes.summaryTitle), maxPumps: 2000);
      for (final mode in modes) {
        expect(find.byKey(ValueKey('calibration-summary-$mode')), findsOneWidget);
      }
      expect(env.saved, hasLength(3));
      expect(env.reports.keys.where((k) => k.endsWith('.html')), hasLength(3));
      expect([for (final r in asked) r['pictureMode']], ['Reference', 'Cinema Film 2', 'Bright Cinema']);
      // Every mode was switched to (the starting one last, from Cinema Film 2),
      // and each waited for the meter to see a steady picture.
      expect(find.textContaining(RegExp(r'^Settled \d+ s after the switch$')), findsNWidgets(3));
      expect(env.reports.values.where((html) => html.contains('Settled ')), hasLength(3));
      expect(link.pictureMode, 'Bright Cinema');
      // Nothing is used until asked.
      expect(settings.read(SettingsService.calibrationsByMode).isEmpty, isTrue);

      final useAll = find.byKey(const ValueKey('calibration-use-all'));
      if (useAll.evaluate().isNotEmpty) {
        await tester.tap(useAll);
        await tester.pumpAndSettle();
      }
      // Use each one still offered (any with a serious warning says "Use anyway").
      for (final mode in modes) {
        final card = find.byKey(ValueKey('calibration-summary-$mode'));
        final button = find.descendant(
          of: card,
          matching: find.byWidgetPredicate(
            (w) => w is Text && (w.data == t.calibration.use || w.data == t.calibration.useAnyway),
          ),
        );
        if (button.evaluate().isNotEmpty) {
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
      }
      final store = settings.read(SettingsService.calibrationsByMode);
      for (final mode in modes) {
        expect(store.forMode(mode), isNotNull, reason: mode);
      }
      await tester.tap(find.byKey(const ValueKey('calibration-summary-done')));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('a mode the projector won\'t switch to is skipped and said so', (tester) async {
      autoAnswer = false;
      final env = _FakeEnvironment();
      await open(tester, env, projector: link);
      await tester.tap(find.byKey(const ValueKey('calibration-modes')));
      await tester.pump();
      // Only "Bright Cinema" (on now) can run; the others time out.
      await tester.tap(find.text(t.calibration.start));
      await tester.pump();
      await pumpUntilFound(tester, find.text(t.calibration.modes.summaryTitle), maxPumps: 2000);
      expect(find.text(t.calibration.modes.switchFailed(mode: 'Reference')), findsOneWidget);
      expect(find.text(t.calibration.modes.switchFailed(mode: 'Cinema Film 2')), findsOneWidget);
      expect(env.saved, hasLength(1));
    });

    testWidgets('a mode changed by hand mid-run stops it and saves nothing', (tester) async {
      final env = _FakeEnvironment();
      await open(tester, env, projector: link);
      await tester.tap(find.text(t.calibration.start));
      await tester.pump(const Duration(seconds: 2));
      link.handle({'pictureMode': 'Reference', 'pictureModes': modes});
      await pumpUntilFound(tester, find.text(t.calibration.title));
      expect(find.text(t.calibration.modes.changedByHand(mode: 'Bright Cinema')), findsOneWidget);
      expect(settings.read(SettingsService.calibrationsByMode).isEmpty, isTrue);
    });

    testWidgets('Pick modes lets you tick some', (tester) async {
      await open(tester, _FakeEnvironment(), projector: link);
      await tester.tap(find.text(t.calibration.modes.pick));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('calibration-pick-Reference')));
      await tester.tap(find.byKey(const ValueKey('calibration-pick-Cinema Film 2')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('calibration-pick-done')));
      await tester.pumpAndSettle();
      expect(find.textContaining(t.calibration.modes.picked(count: 2)), findsOneWidget);
    });
  });

  group('Before you start checklist', () {
    testWidgets('opens first and unticked; Continue works only once every item is green', (tester) async {
      await open(tester, _FakeEnvironment(), pastChecklist: false);
      expect(find.text(t.calibration.beforeYouStart), findsOneWidget);
      expect(find.text(t.calibration.checklist.dynamicTitle), findsOneWidget);
      expect(find.textContaining('Dynamic Control › Off'), findsOneWidget);
      // The simulated meter counts as found, so only the meter is green, and
      // OK can't untick it.
      final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
      expect(state.ticked, {CalibrationChecklistItem.meter});
      expect(state.canTick(CalibrationChecklistItem.meter), isFalse);

      // Continue is dimmed: pressing it stays here.
      await tester.tap(find.text(t.calibration.checklist.continueAction));
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.beforeYouStart), findsOneWidget);

      // The focus starts on the first item that isn't green: OK ticks it.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(state.ticked, {CalibrationChecklistItem.meter, CalibrationChecklistItem.tripod});
      expect(find.textContaining(t.calibration.checklist.ticked(done: 2, count: 10)), findsOneWidget);

      await tickAll(tester);
      expect(find.text(t.calibration.checklist.allGreen), findsOneWidget);
      await tester.tap(find.text(t.calibration.checklist.continueAction));
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.title), findsOneWidget);
      expect(settings.read(SettingsService.calibrationChecklistDone), isTrue);

      // Back on set-up returns to the checklist.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.checklist.dynamicTitle), findsOneWidget);
    });

    testWidgets('once done, it still opens unticked; the last OK moves the focus to Continue', (tester) async {
      await settings.write(SettingsService.calibrationChecklistDone, true);
      await open(tester, _FakeEnvironment(), pastChecklist: false);
      final state = tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
      expect(state.ticked, {CalibrationChecklistItem.meter});
      // OK on each item in turn (the focus moves down with the arrow key).
      for (var i = 0; i < 20 && state.ticked.length < CalibrationChecklistItem.values.length; i++) {
        final focused = FocusManager.instance.primaryFocus;
        final before = state.ticked.length;
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        if (state.ticked.length == before || identical(FocusManager.instance.primaryFocus, focused)) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
        }
      }
      expect(state.ticked, hasLength(CalibrationChecklistItem.values.length));
      await tester.pump();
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

    testWidgets('a wide-colour screen asks for BT.2020 and measures on black (110 A1, Amendment 10)', (tester) async {
      await settings.write(SettingsService.wideColorDisplay, true);
      await open(tester, _FakeEnvironment(), pastChecklist: false);
      expect(find.text(t.calibration.checklist.spaceTitle(space: 'BT.2020', gamma: '2.4')), findsOneWidget);
      await tickAll(tester);
      await tester.tap(find.text(t.calibration.checklist.continueAction));
      await tester.pumpAndSettle();
      expect(find.text('BT.2020  ›'), findsOneWidget);
      expect(find.text('${t.calibration.surroundBlack}  ›'), findsOneWidget);
      expect(find.text(t.calibration.wideTargetWarning), findsNothing);
    });

    testWidgets('Clear calibration is on the checklist page, behind a confirmation (109 A1)', (tester) async {
      await settings.write(
        SettingsService.lastCalibration,
        CalibrationSummary(
          date: DateTime.utc(2026, 12, 22),
          meter: 'i1',
          target: 'bt709|gamma24',
          white: 141,
          black: 0.9,
          averageError: 11,
          lutPath: '',
          preset: 'Theater',
        ),
      );
      await open(tester, _FakeEnvironment(), pastChecklist: false);
      await tester.tap(find.text(t.calibration.clear));
      await tester.pumpAndSettle();
      expect(find.text(t.calibration.clearConfirmTitle), findsOneWidget);
      await tester.tap(find.text(t.common.cancel).last);
      await tester.pumpAndSettle();
      expect(settings.read(SettingsService.lastCalibration), isNotNull);
      await tester.tap(find.text(t.calibration.clear));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.calibration.clear).last);
      await tester.pumpAndSettle();
      expect(settings.read(SettingsService.lastCalibration), isNull);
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
