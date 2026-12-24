import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/focus/input_mode_tracker.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/providers/offline_mode_provider.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/widgets/offline_server_card.dart';

import '../test_helpers/prefs.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    TranslationProvider(
      child: InputModeTracker(
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() => LocaleSettings.setLocaleSync(AppLocale.en));

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
  });

  tearDown(SettingsService.resetForTesting);

  group('OfflineServerCard (PLAN_SHA_101)', () {
    testWidgets('names the server, says why, counts down, Try now has focus', (tester) async {
      var tries = 0;
      var settings = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        OfflineServerCard(
          serverName: 'PlezyFin',
          reason: OfflineModeReason.noServerConnection,
          secondsLeft: 12,
          isRetrying: false,
          onTryNow: () => tries++,
          onOpenSettings: () => settings++,
          tryNowFocusNode: focus,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Can't reach PlezyFin"), findsOneWidget);
      expect(find.text(t.serverRetry.reasonNoServer), findsOneWidget);
      expect(find.text('Trying again in '), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(focus.hasFocus, isTrue);

      await tester.tap(find.text('Try now'));
      expect(tries, 1);
      await tester.tap(find.text('Settings'));
      expect(settings, 1);
    });

    testWidgets('falls back to "your server" and shows the no-network reason', (tester) async {
      await _pump(
        tester,
        OfflineServerCard(
          serverName: null,
          reason: OfflineModeReason.noNetworkConnection,
          secondsLeft: 0,
          isRetrying: true,
          onTryNow: () {},
          onOpenSettings: () {},
        ),
      );
      expect(find.text("Can't reach your server"), findsOneWidget);
      expect(find.text(t.serverRetry.reasonNoNetwork), findsOneWidget);
      expect(find.text(t.serverRetry.tryingNow), findsOneWidget);
    });

    test('sign-in refusal gets its own reason', () {
      expect(offlineReasonText(OfflineModeReason.onlyAuthErrorServers), t.serverRetry.reasonSignIn);
      expect(offlineReasonText(null), t.serverRetry.reasonNoServer);
    });
  });

  group('OfflineServerBar', () {
    testWidgets('shows the server and a Try now button', (tester) async {
      var tries = 0;
      await _pump(
        tester,
        OfflineServerBar(serverName: 'PlezyFin', secondsLeft: 45, isRetrying: false, onTryNow: () => tries++),
      );
      expect(find.text("Can't reach PlezyFin"), findsOneWidget);
      await tester.tap(find.text('Try now'));
      expect(tries, 1);
    });
  });
}
