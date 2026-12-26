import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/dev/agent_bridges.dart';
import 'package:plezy/dev/dev_actions.dart';
import 'package:plezy/navigation/profile_navigation_scope.dart';
import 'package:plezy/screens/calibration/calibration_environment.dart';
import 'package:plezy/screens/calibration/calibration_screen.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_meter.dart';
import 'package:plezy/services/companion_remote/remote_pairing.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/widgets/companion_remote/remote_pairing_dialog.dart';

import '../test_helpers/prefs.dart';
import '../test_helpers/theme.dart';

class _FakeEnvironment implements CalibrationEnvironment {
  final saved = <String, String>{};
  final deleted = <String>[];
  final reports = <String, String>{};

  @override
  Future<bool> toolInstalled() async => true;

  @override
  Future<void> installTool(void Function(double progress) progress) async => progress(1);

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

  @override
  Future<String> saveReport(String fileName, String contents) async {
    reports[fileName] = contents;
    return 'C:/reports/$fileName';
  }
}

/// The direct actions an agent drives Plezy with instead of key presses
/// (PLAN_SHA_113 B). Run straight through [DevAction.run], past the developer
/// mode check that [DevActions.run] adds.
void main() {
  late SettingsService settings;
  late GlobalKey<NavigatorState> navigatorKey;

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
    navigatorKey = GlobalKey<NavigatorState>();
  });

  tearDown(() {
    DevActions.debugReset();
    profileNavigationRegistry.detachNavigator(navigatorKey);
  });

  /// Runs [name] and pumps frames until it finishes; returns its value or error.
  Future<({Object? value, Object? error})> act(
    WidgetTester tester,
    String name, [
    Map<String, dynamic> args = const {},
  ]) async {
    final action = DevActions.byName(name)!;
    Object? value;
    Object? error;
    var done = false;
    unawaited(
      Future.sync(() => action.run(DevActions.validate(action, args))).then(
        (v) {
          value = v;
          done = true;
        },
        onError: (Object e) {
          error = e;
          done = true;
        },
      ),
    );
    for (var i = 0; i < 400 && !done; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(done, isTrue, reason: '$name never finished');
    return (value: value, error: error);
  }

  Future<Map<String, dynamic>> ok(WidgetTester tester, String name, [Map<String, dynamic> args = const {}]) async {
    final r = await act(tester, name, args);
    expect(r.error, isNull, reason: '$name: ${r.error}');
    return r.value as Map<String, dynamic>;
  }

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: ThemeData(extensions: const [testMonoTokens]),
        home: home,
      ),
    );
    profileNavigationRegistry.attachNavigator(navigatorKey);
  }

  group('calibration', () {
    late _FakeEnvironment env;

    setUp(() {
      env = _FakeEnvironment();
      DevActions.calibrationRoute = () => MaterialPageRoute<void>(
        builder: (_) => CalibrationScreen(
          environment: env,
          allowSimulated: true,
          modeSettle: Duration.zero,
          freshStateWait: Duration.zero,
        ),
      );
    });

    Future<void> waitForStage(WidgetTester tester, String stage) async {
      for (var i = 0; i < 400 && CalibrationAgentBridge.current?.agentStage != stage; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(CalibrationAgentBridge.current?.agentStage, stage);
    }

    testWidgets('open, set up, start, status mid-run, result, save report, discard', (tester) async {
      await pumpApp(tester, const Text('home'));
      expect((await act(tester, 'calibration.status')).error, isA<StateError>());

      final opened = await ok(tester, 'calibration.open');
      expect(opened['stage'], 'setup');

      final setup = await ok(tester, 'calibration.setup', {
        'primaries': 'bt2020',
        'gamma': 'bt1886',
        'surround': 'grey',
        'patch_set': 'quick',
        'greys_only': 'true',
      });
      expect(setup, containsPair('primaries', 'bt2020'));
      expect(setup, containsPair('gamma', 'bt1886'));
      expect(setup, containsPair('surround', 'grey'));
      expect(setup, containsPair('patch_set', 'quick'));
      expect(setup, containsPair('greys_only', true));
      expect(find.text('BT.2020  ›'), findsOneWidget);
      expect((await act(tester, 'calibration.result')).error, isA<StateError>());

      final started = await ok(tester, 'calibration.start');
      expect(started['stage'], 'running');
      expect((await act(tester, 'calibration.setup', {'gamma': 'gamma22'})).error, isA<StateError>());

      // Mid-run: the patch counter and a reading show up.
      Map<String, dynamic> status = const {};
      for (var i = 0; i < 200 && status['patch_index'] == null; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        status = await ok(tester, 'calibration.status');
      }
      expect(status['stage'], 'running');
      expect(status['phase'], anyOf('measure', 'verify'));
      expect(status['patch_count'], greaterThan(0));
      expect(status['patch_name'], isA<String>());

      await waitForStage(tester, 'result');
      final result = await ok(tester, 'calibration.result');
      expect((result['before'] as Map)['avg_greys'], isA<double>());
      expect(result['after'], isNotNull);
      expect(result['white'], greaterThan(0));
      expect(result['warnings'], isA<List<String>>());
      expect(result['correction'], 'greysOnly');
      expect(result['lut_path'], startsWith('C:/luts/'));

      final report = await ok(tester, 'calibration.save_report');
      expect(report['path'], startsWith('C:/reports/'));
      expect(env.reports.keys.where((k) => k.endsWith('.html')), hasLength(1));

      final discarded = await ok(tester, 'calibration.discard');
      expect(discarded['deleted'], [result['lut_path']]);
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(CalibrationAgentBridge.current, isNull);
      expect(settings.read(SettingsService.lastCalibration), isNull);
    });

    testWidgets('use saves it; clear removes it without asking', (tester) async {
      await pumpApp(tester, const Text('home'));
      await ok(tester, 'calibration.open');
      await ok(tester, 'calibration.start');
      await waitForStage(tester, 'result');
      final used = await ok(tester, 'calibration.use');
      expect(used['used'], isTrue);
      await tester.pumpAndSettle();
      expect(settings.read(SettingsService.calibrationsByMode).isEmpty, isFalse);

      // Clearing checks the LUT and report files on disk: real time, not the
      // test's fake clock.
      final clear = DevActions.byName('calibration.clear')!;
      final cleared = (await tester.runAsync(() => clear.run(const {})))! as Map<String, dynamic>;
      expect(cleared['cleared'], 'all');
      expect(cleared['remaining'], isEmpty);
      expect(settings.read(SettingsService.calibrationsByMode).isEmpty, isTrue);
      expect(settings.read(SettingsService.lastCalibration), isNull);
    });

    testWidgets('open can stay on the checklist', (tester) async {
      await pumpApp(tester, const Text('home'));
      final opened = await ok(tester, 'calibration.open', {'skip_checklist': false});
      expect(opened['stage'], 'checklist');
      expect((await act(tester, 'calibration.start')).error, isA<StateError>());
    });
  });

  testWidgets('settings.open opens the named page', (tester) async {
    DevActions.settingsPages['general'] = () async => const Scaffold(body: Text('General stand-in'));
    await pumpApp(tester, const Text('home'));
    final opened = await ok(tester, 'settings.open', {'page': 'general'});
    expect(opened['opened'], 'general');
    await tester.pumpAndSettle();
    expect(find.text('General stand-in'), findsOneWidget);
    expect(() => DevActions.validate(DevActions.byName('settings.open')!, {'page': 'nowhere'}), throwsArgumentError);
    for (final page in DevActions.settingsPageNames.where((p) => p != 'settings')) {
      expect(DevActions.settingsPages, contains(page));
    }
  });

  group('companion', () {
    testWidgets('pairing_code is null with no request open, and the code while one is', (tester) async {
      late BuildContext context;
      await pumpApp(
        tester,
        Builder(
          builder: (c) {
            context = c;
            return const Text('home');
          },
        ),
      );
      expect((await act(tester, 'companion.pairing_code')).value, isNull);

      final pairing = PendingRemotePairing(
        pairId: 'p1',
        code: 'ABCD2345',
        hostNonce: const [1],
        clientNonce: const [2],
        clientIdentifier: 'ha',
        deviceName: 'Home Assistant',
        platform: 'ha',
        sourceIp: '192.0.2.1',
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      );
      final pending = ValueNotifier<PendingRemotePairing?>(pairing);
      addTearDown(pending.dispose);
      unawaited(RemotePairingDialog.show(context, pairing: pairing, pending: pending, onCancel: () {}));
      await tester.pumpAndSettle();
      final code = await ok(tester, 'companion.pairing_code');
      expect(code['code'], 'ABCD-2345');
      expect(code['device'], 'Home Assistant');

      pending.value = null;
      await tester.pumpAndSettle();
      expect((await act(tester, 'companion.pairing_code')).value, isNull);
    });
  });

  group('ui.tap and ui.focus', () {
    late Map<String, int> taps;
    late FocusNode firstFocus;
    late FocusNode secondFocus;

    setUp(() {
      taps = {};
      firstFocus = FocusNode(debugLabel: 'first');
      secondFocus = FocusNode(debugLabel: 'second');
    });

    tearDown(() {
      firstFocus.dispose();
      secondFocus.dispose();
    });

    Widget buttons() => Scaffold(
      body: Column(
        children: [
          TextButton(
            focusNode: firstFocus,
            onPressed: () => taps.update('first', (n) => n + 1, ifAbsent: () => 1),
            child: const Text('First'),
          ),
          TextButton(
            focusNode: secondFocus,
            onPressed: () => taps.update('second', (n) => n + 1, ifAbsent: () => 1),
            child: const Text('Second item'),
          ),
          TextButton(
            onPressed: () => taps.update('same0', (n) => n + 1, ifAbsent: () => 1),
            child: const Text('Same'),
          ),
          TextButton(
            onPressed: () => taps.update('same1', (n) => n + 1, ifAbsent: () => 1),
            child: const Text('Same'),
          ),
          const Text('Just words'),
        ],
      ),
    );

    testWidgets('tap presses the one match, case and spacing ignored; partial text works', (tester) async {
      await pumpApp(tester, buttons());
      await ok(tester, 'ui.tap', {'text': 'first'});
      expect(taps['first'], 1);
      final tapped = await ok(tester, 'ui.tap', {'text': '  SECOND '});
      expect(taps['second'], 1);
      expect(tapped['tapped'], 'Second item');
    });

    testWidgets('several matches need index; none or a plain label is an error', (tester) async {
      await pumpApp(tester, buttons());
      expect((await act(tester, 'ui.tap', {'text': 'Same'})).error, isA<StateError>());
      await ok(tester, 'ui.tap', {'text': 'Same', 'index': 1});
      expect(taps, {'same1': 1});
      expect((await act(tester, 'ui.tap', {'text': 'Same', 'index': 5})).error, isArgumentError);
      expect((await act(tester, 'ui.tap', {'text': 'Nowhere'})).error, isA<StateError>());
      expect((await act(tester, 'ui.tap', {'text': 'Second', 'exact': true})).error, isA<StateError>());
      expect((await act(tester, 'ui.tap', {'text': 'Just words'})).error, isA<StateError>());
    });

    testWidgets('focus moves focus without pressing', (tester) async {
      await pumpApp(tester, buttons());
      await ok(tester, 'ui.focus', {'text': 'Second item'});
      expect(secondFocus.hasPrimaryFocus, isTrue);
      await ok(tester, 'ui.focus', {'text': 'First'});
      expect(firstFocus.hasPrimaryFocus, isTrue);
      expect(taps, isEmpty);
    });
  });

  test('the new actions are listed, and the changing ones are marked', () {
    for (final name in [
      'settings.open',
      'calibration.open',
      'nav.screen',
      'ui.tap',
      'ui.focus',
      'calibration.setup',
      'calibration.start',
      'calibration.use',
      'calibration.discard',
      'calibration.save_report',
      'calibration.clear',
    ]) {
      expect(DevActions.byName(name)?.changes, isTrue, reason: name);
    }
    for (final name in [
      'calibration.status',
      'calibration.result',
      'companion.pairing_code',
      'companion.pair_status',
    ]) {
      expect(DevActions.byName(name)?.changes, isFalse, reason: name);
    }
  });

  test('nav.screen needs the main screen', () async {
    await expectLater(DevActions.openScreen('libraries'), throwsStateError);
  });
}
