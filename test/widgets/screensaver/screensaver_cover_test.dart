import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/widgets/screensaver/screensaver_cover.dart';

/// Records the ticker mode its subtree sees and counts its own state's builds.
class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> with SingleTickerProviderStateMixin {
  static bool? tickerMode;
  static int created = 0;
  late final AnimationController spin = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void initState() {
    super.initState();
    created++;
    spin.repeat();
  }

  @override
  void dispose() {
    spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    tickerMode = TickerMode.valuesOf(context).enabled;
    return const SizedBox.expand();
  }
}

void main() {
  setUp(() {
    _ProbeState.tickerMode = null;
    _ProbeState.created = 0;
  });

  group('ScreensaverCover (PLAN_SHA_103 fix)', () {
    testWidgets('the page under a covering screensaver stops animating and is not painted', (tester) async {
      final covering = ValueNotifier<bool>(false);
      addTearDown(covering.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ScreensaverCover(covering: covering, child: const _Probe()),
        ),
      );
      expect(_ProbeState.tickerMode, isTrue);
      expect(tester.binding.hasScheduledFrame, isTrue);

      covering.value = true;
      await tester.pump();
      expect(_ProbeState.tickerMode, isFalse);
      final offstage = tester.widget<Offstage>(
        find
            .ancestor(
              of: find.byType(_Probe, skipOffstage: false),
              matching: find.byType(Offstage, skipOffstage: false),
            )
            .first,
      );
      expect(offstage.offstage, isTrue);
      // The endless animation is muted: nothing keeps asking for frames.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);

      covering.value = false;
      await tester.pump();
      expect(_ProbeState.tickerMode, isTrue);
      expect(tester.binding.hasScheduledFrame, isTrue);
      // Same state all along: the page is back exactly as it was.
      expect(_ProbeState.created, 1);
    });

    testWidgets('offstage false keeps painting but still stops animations', (tester) async {
      final covering = ValueNotifier<bool>(true);
      addTearDown(covering.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ScreensaverCover(covering: covering, offstage: false, child: const _Probe()),
        ),
      );
      expect(_ProbeState.tickerMode, isFalse);
      final offstage = tester.widget<Offstage>(
        find
            .ancestor(
              of: find.byType(_Probe, skipOffstage: false),
              matching: find.byType(Offstage, skipOffstage: false),
            )
            .first,
      );
      expect(offstage.offstage, isFalse);
    });
  });
}
