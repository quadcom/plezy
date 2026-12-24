import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:plezy/focus/transport_keys.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/screens/video_player/widgets/paused_screensaver.dart';
import 'package:plezy/widgets/screensaver/screensaver_frames.dart';
import 'package:plezy/widgets/screensaver/screensaver_info_card.dart';

MediaItem _film() => MediaItem.jellyfin(
  id: 'm1',
  kind: MediaKind.movie,
  title: 'The Electric State',
  year: 2025,
  contentRating: 'PG-13',
  durationMs: const Duration(minutes: 117, seconds: 40).inMilliseconds,
);

MediaItem _episode() => MediaItem.jellyfin(
  id: 'e1',
  kind: MediaKind.episode,
  title: 'Pilot',
  grandparentTitle: 'Firefly',
  parentIndex: 1,
  index: 2,
);

class _Harness {
  int dismissed = 0;
  final resumed = <TransportCommand>[];
}

Future<_Harness> _pump(WidgetTester tester, MediaItem item) async {
  final h = _Harness();
  final focusBelow = FocusNode(debugLabel: 'below');
  addTearDown(focusBelow.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Stack(
          children: [
            Focus(focusNode: focusBelow, autofocus: true, child: const SizedBox.expand()),
            PausedScreensaver(
              item: item,
              progress: const ScreensaverProgress(
                position: Duration(minutes: 72, seconds: 30),
                duration: Duration(minutes: 117, seconds: 40),
              ),
              clock: () => DateTime(2026, 12, 23, 21, 2),
              onDismiss: () => h.dismissed++,
              onResume: h.resumed.add,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1200));
  return h;
}

Iterable<String> _rolling(WidgetTester tester) => tester
    .widgetList<ScreensaverRollingText>(find.byType(ScreensaverRollingText))
    // intl puts a narrow no-break space before AM/PM.
    .map((w) => w.text.replaceAll('\u202f', ' ').replaceAll('\u00a0', ' '));

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('Paused screensaver (PLAN_SHA_102)', () {
    testWidgets('shows the title, details, Played, Left, Ends at and the clock', (tester) async {
      await _pump(tester, _film());
      expect(find.text('The Electric State'), findsOneWidget);
      expect(find.textContaining('2025'), findsOneWidget);
      expect(find.text('Played '), findsOneWidget);
      expect(find.text('Left '), findsOneWidget);
      expect(find.text('Ends at '), findsOneWidget);
      expect(find.text('PAUSED'), findsOneWidget);
      // Layout A (PLAN_SHA_106): no OK hint while paused; details bottom-right.
      expect(find.text('OK: open this film'), findsNothing);
      final screen = tester.getSize(find.byType(PausedScreensaver));
      final details = tester.getRect(find.byKey(const ValueKey('screensaver_details')));
      expect(details.right, greaterThan(screen.width * 0.85));
      expect(details.bottom, greaterThan(screen.height * 0.8));
      expect(find.byKey(const ValueKey('screensaver_corner_fade')), findsOneWidget);
      final values = _rolling(tester).toList();
      expect(values, containsAll(<String>['1:12:30', '45:10', '9:47 PM', '9:02 PM']));
      await _unmount(tester);
    });

    testWidgets('an episode shows its show and "S1 · E2 · Pilot"', (tester) async {
      await _pump(tester, _episode());
      expect(find.text('Firefly'), findsOneWidget);
      expect(find.text('S1 · E2 · Pilot'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('it takes focus; the first key only closes it', (tester) async {
      final h = await _pump(tester, _film());
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(h.dismissed, 1);
      expect(h.resumed, isEmpty);
      // A second key before the parent removes it does nothing more.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(h.dismissed, 1);
      await _unmount(tester);
    });

    testWidgets('Play on the remote closes it and resumes', (tester) async {
      final h = await _pump(tester, _film());
      await tester.sendKeyEvent(LogicalKeyboardKey.mediaPlayPause);
      await tester.pump();
      expect(h.resumed, [TransportCommand.toggle]);
      expect(h.dismissed, 0);
      await _unmount(tester);
    });

    testWidgets('a click closes it', (tester) async {
      final h = await _pump(tester, _film());
      await tester.tapAt(const Offset(400, 300));
      await tester.pump();
      expect(h.dismissed, 1);
      await _unmount(tester);
    });
  });
}
