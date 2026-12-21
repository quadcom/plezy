import 'dart:async';
import 'dart:collection';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/connection/connection_registry.dart';
import 'package:plezy/database/app_database.dart';
import 'package:plezy/focus/input_mode_tracker.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/profiles/profile.dart';
import 'package:plezy/profiles/profile_connection.dart';
import 'package:plezy/profiles/profile_connection_registry.dart';
import 'package:plezy/profiles/profile_registry.dart';
import 'package:plezy/screens/profile/borrow_connection_screen.dart';
import 'package:plezy/theme/mono_theme.dart';
import 'package:provider/provider.dart';

import '../../test_helpers/prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    resetSharedPreferencesForTest();
    LocaleSettings.setLocaleSync(AppLocale.en);
  });

  testWidgets('load failure has retry and remains distinct from successful empty state', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final connections = ConnectionRegistry(db);
    final profileConnections = _ControlledProfileConnectionRegistry(db);
    final profiles = ProfileRegistry(db);
    addTearDown(db.close);

    final target = Profile.local(id: 'target', displayName: 'Target', createdAt: DateTime(2026));

    await tester.pumpWidget(
      TranslationProvider(
        child: MultiProvider(
          providers: [
            Provider<ProfileConnectionRegistry>.value(value: profileConnections),
            Provider<ConnectionRegistry>.value(value: connections),
            Provider<ProfileRegistry>.value(value: profiles),
          ],
          child: InputModeTracker(
            child: MaterialApp(
              theme: monoTheme(dark: true),
              home: BorrowConnectionScreen(targetProfile: target),
            ),
          ),
        ),
      ),
    );

    expect(profileConnections.loads, hasLength(1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    profileConnections.loads.first.completeError(StateError('load failed'));
    await tester.pumpAndSettle();

    expect(find.text(t.profiles.borrowLoadFailed), findsOneWidget);
    expect(find.text(t.common.retry), findsOneWidget);
    expect(find.text(t.profiles.borrowEmpty), findsNothing);

    await tester.tap(find.text(t.common.retry));
    await tester.pump();

    expect(profileConnections.loads, hasLength(2));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(t.profiles.borrowLoadFailed), findsNothing);

    profileConnections.loads.last.complete(const []);
    await tester.pumpAndSettle();

    expect(find.text(t.profiles.borrowEmpty), findsOneWidget);
    expect(find.text(t.profiles.borrowLoadFailed), findsNothing);
  });
}

class _ControlledProfileConnectionRegistry extends ProfileConnectionRegistry {
  _ControlledProfileConnectionRegistry(super.db);

  /// The picker's first read: gating it holds the whole candidate load, so
  /// the test can fail or finish each attempt on demand.
  final Queue<Completer<List<ProfileConnection>>> loads = Queue();

  @override
  Future<List<ProfileConnection>> listAll() {
    final completer = Completer<List<ProfileConnection>>();
    loads.add(completer);
    return completer.future;
  }
}
