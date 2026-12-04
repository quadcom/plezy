import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/old_school/old_school_controller.dart';
import 'package:plezy/screens/old_school/old_school_guide_view.dart';
import 'package:plezy/screens/old_school/old_school_layout.dart';
import 'package:plezy/theme/mono_theme.dart';

import '../../test_helpers/backend_client_fixtures.dart';

// local/plans/tv-focus-traps.md 3a: a reminder notice's Switch lets go of
// focus; when the tune fails or finds nothing on, the guide takes it back.
void main() {
  setUp(() => LocaleSettings.setLocaleSync(AppLocale.en));

  testWidgets('focus that falls to nothing comes back to the guide, a real holder keeps it', (tester) async {
    final controller = OldSchoolController(testJellyfinClient());
    addTearDown(controller.dispose);
    final guideFocus = FocusNode(debugLabel: 'test_guide');
    addTearDown(guideFocus.dispose);
    final other = FocusNode(debugLabel: 'test_other');
    addTearDown(other.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: monoTheme(dark: true),
        home: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: OldSchoolGuideView(
                  controller: controller,
                  layout: OldSchoolLayout.of(const Size(800, 600)),
                  videoActive: false,
                  onTune: (_) {},
                  onEnlarge: () {},
                  onExit: () {},
                  focusNode: guideFocus,
                ),
              ),
              Focus(focusNode: other, child: const SizedBox(width: 10, height: 10)),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(guideFocus.hasFocus, isTrue);

    // Something real taking focus keeps it.
    other.requestFocus();
    await tester.pump();
    await tester.pump();
    expect(other.hasFocus, isTrue);
    expect(guideFocus.hasFocus, isFalse);

    // Focus falls to the scope (as the notice's unfocus): the guide takes it.
    other.unfocus();
    await tester.pump();
    await tester.pump();
    expect(guideFocus.hasFocus, isTrue);

    await tester.pumpWidget(const SizedBox());
  });
}
