import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/settings/receiver_volume_settings_screen.dart';
import 'package:plezy/services/receiver/eiscp.dart';
import 'package:plezy/services/receiver/receiver_volume_service.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/theme/mono_theme.dart';
import 'package:plezy/widgets/receiver_volume_badge.dart';

import '../../test_helpers/prefs.dart';

class _FakeService extends ReceiverVolumeService {
  final tests = <(String, int)>[];
  int keepFullCalls = 0;

  @override
  Future<bool> keepWindowsVolumeFull() async {
    keepFullCalls++;
    return true;
  }

  ReceiverTestResult answer = const ReceiverTestResult(reached: true, volume: 0x50, muted: false);

  @override
  Future<ReceiverTestResult> test(
    String host,
    int port, {
    Duration timeout = ReceiverVolumeService.connectTimeout,
  }) async {
    tests.add((host, port));
    return answer;
  }
}

void main() {
  late _FakeService service;

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
    LocaleSettings.setLocaleSync(AppLocale.en);
    service = _FakeService();
  });

  Future<void> pumpScreen(WidgetTester tester, {List<FoundReceiver> found = const []}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: monoTheme(dark: true),
        home: ReceiverVolumeSettingsScreen(service: service, discover: () async => found),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('off by default, no address, port 60128, no Test row', (tester) async {
    await pumpScreen(tester);
    expect(SettingsService.instance.read(SettingsService.receiverVolumeEnabled), isFalse);
    expect(find.text(t.receiverVolume.addressNotSet), findsOneWidget);
    expect(find.text('60128'), findsOneWidget);
    expect(find.text(t.receiverVolume.test), findsNothing);
    expect(find.text(t.receiverVolume.maxVolumeHint(volume: '70')), findsOneWidget);
  });

  testWidgets('"Keep Windows volume at 100%" is off by default; turning it on applies at once', (tester) async {
    await pumpScreen(tester);
    expect(SettingsService.instance.read(SettingsService.keepWindowsVolumeFull), isFalse);
    final row = find.text(t.receiverVolume.keepWindowsFull);
    expect(row, findsOneWidget);
    expect(service.keepFullCalls, 0);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(SettingsService.instance.read(SettingsService.keepWindowsVolumeFull), isTrue);
    expect(service.keepFullCalls, 1);
  });

  testWidgets('volume keys go to Windows by default; picking the receiver saves it', (tester) async {
    await pumpScreen(tester);
    expect(find.textContaining(t.receiverVolume.targetWindowsHint), findsOneWidget);
    await tester.tap(find.text(t.receiverVolume.keysTarget));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.receiverVolume.targetReceiver));
    await tester.pumpAndSettle();
    expect(SettingsService.instance.read(SettingsService.receiverVolumeEnabled), isTrue);
    expect(find.textContaining(t.receiverVolume.enableHint), findsOneWidget);
  });

  testWidgets('Find receiver lists what answered; picking one saves its address and port', (tester) async {
    await pumpScreen(
      tester,
      found: const [FoundReceiver(model: 'TX-RZ50', address: '192.0.2.40', port: 60128, id: 'x')],
    );
    await tester.tap(find.text(t.receiverVolume.find));
    await tester.pumpAndSettle();
    expect(find.text(t.receiverVolume.pickTitle), findsOneWidget);
    await tester.tap(find.text('TX-RZ50 (192.0.2.40)'));
    await tester.pumpAndSettle();
    expect(SettingsService.instance.read(SettingsService.receiverAddress), '192.0.2.40');
    expect(find.text('192.0.2.40'), findsOneWidget);
    expect(find.text(t.receiverVolume.test), findsOneWidget);
  });

  testWidgets('Find receiver with no answer says so', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text(t.receiverVolume.find));
    await tester.pumpAndSettle();
    expect(find.text(t.receiverVolume.noneFound), findsOneWidget);
  });

  testWidgets('Test asks the receiver at the saved address and shows its volume', (tester) async {
    await SettingsService.instance.write(SettingsService.receiverAddress, '192.0.2.40');
    await pumpScreen(tester);
    await tester.tap(find.text(t.receiverVolume.test));
    await tester.pumpAndSettle();
    expect(service.tests, [('192.0.2.40', 60128)]);
    expect(find.text(t.receiverVolume.testOk(volume: '40')), findsOneWidget);
  });

  testWidgets('Test of an unreachable receiver says so', (tester) async {
    service.answer = const ReceiverTestResult(reached: false);
    await SettingsService.instance.write(SettingsService.receiverAddress, '192.0.2.40');
    await pumpScreen(tester);
    await tester.tap(find.text(t.receiverVolume.test));
    await tester.pumpAndSettle();
    expect(find.text(t.receiverVolume.unreachable), findsOneWidget);
  });

  test('address check: IPs and names yes, URLs no', () {
    expect(ReceiverVolumeSettingsScreen.isValidAddress('192.0.2.40'), isTrue);
    expect(ReceiverVolumeSettingsScreen.isValidAddress('onkyo.lan'), isTrue);
    expect(ReceiverVolumeSettingsScreen.isValidAddress('http://192.0.2.40'), isFalse);
    expect(ReceiverVolumeSettingsScreen.isValidAddress('192.0.2.40/x'), isFalse);
    expect(ReceiverVolumeSettingsScreen.isValidAddress('my receiver'), isFalse);
  });

  group('badge', () {
    Future<void> pumpBadge(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: monoTheme(dark: true),
          home: ReceiverVolumeBadgeHost(enabled: true, service: service, child: const SizedBox.expand()),
        ),
      );
    }

    testWidgets('shows the reported volume, then fades', (tester) async {
      await pumpBadge(tester);
      expect(find.text('40.5'), findsNothing);
      service.badge.value = ReceiverVolumeBadge(volume: 0x51, muted: false);
      await tester.pump();
      expect(find.text('40.5'), findsOneWidget);
      final opacity = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(opacity.opacity, 1);
      await tester.pump(ReceiverVolumeBadgeView.showFor + const Duration(milliseconds: 10));
      expect(tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('at the maximum says so', (tester) async {
      await pumpBadge(tester);
      service.badge.value = ReceiverVolumeBadge(volume: 140, muted: false, atMax: true);
      await tester.pump();
      expect(find.text(t.receiverVolume.atMax(volume: '70')), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('muted says Muted', (tester) async {
      await pumpBadge(tester);
      service.badge.value = ReceiverVolumeBadge(volume: 0x51, muted: true);
      await tester.pump();
      expect(find.text(t.receiverVolume.muted), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets("Windows' own volume shows as a percent", (tester) async {
      await pumpBadge(tester);
      service.badge.value = ReceiverVolumeBadge(volume: null, percent: 38, muted: false);
      await tester.pump();
      expect(find.text('38%'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('off: the child alone', (tester) async {
      await tester.pumpWidget(
        ReceiverVolumeBadgeHost(
          enabled: false,
          service: service,
          child: const SizedBox(key: Key('child')),
        ),
      );
      expect(find.byType(ReceiverVolumeBadgeView), findsNothing);
      expect(find.byKey(const Key('child')), findsOneWidget);
    });
  });
}
