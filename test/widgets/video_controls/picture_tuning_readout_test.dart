import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_remote.dart';
import 'package:plezy/widgets/video_controls/picture_tuning_readout.dart';

void main() {
  late ValueNotifier<PictureTuningReadout?> readout;

  setUp(() => readout = ValueNotifier(null));

  Future<void> pumpOverlay(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Stack(
          children: [
            const Focus(autofocus: true, child: SizedBox.expand()),
            PictureTuningReadoutOverlay(readout: readout, holdFor: const Duration(seconds: 3)),
          ],
        ),
      ),
    ),
  );

  double opacity(WidgetTester tester) => tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

  PictureTuningReadout make(int serial, String value) => PictureTuningReadout(
    serial: serial,
    group: 'Output',
    label: 'Target peak',
    value: value,
    fraction: 0.4,
    defaultFraction: 0.2,
    note: 'Preset: Theater',
  );

  testWidgets('hidden until a change, then shows the setting, then fades after the hold', (tester) async {
    await pumpOverlay(tester);
    expect(opacity(tester), 0);

    readout.value = make(1, '200 nits');
    await tester.pump();
    expect(opacity(tester), 1);
    expect(find.text('Target peak'), findsOneWidget);
    expect(find.text('200 nits'), findsOneWidget);
    expect(find.text('OUTPUT'), findsOneWidget);
    expect(find.text('Preset: Theater'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    // A new change updates in place and restarts the hold.
    readout.value = make(2, '205 nits');
    await tester.pump();
    expect(find.text('205 nits'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(opacity(tester), 1);

    await tester.pump(const Duration(seconds: 2));
    expect(opacity(tester), 0);
    await tester.pumpAndSettle();
  });

  testWidgets('a change made before the player opened is not shown', (tester) async {
    readout.value = make(5, 'old');
    await pumpOverlay(tester);
    expect(opacity(tester), 0);
  });

  testWidgets('never takes focus or catches a tap', (tester) async {
    await pumpOverlay(tester);
    final focusedBefore = FocusManager.instance.primaryFocus;
    readout.value = make(1, '200 nits');
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, same(focusedBefore));
    expect(
      find.descendant(of: find.byType(PictureTuningReadoutOverlay), matching: find.byType(ExcludeFocus)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(PictureTuningReadoutOverlay), matching: find.byType(IgnorePointer)),
      findsWidgets,
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
