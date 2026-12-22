import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/auth_screen.dart';
import 'package:plezy/utils/dev_login.dart';

import '../test_helpers/prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(resetSharedPreferencesForTest);

  testWidgets('AuthScreen shows an initial error message with the PlezyFin action', (tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: const MaterialApp(
          home: AuthScreen(initialErrorMessage: 'Something went wrong', initializeServices: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text(t.auth.connectToMediaBrowser(product: 'PlezyFin')), findsOneWidget);
  });

  testWidgets('fresh AuthScreen offers PlezyFin only', (tester) async {
    await tester.pumpWidget(TranslationProvider(child: const MaterialApp(home: AuthScreen(initializeServices: false))));
    await tester.pump();

    expect(find.text(t.auth.connectToMediaBrowser(product: 'PlezyFin')), findsOneWidget);
    expect(find.text(t.auth.connectToMediaBrowser(product: 'Emby')), findsNothing);
  });

  // local/plans/dev-login.md: the dev button exists only in a dev-login test build. A normal run checks it is
  // absent; `flutter test --dart-define=PLEZY_DEV_LOGIN_PW=x` checks it shows.
  testWidgets('Dev sign-in shows only in a dev-login build', (tester) async {
    await tester.pumpWidget(TranslationProvider(child: const MaterialApp(home: AuthScreen(initializeServices: false))));
    await tester.pump();

    expect(find.text('Dev sign-in ($devLoginUsername)'), isDevLoginBuild ? findsOneWidget : findsNothing);
    expect(devBuildLabel.contains(devLoginBuildMarker), isDevLoginBuild);
  });
}
