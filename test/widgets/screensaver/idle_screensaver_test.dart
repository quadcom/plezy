import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/widgets/screensaver/idle_screensaver.dart';
import 'package:plezy/widgets/screensaver/screensaver_info_card.dart';
import 'package:plezy/widgets/screensaver/screensaver_slideshow.dart';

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
    testWidgets('layout A: just the basics and the open hint, bottom-right, no times', (tester) async {
      await _pump(tester, _film());
      expect(find.text('The Electric State'), findsOneWidget);
      expect(find.text('2025 · 2 h 8 min · PG-13'), findsOneWidget);
      expect(find.text('OK: open this film'), findsOneWidget);
      // Basics only (PLAN_SHA_106): no genres, no plot, no paused times.
      expect(find.text('Science Fiction · Adventure'), findsNothing);
      expect(find.textContaining('retro-futuristic'), findsNothing);
      expect(find.text('Played '), findsNothing);
      // Right-aligned in the bottom-right corner, over the corner fade.
      final screen = tester.getSize(find.byType(IdleScreensaver));
      final details = tester.getRect(find.byKey(const ValueKey('screensaver_details')));
      expect(details.right, greaterThan(screen.width * 0.85));
      expect(details.bottom, greaterThan(screen.height * 0.8));
      expect(details.left, greaterThan(screen.width * 0.4));
      expect(find.byKey(const ValueKey('screensaver_corner_fade')), findsOneWidget);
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

    testWidgets('after the fade to black nothing is left animating or drawing under it', (tester) async {
      final h = _Harness();
      Widget app(bool black) => MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              IdleScreensaver(
                film: IdleScreensaverFilm(item: _film()),
                black: black,
                clock: () => DateTime(2026, 12, 23, 22, 15),
                onDismiss: () => h.dismissed++,
                onOpen: h.opened.add,
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(app(false));
      await tester.pump(const Duration(milliseconds: 1800));
      expect(find.text('The Electric State'), findsOneWidget);

      await tester.pumpWidget(app(true));
      // Mid-fade the card is still there under the black.
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('The Electric State'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(find.byKey(const ValueKey('idle_screensaver_black')), findsOneWidget);
      expect(find.text('The Electric State'), findsNothing);
      expect(find.byType(ScreensaverSlideshow), findsNothing);
      expect(find.byType(ScreensaverCornerClock), findsNothing);
      // No ticker left: the tree settles (the slideshow's endless pan would not).
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );
      expect(tester.binding.hasScheduledFrame, isFalse);

      // Keys still reach it and close it.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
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
