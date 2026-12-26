import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/fullscreen_state_manager.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/utils/external_link.dart';
import 'package:plezy/utils/platform_detector.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../test_helpers/prefs.dart';

/// PLAN_SHA_111: a PC that only runs Plezy.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
    PlatformDetector.debugSetIsDesktopOSOverride(true);
    TvDetectionService.debugSetTvOverride(false);
  });

  tearDown(() {
    PlatformDetector.debugSetIsDesktopOSOverride(null);
    TvDetectionService.debugSetTvOverride(null);
  });

  test('full screen is pinned by TV mode or the Dedicated player switch, on a computer only', () async {
    expect(FullscreenStateManager.pinnedFullscreen, isFalse);
    await SettingsService.instance.write(SettingsService.dedicatedPlayer, true);
    expect(FullscreenStateManager.pinnedFullscreen, isTrue);
    await SettingsService.instance.write(SettingsService.dedicatedPlayer, false);
    TvDetectionService.debugSetTvOverride(true);
    expect(FullscreenStateManager.pinnedFullscreen, isTrue);
    PlatformDetector.debugSetIsDesktopOSOverride(false);
    expect(FullscreenStateManager.pinnedFullscreen, isFalse);
  });

  testWidgets('a web link on a dedicated player shows as a QR code instead of opening a browser', (tester) async {
    await SettingsService.instance.write(SettingsService.dedicatedPlayer, true);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      ),
    );
    final shown = openExternalLink(ctx, Uri.parse('https://example.com/release'));
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('https://example.com/release'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(await shown, isTrue);
    expect(find.byType(QrImageView), findsNothing);
  });
}
