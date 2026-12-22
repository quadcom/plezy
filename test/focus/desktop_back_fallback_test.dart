import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/focus/page_back_scope.dart';

/// local/plans/episode-detail-back.md: on a computer a Back key no page used
/// goes back one page (the theater PC's remote sends browserBack).
void main() {
  setUp(() => DesktopBackFallback.debugEnabledOverride = true);
  tearDown(() => DesktopBackFallback.debugEnabledOverride = null);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // Home -> a page with a focusable button and no Back handling of its own.
  Future<void> openBarePage(WidgetTester tester, {Widget? body}) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => DesktopBackFallback(child: child!),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: body ?? TextButton(autofocus: true, onPressed: () {}, child: const Text('bare page')),
                ),
              ),
            ),
            child: const Text('home'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await settle(tester);
  }

  testWidgets('browserBack on a page that ignores it goes back one page', (tester) async {
    await openBarePage(tester);
    expect(find.text('bare page'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.browserBack, platform: 'windows');
    await settle(tester);

    expect(find.text('bare page'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('does nothing on the first page', (tester) async {
    await openBarePage(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.browserBack, platform: 'windows');
    await settle(tester);
    expect(find.text('home'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.browserBack, platform: 'windows');
    await settle(tester);
    expect(find.text('home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dialog that must not be dismissed stays, and so does its page', (tester) async {
    await openBarePage(tester);
    final context = tester.element(find.text('bare page'));
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          content: TextButton(autofocus: true, onPressed: () {}, child: const Text('stay')),
        ),
      ),
    );
    await settle(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.browserBack, platform: 'windows');
    await settle(tester);

    expect(find.text('stay'), findsOneWidget);
    expect(find.text('bare page'), findsOneWidget);
  });

  testWidgets('a page that handles Back itself is popped once, not twice', (tester) async {
    await openBarePage(
      tester,
      body: Builder(
        builder: (context) => Focus(
          onKeyEvent: (_, event) {
            if (event.logicalKey != LogicalKeyboardKey.browserBack) return KeyEventResult.ignored;
            if (event is KeyUpEvent) Navigator.pop(context);
            return KeyEventResult.handled;
          },
          child: TextButton(autofocus: true, onPressed: () {}, child: const Text('own handler')),
        ),
      ),
    );
    expect(find.text('own handler'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.browserBack, platform: 'windows');
    await settle(tester);

    expect(find.text('own handler'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('leaves Escape alone while text is being edited', (tester) async {
    await openBarePage(tester, body: const TextField(autofocus: true));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape, platform: 'windows');
    await settle(tester);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('off on Android (the system back does this there)', (tester) async {
    DesktopBackFallback.debugEnabledOverride = false;
    await openBarePage(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.browserBack, platform: 'windows');
    await settle(tester);
    expect(find.text('bare page'), findsOneWidget);
  });
}
