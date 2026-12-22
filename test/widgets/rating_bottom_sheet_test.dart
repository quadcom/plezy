import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/media/ids.dart';
import 'package:plezy/media/media_backend.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/media/media_server_client.dart';
import 'package:plezy/media/server_capabilities.dart';
import 'package:plezy/utils/platform_detector.dart';
import 'package:plezy/widgets/overlay_sheet.dart';
import 'package:plezy/widgets/rating_bottom_sheet.dart';

import '../test_helpers/media_items.dart';
import '../test_helpers/prefs.dart';
import '../test_helpers/theme.dart';

/// Sizing suite for [RatingBottomSheet]. The sheet no longer carries its own
/// `ConstrainedBox(maxHeight: height * 0.64/0.74)`: it is a
/// `Column(mainAxisSize: .min)` + `Flexible` + `ListView(shrinkWrap: true)`
/// whose only ceiling is the [OverlaySheetHost] cap (`viewportHeight * 0.75`,
/// itself capped at 720 on a desktop OS). Every test drives the real host so
/// the cap under test is the production one.
void main() {
  setUp(() {
    resetSharedPreferencesForTest();
    LocaleSettings.setLocaleSync(AppLocale.en);
  });

  testWidgets('a server that can rate shows one row and the sheet hugs it', (tester) async {
    await _pumpRatingSheet(
      tester,
      viewport: const Size(1280, 800),
      serverClient: _StubServerClient(ServerCapabilities.jellyfin),
      item: testMediaItem(id: 'ep-1', kind: MediaKind.episode, serverId: 'server-1', serverName: 'Living Room'),
    );

    expect(find.text(t.rateSheet.server), findsOneWidget);
    expect(find.text(t.rateSheet.noConnectedServices), findsNothing);
    expect(_listContentExtent(tester), _oneRowListExtent);
  });

  testWidgets('no server row says nothing is connected', (tester) async {
    await _pumpRatingSheet(tester, viewport: const Size(1280, 800), serverClient: null);

    expect(find.text(t.rateSheet.server), findsNothing);
    expect(find.text(t.rateSheet.noConnectedServices), findsOneWidget);
  });
}

/// The sheet body itself — the direct child of the host's capping
/// `ConstrainedBox`, so its height *is* the clamped sheet height.
final Finder _sheetFinder = find.byType(RatingBottomSheet);

/// One 54px row (48px min-height row + 6px gap) plus the list's 4/12 padding.
const double _oneRowListExtent = 54 + 16;

double _listContentExtent(WidgetTester tester) {
  final position = tester
      .state<ScrollableState>(find.descendant(of: _sheetFinder, matching: find.byType(Scrollable)))
      .position;
  return position.maxScrollExtent + position.viewportDimension;
}

Future<void> _pumpRatingSheet(
  WidgetTester tester, {
  required Size viewport,
  MediaServerClient? serverClient,
  MediaItem? item,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  // Pin the two platform gates the host's cap consults, so the 0.75/720 math
  // is the same on every machine running the suite.
  PlatformDetector.debugSetIsDesktopOSOverride(true);
  addTearDown(() => PlatformDetector.debugSetIsDesktopOSOverride(null));
  TvDetectionService.debugSetAppleTVOverride(false);
  addTearDown(() => TvDetectionService.debugSetAppleTVOverride(null));

  final resolvedItem = item ?? testMediaItem(id: 'item-1', serverId: 'server-1', serverName: 'Living Room');

  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: TargetPlatform.macOS, extensions: const [testMonoTokens]),
      home: OverlaySheetHost(
        child: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => OverlaySheetController.of(context).show<void>(
                  builder: (_) => RatingBottomSheet(item: resolvedItem, serverClient: serverClient),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

/// Narrow stand-in for the media server: while laying out, the sheet reads only
/// [capabilities] (which decides whether the server row renders at all),
/// [backend], [serverName], and [serverId].
class _StubServerClient implements MediaServerClient {
  _StubServerClient(this.capabilities);

  @override
  final ServerCapabilities capabilities;

  @override
  ServerId get serverId => ServerId('server-1');

  @override
  String? get serverName => 'Living Room';

  @override
  MediaBackend get backend => MediaBackend.jellyfin;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
