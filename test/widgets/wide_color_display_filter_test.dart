import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/widgets/wide_color_display_filter.dart';

import '../test_helpers/prefs.dart';

/// PLAN_SHA_110: menus converted to BT.2020 for a wide-colour screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
  });

  testWidgets('off: no filter; on: one BT.709 -> BT.2020 filter; state survives the switch', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WideColorDisplayFilter(child: _Counter())));
    expect(find.byType(ColorFiltered), findsNothing);

    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    await SettingsService.instance.write(SettingsService.wideColorDisplay, true);
    await tester.pump();
    final filtered = tester.widget<ColorFiltered>(find.byType(ColorFiltered));
    expect(filtered.colorFilter, const ColorFilter.matrix(WideColorDisplayFilter.bt709ToBt2020));
    expect(find.text('1'), findsOneWidget, reason: 'the app keeps its state when the filter is added');

    await SettingsService.instance.write(SettingsService.wideColorDisplay, false);
    await tester.pump();
    expect(find.byType(ColorFiltered), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  test('matrix leaves alpha alone and keeps white white', () {
    const m = WideColorDisplayFilter.bt709ToBt2020;
    expect(m.sublist(15, 20), [0, 0, 0, 1, 0]);
    for (var row = 0; row < 3; row++) {
      final sum = m[row * 5] + m[row * 5 + 1] + m[row * 5 + 2];
      expect(sum, moreOrLessEquals(1.0, epsilon: 0.0005));
    }
  });
}

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int n = 0;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('$n'),
      TextButton(onPressed: () => setState(() => n++), child: const Text('+')),
    ],
  );
}
