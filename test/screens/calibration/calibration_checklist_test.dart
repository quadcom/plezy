import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/calibration/calibration_checklist.dart';
import 'package:plezy/screens/calibration/calibration_checklist_checks.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/projector/projector_link.dart';

/// The checklist must be all green before Continue (auto-calibration.md
/// Amendment 15, with its change: Home Assistant turns laser dimming and the
/// enhancers off for the run, so those are green when it handles them).
void main() {
  late int continued;

  setUp(() => continued = 0);

  Future<CalibrationChecklistState> pump(
    WidgetTester tester, {
    bool meterFound = true,
    bool doneBefore = false,
    bool homeAssistantConnected = false,
    ProjectorState? projectorState,
    Duration? projectorOnFor,
    CalibrationPrimaries primaries = CalibrationPrimaries.bt2020,
    CalibrationGamma gamma = CalibrationGamma.gamma24,
  }) async {
    tester.view.physicalSize = const Size(1920, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalibrationChecklist(
            meterStatus: meterFound ? 'Found: i1' : 'No meter',
            meterFound: meterFound,
            checkingMeter: false,
            onCheckMeter: () {},
            primaries: primaries,
            gamma: gamma,
            hdrOutput: false,
            doneBefore: doneBefore,
            onContinue: () => continued++,
            onCancel: () {},
            homeAssistantConnected: homeAssistantConnected,
            projectorState: projectorState,
            projectorOnFor: projectorOnFor,
          ),
        ),
      ),
    );
    return tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
  }

  Future<void> tap(WidgetTester tester, CalibrationChecklistItem item) async {
    await tester.tap(find.byKey(ValueKey('calibration-checklist-${item.name}')));
    await tester.pump();
  }

  Future<void> tickAllManual(WidgetTester tester, CalibrationChecklistState state) async {
    for (final item in CalibrationChecklistItem.values) {
      if (!state.ticked.contains(item) && state.canTick(item)) await tap(tester, item);
    }
  }

  Future<void> pressContinue(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('calibration-checklist-continue')));
    await tester.pump();
  }

  const fullState = ProjectorState(
    pictureMode: 'Reference',
    dynamicControl: 'limited',
    enhancers: {'contrastEnhancer': 'high', 'motionflow': 'off'},
    colourTemperature: 'D65',
    colourSpace: 'BT.2020',
    gamma: '2.4',
  );

  testWidgets('Continue is disabled until every item is green, and says what is not', (tester) async {
    final state = await pump(tester);
    expect(state.ticked, {CalibrationChecklistItem.meter});
    await pressContinue(tester);
    expect(continued, 0);
    final c = t.calibration.checklist;
    expect(find.textContaining(c.notGreen(items: '${c.short.tripod}, ${c.short.warm}')), findsOneWidget);
    expect(find.textContaining(c.short.colourSpace), findsOneWidget);

    await tickAllManual(tester, state);
    expect(state.ticked, hasLength(CalibrationChecklistItem.values.length));
    expect(find.text(c.allGreen), findsOneWidget);
    await pressContinue(tester);
    expect(continued, 1);

    // OK on a ticked item unticks it, and Continue is off again.
    await tap(tester, CalibrationChecklistItem.dark);
    await pressContinue(tester);
    expect(continued, 1);
    expect(find.textContaining(c.notGreen(items: c.short.dark)), findsOneWidget);
  });

  testWidgets('the meter is green only while one is found, never by OK', (tester) async {
    final state = await pump(tester, meterFound: false);
    expect(state.canTick(CalibrationChecklistItem.meter), isFalse);
    await tap(tester, CalibrationChecklistItem.meter);
    expect(state.ticked, isNot(contains(CalibrationChecklistItem.meter)));
    await tickAllManual(tester, state);
    await pressContinue(tester);
    expect(continued, 0);
    await pump(tester, meterFound: true);
    expect(state.ticked, hasLength(CalibrationChecklistItem.values.length));
  });

  testWidgets('a finished checklist still opens unticked', (tester) async {
    final state = await pump(tester, doneBefore: true);
    expect(state.ticked, {CalibrationChecklistItem.meter});
  });

  testWidgets('Home Assistant sets what it can see; those can\'t be ticked by hand', (tester) async {
    final state = await pump(
      tester,
      homeAssistantConnected: true,
      projectorState: fullState,
      projectorOnFor: const Duration(minutes: 45),
    );
    final c = t.calibration.checklist;
    expect(
      state.ticked,
      containsAll([
        CalibrationChecklistItem.warm,
        CalibrationChecklistItem.preset,
        CalibrationChecklistItem.dynamicControl,
        CalibrationChecklistItem.enhancers,
        CalibrationChecklistItem.colourTemp,
        CalibrationChecklistItem.colourSpace,
      ]),
    );
    for (final item in [
      CalibrationChecklistItem.warm,
      CalibrationChecklistItem.preset,
      CalibrationChecklistItem.dynamicControl,
      CalibrationChecklistItem.enhancers,
      CalibrationChecklistItem.colourTemp,
      CalibrationChecklistItem.colourSpace,
    ]) {
      expect(state.canTick(item), isFalse, reason: item.name);
    }
    // Dimming and enhancers are still on now: Home Assistant turns them off
    // for the run, so they don't block Continue.
    expect(find.text(c.haHandlesNow(value: 'limited')), findsOneWidget);
    expect(find.text(c.enhancersHaHandlesNow(names: 'Contrast Enhancer (high)')), findsOneWidget);
    expect(find.text(c.haSays(value: 'D65')), findsOneWidget);
    expect(find.text(c.spaceSays(space: 'BT.2020', gamma: '2.4')), findsOneWidget);
    await tap(tester, CalibrationChecklistItem.colourTemp);
    expect(state.ticked, contains(CalibrationChecklistItem.colourTemp));
    await tickAllManual(tester, state);
    await pressContinue(tester);
    expect(continued, 1);
  });

  testWidgets('a wrong value from Home Assistant is red and blocks Continue', (tester) async {
    final state = await pump(
      tester,
      homeAssistantConnected: true,
      projectorState: const ProjectorState(
        pictureMode: 'Reference',
        colourTemperature: 'Warm 1',
        colourSpace: 'bt709',
        gamma: '2.4',
      ),
    );
    final c = t.calibration.checklist;
    expect(state.ticked, isNot(contains(CalibrationChecklistItem.colourTemp)));
    expect(state.ticked, isNot(contains(CalibrationChecklistItem.colourSpace)));
    expect(find.text(c.haSaysChange(value: 'Warm 1')), findsOneWidget);
    expect(find.text(c.spaceSaysChange(space: 'bt709', gamma: '2.4')), findsOneWidget);
    await tap(tester, CalibrationChecklistItem.colourTemp);
    expect(state.ticked, isNot(contains(CalibrationChecklistItem.colourTemp)), reason: 'no hand tick over HA');
    await tickAllManual(tester, state);
    await pressContinue(tester);
    expect(continued, 0);
  });

  testWidgets('the warm-up turns green only after 30 minutes on', (tester) async {
    var state = await pump(tester, projectorState: fullState, projectorOnFor: const Duration(minutes: 10));
    expect(state.ticked, isNot(contains(CalibrationChecklistItem.warm)));
    expect(state.canTick(CalibrationChecklistItem.warm), isFalse);
    state = await pump(tester, projectorState: fullState, projectorOnFor: const Duration(minutes: 30));
    expect(state.ticked, contains(CalibrationChecklistItem.warm));
  });

  testWidgets('fields Home Assistant doesn\'t send stay manual ticks', (tester) async {
    final state = await pump(tester, projectorState: const ProjectorState(pictureMode: 'Reference'));
    expect(state.ticked, {CalibrationChecklistItem.meter, CalibrationChecklistItem.preset});
    for (final item in [
      CalibrationChecklistItem.warm,
      CalibrationChecklistItem.dynamicControl,
      CalibrationChecklistItem.enhancers,
      CalibrationChecklistItem.colourTemp,
      CalibrationChecklistItem.colourSpace,
    ]) {
      expect(state.canTick(item), isTrue, reason: item.name);
    }
    await tickAllManual(tester, state);
    await pressContinue(tester);
    expect(continued, 1);
  });

  testWidgets('no Home Assistant: everything but the meter is a manual tick', (tester) async {
    final state = await pump(tester);
    for (final item in CalibrationChecklistItem.values.skip(1)) {
      expect(state.canTick(item), isTrue, reason: item.name);
    }
  });

  testWidgets('a projector that is off turns Home Assistant\'s items red', (tester) async {
    final state = await pump(
      tester,
      homeAssistantConnected: true,
      projectorState: const ProjectorState(connected: false),
    );
    for (final item in [
      CalibrationChecklistItem.warm,
      CalibrationChecklistItem.preset,
      CalibrationChecklistItem.dynamicControl,
      CalibrationChecklistItem.enhancers,
      CalibrationChecklistItem.colourTemp,
      CalibrationChecklistItem.colourSpace,
    ]) {
      expect(state.ticked, isNot(contains(item)), reason: item.name);
      expect(state.canTick(item), isFalse, reason: item.name);
    }
    expect(find.text(t.calibration.modes.projectorOff), findsOneWidget);
    expect(find.text(t.calibration.checklist.projectorOffItem), findsNWidgets(5));
  });

  testWidgets('the OK that turns the last item green moves the focus to Continue', (tester) async {
    final state = await pump(tester);
    for (final item in CalibrationChecklistItem.values) {
      if (item != CalibrationChecklistItem.hdr && state.canTick(item)) await tap(tester, item);
    }
    await tap(tester, CalibrationChecklistItem.hdr);
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus;
    expect(focus?.debugLabel, 'calibration-checklist-continue');
  });

  test('loose matching of Home Assistant\'s values', () {
    expect(ChecklistChecks.colourTempOk('D65'), isTrue);
    expect(ChecklistChecks.colourTempOk('d65'), isTrue);
    expect(ChecklistChecks.colourTempOk('Warm 1'), isFalse);
    expect(ChecklistChecks.colourSpaceOk('bt.2020', CalibrationPrimaries.bt2020), isTrue);
    expect(ChecklistChecks.colourSpaceOk('BT2020', CalibrationPrimaries.bt2020), isTrue);
    expect(ChecklistChecks.colourSpaceOk('bt709', CalibrationPrimaries.bt2020), isFalse);
    expect(ChecklistChecks.colourSpaceOk('Rec.709', CalibrationPrimaries.bt709), isTrue);
    expect(ChecklistChecks.gammaOk('2.4', '2.4'), isTrue);
    expect(ChecklistChecks.gammaOk('Gamma 2.40', '2.4'), isTrue);
    expect(ChecklistChecks.gammaOk('2_2', '2.2'), isTrue);
    expect(ChecklistChecks.gammaOk('2.2', '2.4'), isFalse);
    expect(ChecklistChecks.enhancersOn({'contrastEnhancer': 'High', 'motionflow': 'Off', 'newThing': 'on'}), [
      'Contrast Enhancer (High)',
      'newThing (on)',
    ]);
  });
}
