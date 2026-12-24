import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/widgets/screensaver/idle_screensaver.dart';

MediaItem _film({int? viewOffsetMs}) => MediaItem.jellyfin(
  id: 'm1',
  kind: MediaKind.movie,
  title: 'The Electric State',
  year: 2025,
  contentRating: 'PG-13',
  genres: const ['Science Fiction', 'Adventure'],
  summary: 'An orphaned teen travels across a retro-futuristic America with a robot.',
  durationMs: const Duration(minutes: 128).inMilliseconds,
  viewOffsetMs: viewOffsetMs,
);

class _Harness {
  int dismissed = 0;
  final opened = <MediaItem>[];
}

Future<_Harness> _pump(WidgetTester tester, MediaItem item, {bool black = false}) async {
  final h = _Harness();
  final focusBelow = FocusNode(debugLabel: 'below');
  addTearDown(focusBelow.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Stack(
          children: [
            Focus(focusNode: focusBelow, autofocus: true, child: const SizedBox.expand()),
            IdleScreensaver(
              film: IdleScreensaverFilm(item: item),
              black: black,
              clock: () => DateTime(2026, 12, 23, 22, 15),
              onDismiss: () => h.dismissed++,
              onOpen: h.opened.add,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1800));
  return h;
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('Idle screensaver (PLAN_SHA_103)', () {
    testWidgets('shows the title, details, genres, plot and the open hint', (tester) async {
      await _pump(tester, _film());
      expect(find.text('The Electric State'), findsOneWidget);
      expect(find.textContaining('2025'), findsOneWidget);
      expect(find.text('Science Fiction · Adventure'), findsOneWidget);
      expect(find.textContaining('retro-futuristic'), findsOneWidget);
      expect(find.text('OK: open this film'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('a film in Continue Watching says how much is left', (tester) async {
      await _pump(tester, _film(viewOffsetMs: const Duration(minutes: 83).inMilliseconds));
      expect(find.text('45 min left'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('OK opens the film on screen', (tester) async {
      final h = await _pump(tester, _film());
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(h.opened.single.id, 'm1');
      expect(h.dismissed, 0);
      await _unmount(tester);
    });

    testWidgets('any other key only closes it', (tester) async {
      final h = await _pump(tester, _film());
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(h.dismissed, 1);
      expect(h.opened, isEmpty);
      // A second key before it is gone does nothing more.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(h.dismissed, 1);
      await _unmount(tester);
    });

    testWidgets('a click closes it', (tester) async {
      final h = await _pump(tester, _film());
      await tester.tapAt(const Offset(200, 200));
      expect(h.dismissed, 1);
      await _unmount(tester);
    });

    testWidgets('once black, OK only closes it', (tester) async {
      final h = await _pump(tester, _film(), black: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(h.opened, isEmpty);
      expect(h.dismissed, 1);
      await _unmount(tester);
    });
  });
}
