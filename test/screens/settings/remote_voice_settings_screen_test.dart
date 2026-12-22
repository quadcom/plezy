import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/settings/remote_voice_settings_screen.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/services/voice/speech_download.dart';
import 'package:plezy/services/voice/speech_engine.dart';
import 'package:plezy/theme/mono_theme.dart';

import '../../test_helpers/prefs.dart';

/// The speech engine without files, downloads or processes.
class _FakeEngine extends ManagedSpeechEngine {
  _FakeEngine() : super(rootDirectory: () async => throw UnimplementedError());

  bool installed = false;
  final installs = <SpeechModel>[];
  int stops = 0;
  int removes = 0;

  @override
  Future<bool> isInstalled(SpeechModel model) async => installed;

  @override
  Future<int> bytesToDownload(SpeechModel model) async => installed ? 0 : 157000000;

  @override
  Future<void> install(SpeechModel model) async {
    installs.add(model);
    installed = true;
    status.value = const SpeechEngineStatus(SpeechEngineState.installed);
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> remove() async {
    removes++;
    installed = false;
    status.value = const SpeechEngineStatus(SpeechEngineState.notInstalled);
  }
}

void main() {
  late _FakeEngine engine;

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
    LocaleSettings.setLocaleSync(AppLocale.en);
    engine = _FakeEngine();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: monoTheme(dark: true),
        home: RemoteVoiceSettingsScreen(engine: engine),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the engine as not downloaded with its size, and the automatic address', (tester) async {
    await pumpScreen(tester);
    expect(find.text(t.remoteVoice.engineNotDownloaded(size: 157)), findsOneWidget);
    expect(find.text(t.remoteVoice.modelStandard(size: SpeechModel.standard.download.megabytes)), findsOneWidget);
    expect(find.text(t.remoteVoice.serverAutomatic), findsOneWidget);
  });

  testWidgets('tapping the engine row downloads it', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text(t.remoteVoice.engine));
    await tester.pumpAndSettle();
    expect(engine.installs, [SpeechModel.standard]);
    expect(find.text(t.remoteVoice.engineReady), findsOneWidget);
  });

  testWidgets('a downloaded engine can be deleted after a confirm', (tester) async {
    engine.installed = true;
    await pumpScreen(tester);
    expect(find.text(t.remoteVoice.engineReady), findsOneWidget);
    await tester.tap(find.text(t.remoteVoice.engine));
    await tester.pumpAndSettle();
    expect(find.text(t.remoteVoice.removeTitle), findsOneWidget);
    await tester.tap(find.text(t.common.delete));
    await tester.pumpAndSettle();
    expect(engine.removes, 1);
    expect(find.text(t.remoteVoice.engineNotDownloaded(size: 157)), findsOneWidget);
  });

  testWidgets('a set server address means the engine is not used', (tester) async {
    await SettingsService.instance.write(SettingsService.voiceSpeechServer, 'http://192.0.2.5:9000/inference');
    await pumpScreen(tester);
    expect(find.text(t.remoteVoice.engineNotUsed), findsOneWidget);
    expect(find.text('http://192.0.2.5:9000/inference'), findsOneWidget);
  });

  testWidgets('picking the other model saves it and stops the running server', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text(t.remoteVoice.model));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.remoteVoice.modelAccurate(size: SpeechModel.accurate.download.megabytes)).last);
    await tester.pumpAndSettle();
    expect(SettingsService.instance.read(SettingsService.voiceSpeechModel), SpeechModel.accurate);
    expect(engine.stops, 1);
  });
}
