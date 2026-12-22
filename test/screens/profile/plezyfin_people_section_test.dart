import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/connection/connection.dart';
import 'package:plezy/focus/focusable_wrapper.dart';
import 'package:plezy/focus/input_mode_tracker.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/models/plezyfin_person.dart';
import 'package:plezy/screens/profile/pin_entry_dialog.dart';
import 'package:plezy/screens/profile/plezyfin_people_section.dart';
import 'package:plezy/screens/profile/plezyfin_pin_section.dart';
import 'package:plezy/theme/mono_theme.dart';
import 'package:plezy/utils/platform_detector.dart';

import '../../test_helpers/prefs.dart';

// local/plans/plezyfin-pick-pin.md (PLAN_PFN_95). A fake backend only: nothing here talks to a server.
class _FakeBackend implements PlezyFinPeopleBackend {
  _FakeBackend(this.people);

  List<PlezyFinPickPerson> people;
  final calls = <String>[];

  /// Answers for successive switch calls: a result, or an exception to throw.
  final switchAnswers = <Object>[];
  Object? pinAnswer;

  @override
  Future<List<PlezyFinPickPerson>> fetchPeople() async {
    calls.add('people');
    return people;
  }

  @override
  Future<PlezyFinSwitchResult> switchPerson(String userId, {String? pin}) async {
    calls.add('switch $userId ${pin ?? '-'}');
    final answer = switchAnswers.isEmpty
        ? PlezyFinSwitchResult(accessToken: 'token-$userId', userId: userId, userName: userId)
        : switchAnswers.removeAt(0);
    if (answer is Exception) throw answer;
    return answer as PlezyFinSwitchResult;
  }

  @override
  Future<void> setMyPin({String? currentPin, required String newPin}) async {
    calls.add('set ${currentPin ?? '-'} $newPin');
    if (pinAnswer case final Exception e) throw e;
  }

  @override
  Future<void> removeMyPin({required String currentPin}) async {
    calls.add('remove $currentPin');
  }

  @override
  String? imageUrl(PlezyFinPickPerson person) => null;
}

final _from = JellyfinConnection(
  id: 'machine/adrian',
  baseUrl: 'https://plezyfin.local',
  serverName: 'PlezyFin',
  serverMachineId: 'machine',
  userId: 'adrian',
  userName: 'Adrian',
  accessToken: 'token-adrian',
  deviceId: 'device',
  createdAt: DateTime(2026),
);

const _adrian = PlezyFinPickPerson(id: 'adrian', name: 'Adrian', isAdministrator: true, hasPin: true, isCurrent: true);
const _guest = PlezyFinPickPerson(id: 'guest', name: 'Guest');
const _kid = PlezyFinPickPerson(id: 'kid', name: 'Kid', hasPin: true);

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    InputModeTracker(
      child: TranslationProvider(
        child: MaterialApp(
          theme: monoTheme(dark: true),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Answers the "Switch to `name`?" question every switch now asks first.
Future<void> _confirmSwitch(WidgetTester tester, String name) async {
  expect(find.text(t.plezyfinPeople.confirmSwitchTitle(name: name)), findsOneWidget);
  await tester.tap(find.text(t.plezyfinPeople.confirmSwitchAction));
  await tester.pumpAndSettle();
}

Future<void> _enterPin(WidgetTester tester, String pin) async {
  await tester.enterText(find.byType(TextField), pin);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    resetSharedPreferencesForTest();
    LocaleSettings.setLocaleSync(AppLocale.en);
    TvDetectionService.debugSetTvOverride(false);
  });

  tearDown(() => TvDetectionService.debugSetTvOverride(null));

  Widget section(_FakeBackend backend, {List<PlezyFinSwitchResult>? applied, VoidCallback? onSwitched}) =>
      PlezyFinPeopleSection(
        enabled: true,
        onBusyChanged: (_) {},
        onSwitched: onSwitched ?? () {},
        backend: backend,
        from: _from,
        applySwitch: (from, result) async {
          applied?.add(result);
          return true;
        },
      );

  testWidgets('a single-user server shows nothing (today\'s picker)', (tester) async {
    await _pump(tester, section(_FakeBackend([_adrian])));
    expect(find.text('Adrian'), findsNothing);
    expect(find.text(t.plezyfinPeople.title(server: 'PlezyFin')), findsNothing);
  });

  testWidgets('a person without a PIN opens with a tap and the new token is applied', (tester) async {
    final backend = _FakeBackend([_adrian, _guest]);
    final applied = <PlezyFinSwitchResult>[];
    var switched = 0;
    await _pump(tester, section(backend, applied: applied, onSwitched: () => switched++));

    expect(find.text(t.plezyfinPeople.title(server: 'PlezyFin')), findsOneWidget);
    await tester.tap(find.text('Guest'));
    await tester.pumpAndSettle();
    expect(backend.calls.where((c) => c.startsWith('switch')), isEmpty, reason: 'never one tap');
    await _confirmSwitch(tester, 'Guest');

    expect(find.byType(PinEntryDialog), findsNothing);
    expect(backend.calls, contains('switch guest -'));
    expect(applied.single.accessToken, 'token-guest');
    expect(switched, 1);
  });

  testWidgets('the current person cannot be picked again', (tester) async {
    final backend = _FakeBackend([_adrian, _guest]);
    await _pump(tester, section(backend));
    await tester.tap(find.text('Adrian'));
    await tester.pumpAndSettle();
    expect(backend.calls.where((c) => c.startsWith('switch')), isEmpty);
  });

  testWidgets("a wrong PIN keeps the pad open with the server's sentence", (tester) async {
    final backend = _FakeBackend([_adrian, _kid])
      ..switchAnswers.add(const PlezyFinPeopleException('Wrong PIN. 4 tries left.', statusCode: 401));
    final applied = <PlezyFinSwitchResult>[];
    await _pump(tester, section(backend, applied: applied));

    await tester.tap(find.text('Kid'));
    await tester.pumpAndSettle();
    await _confirmSwitch(tester, 'Kid');
    expect(find.byType(PinEntryDialog), findsOneWidget);
    await _enterPin(tester, '0000');

    expect(find.byType(PinEntryDialog), findsOneWidget);
    expect(find.text('Wrong PIN. 4 tries left.'), findsOneWidget);
    await _enterPin(tester, '1234');

    expect(find.byType(PinEntryDialog), findsNothing);
    expect(backend.calls.where((c) => c.startsWith('switch')), ['switch kid 0000', 'switch kid 1234']);
    expect(applied.single.userId, 'kid');
  });

  testWidgets('a lock shows its message and nothing is switched', (tester) async {
    final backend = _FakeBackend([
      _adrian,
      PlezyFinPickPerson(
        id: 'kid',
        name: 'Kid',
        hasPin: true,
        isLocked: true,
        lockedUntil: DateTime.now().add(const Duration(minutes: 10)),
      ),
    ]);
    await _pump(tester, section(backend));
    expect(find.textContaining('Locked until'), findsOneWidget);

    await tester.tap(find.text('Kid'));
    await tester.pumpAndSettle();
    expect(find.byType(PinEntryDialog), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(backend.calls.where((c) => c.startsWith('switch')), isEmpty);
  });

  testWidgets('an admin with no PIN (403) shows the refusal and keeps the device as it was', (tester) async {
    const admin = PlezyFinPickPerson(id: 'boss', name: 'Boss', isAdministrator: true);
    final backend = _FakeBackend([_guest.copyWithCurrent(), admin])
      ..switchAnswers.add(const PlezyFinPeopleException(null, statusCode: 403));
    final applied = <PlezyFinSwitchResult>[];
    await _pump(tester, section(backend, applied: applied));

    await tester.tap(find.text('Boss'));
    await tester.pumpAndSettle();
    await _confirmSwitch(tester, 'Boss');
    expect(find.text(t.plezyfinPeople.adminNeedsPin), findsOneWidget);
    expect(applied, isEmpty);
  });

  testWidgets('D-pad moves between people and OK picks one', (tester) async {
    final backend = _FakeBackend([_adrian, _guest, _kid]);
    final applied = <PlezyFinSwitchResult>[];
    await _pump(tester, section(backend, applied: applied));

    FocusNode node(String id) =>
        tester.widget<FocusableWrapper>(find.byKey(ValueKey('plezyfin-person-$id'))).focusNode!;
    node('guest').requestFocus();
    await tester.pump();
    expect(node('guest').hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(node('kid').hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(node('guest').hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await _confirmSwitch(tester, 'Guest');
    expect(applied.single.userId, 'guest');
  });

  testWidgets('Cancel on the question switches nothing', (tester) async {
    final backend = _FakeBackend([_adrian, _guest]);
    final applied = <PlezyFinSwitchResult>[];
    await _pump(tester, section(backend, applied: applied));

    await tester.tap(find.text('Guest'));
    await tester.pumpAndSettle();
    expect(find.text(t.plezyfinPeople.confirmSwitchTitle(name: 'Guest')), findsOneWidget);
    await tester.tap(find.text(t.common.cancel));
    await tester.pumpAndSettle();

    expect(backend.calls.where((c) => c.startsWith('switch')), isEmpty);
    expect(applied, isEmpty);
  });

  testWidgets('an administrator without a PIN must set one before switching away', (tester) async {
    const adminNoPin = PlezyFinPickPerson(id: 'adrian', name: 'Adrian', isAdministrator: true, isCurrent: true);
    final backend = _FakeBackend([adminNoPin, _guest]);
    final applied = <PlezyFinSwitchResult>[];
    await _pump(tester, section(backend, applied: applied));

    await tester.tap(find.text('Guest'));
    await tester.pumpAndSettle();
    expect(find.text(t.plezyfinPeople.setPinFirstTitle), findsOneWidget);
    expect(find.text(t.plezyfinPeople.confirmSwitchTitle(name: 'Guest')), findsNothing);
    await tester.tap(find.text(t.common.cancel));
    await tester.pumpAndSettle();
    expect(backend.calls.where((c) => c.startsWith('switch')), isEmpty);
    expect(applied, isEmpty);

    // "Set PIN" opens the PIN row on its own page; still no switch.
    await tester.tap(find.text('Guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.plezyfinPeople.setPinAction));
    await tester.pumpAndSettle();
    expect(find.byType(PlezyFinPinPage), findsOneWidget);
    expect(backend.calls.where((c) => c.startsWith('switch')), isEmpty);
  });

  group('PlezyFin PIN row', () {
    testWidgets('an administrator can change but not remove their PIN', (tester) async {
      await _pump(tester, PlezyFinPinSection(backend: _FakeBackend([_adrian, _guest])));
      expect(find.text(t.plezyfinPeople.pinSectionTitle), findsOneWidget);
      expect(find.text(t.profiles.changePin), findsOneWidget);
      expect(find.text(t.profiles.removePin), findsNothing);
    });

    testWidgets('a person without a PIN sets one (entered twice)', (tester) async {
      final backend = _FakeBackend([_adrian.copyWithCurrent(current: false), _guest.copyWithCurrent()]);
      await _pump(tester, PlezyFinPinSection(backend: backend));

      await tester.tap(find.text(t.profiles.setPin));
      await tester.pumpAndSettle();
      await _enterPin(tester, '2468');
      await _enterPin(tester, '2468');

      expect(backend.calls, contains('set - 2468'));
      expect(find.text(t.plezyfinPeople.pinSaved), findsOneWidget);
    });

    testWidgets('a non-admin removes their PIN with the current one', (tester) async {
      final backend = _FakeBackend([_adrian.copyWithCurrent(current: false), _kid.copyWithCurrent()]);
      await _pump(tester, PlezyFinPinSection(backend: backend));

      await tester.tap(find.text(t.profiles.removePin));
      await tester.pumpAndSettle();
      await _enterPin(tester, '1357');

      expect(backend.calls, contains('remove 1357'));
    });

    testWidgets('hidden on a single-user server', (tester) async {
      await _pump(tester, PlezyFinPinSection(backend: _FakeBackend([_adrian])));
      expect(find.text(t.plezyfinPeople.pinSectionTitle), findsNothing);
    });
  });
}

extension on PlezyFinPickPerson {
  PlezyFinPickPerson copyWithCurrent({bool current = true}) => PlezyFinPickPerson(
    id: id,
    name: name,
    primaryImageTag: primaryImageTag,
    hasPin: hasPin,
    isLocked: isLocked,
    lockedUntil: lockedUntil,
    isAdministrator: isAdministrator,
    isCurrent: current,
  );
}
