import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/calibration/calibration_checklist.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_remote.dart';
import 'package:plezy/services/projector/projector_link.dart';

/// The projector's on-time from Home Assistant (ha-plezy PLAN_PLZ_04) ticks the
/// warm-up item by itself.
void main() {
  test('projector state reads poweredOnAt and the hours, and says how long it has been on', () {
    final s = ProjectorState.fromJson({
      'pictureMode': 'Bright Cinema',
      'connected': true,
      'poweredOnAt': '2026-12-26T16:43:40Z',
      'lightSourceHours': 1375,
      'operatingHours': 1381,
    })!;
    expect(s.poweredOnAt, DateTime.utc(2026, 12, 26, 16, 43, 40));
    expect(s.lightSourceHours, 1375);
    expect(s.operatingHours, 1381);
    expect(s.onFor(DateTime.utc(2026, 12, 26, 17, 13, 40)), const Duration(minutes: 30));
    expect(ProjectorState.fromJson({'connected': false, 'poweredOnAt': null})!.onFor(DateTime.now()), isNull);
    expect(
      ProjectorState.fromJson({'pictureMode': 'X'})!.poweredOnAt,
      isNull,
      reason: 'older Home Assistant: no field',
    );
  });

  Future<CalibrationChecklistState> pump(WidgetTester tester, Duration? onFor) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalibrationChecklist(
            meterStatus: 'i1',
            meterFound: true,
            checkingMeter: false,
            onCheckMeter: () {},
            primaries: CalibrationPrimaries.bt2020,
            gamma: CalibrationGamma.gamma24,
            hdrOutput: false,
            doneBefore: false,
            onContinue: () {},
            onCancel: () {},
            projectorStatus: ValueNotifier(const CalibrationProjectorStatus(CalibrationProjectorKind.waiting)),
            projectorOnFor: onFor,
          ),
        ),
      ),
    );
    return tester.state<CalibrationChecklistState>(find.byType(CalibrationChecklist));
  }

  testWidgets('on for 30 minutes or more ticks the warm-up item; less does not', (tester) async {
    var state = await pump(tester, const Duration(minutes: 245));
    expect(state.ticked, contains(CalibrationChecklistItem.warm));
    expect(find.text(t.calibration.checklist.projectorOnFor(minutes: 245)), findsOneWidget);
    state = await pump(tester, const Duration(minutes: 10));
    expect(state.ticked, isNot(contains(CalibrationChecklistItem.warm)));
    state = await pump(tester, null);
    expect(state.ticked, isNot(contains(CalibrationChecklistItem.warm)), reason: 'unknown leaves it to OK');
  });
}
