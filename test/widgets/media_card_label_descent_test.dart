import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/theme/mono_theme.dart';
import 'package:plezy/widgets/media_card.dart';

import '../test_helpers/prefs.dart';
import '../test_helpers/media_items.dart';

/// PLAN_SHA_108: a card title shortened with "..." is clipped to its box, so
/// the box must keep the font's own descent on the last line, or g/y/p lose
/// their tails ("Bringing" read "Bringinq" on the theater projector).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
  });

  const longTitle = 'Skandal! Bringing Down Wirecard and everything after it';

  Widget app(Widget child) => MaterialApp(
    theme: monoTheme(dark: true),
    home: Scaffold(body: Center(child: child)),
  );

  RenderParagraph paragraphFor(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(find.textContaining(text).first);

  testWidgets('hub-row grid card title keeps the last descent', (tester) async {
    final movie = testMediaItem(id: 'm1', kind: MediaKind.movie, title: longTitle, year: 2022);
    await tester.pumpWidget(
      app(MediaCard(item: movie, width: 160, height: 240, viewModeOverride: ViewMode.grid, isOffline: true)),
    );

    final title = paragraphFor(tester, 'Skandal!');
    expect(title.didExceedMaxLines, isTrue, reason: 'the title must be shortened for the clip to apply');
    expect(title.textHeightBehavior?.applyHeightToLastDescent, isFalse);

    final caption = paragraphFor(tester, '2022');
    expect(caption.textHeightBehavior?.applyHeightToLastDescent, isFalse);
  });

  testWidgets('list card title keeps the last descent', (tester) async {
    final movie = testMediaItem(id: 'm2', kind: MediaKind.movie, title: longTitle, year: 2022);
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 360,
          child: MediaCard(item: movie, viewModeOverride: ViewMode.list, isOffline: true),
        ),
      ),
    );

    expect(paragraphFor(tester, 'Skandal!').textHeightBehavior?.applyHeightToLastDescent, isFalse);
  });
}
