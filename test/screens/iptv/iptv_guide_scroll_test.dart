import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/screens/iptv/iptv_controller.dart';
import 'package:plezy/screens/iptv/iptv_guide_view.dart';
import 'package:plezy/screens/iptv/iptv_layout.dart';
import 'package:plezy/theme/mono_theme.dart';

import '../../test_helpers/backend_client_fixtures.dart';
import '../../test_helpers/http_fixtures.dart';

/// A dead channel (and the next tune after one) used to swap the guide's
/// cut-out wrapper in and out, which rebuilt the guide and threw the channel
/// list back to the top (Adrian, 2026-12-21; local/plans/iptv-guide-scroll.md).
void main() {
  testWidgets('the channel list keeps its place when the corner window dies and comes back', (tester) async {
    LocaleSettings.setLocaleSync(AppLocale.en);
    await initializeDateFormatting('en');
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final now = DateTime.now().toUtc().toIso8601String();
    final client = testJellyfinClient(
      handler: (request) async {
        if (request.url.path.endsWith('/Channels')) {
          return jsonResponse({
            'ServerTime': now,
            'Channels': [
              for (var i = 1; i <= 60; i++) {'Id': 'c$i', 'Number': i, 'Name': 'Channel $i'},
            ],
          });
        }
        if (request.url.path.endsWith('/Guide')) {
          return jsonResponse({'ServerTime': now, 'Channels': <Object>[]});
        }
        return http.Response('', 404);
      },
    );
    final controller = IptvController(client, libraryId: 'lib');
    addTearDown(() {
      controller.dispose();
      client.close();
    });
    await tester.runAsync(controller.load);
    expect(controller.hasLoaded, isTrue);

    final windowAlive = ValueNotifier(true);
    addTearDown(windowAlive.dispose);
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: monoTheme(dark: true),
          home: Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: windowAlive,
              builder: (context, alive, _) => IptvGuideView(
                controller: controller,
                layout: IptvLayout.of(const Size(1280, 720)),
                videoActive: alive,
                windowMessage: alive ? null : 'Channel not working',
                onTune: (_) {},
                onEnlarge: () {},
                onExit: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // The channel rows are the vertical list that can scroll.
    final rows = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .where((s) => s.position.axis == Axis.vertical && s.position.maxScrollExtent > 0)
        .single;
    final scroll = rows.position;
    scroll.jumpTo(scroll.maxScrollExtent / 2);
    await tester.pump();
    final offset = scroll.pixels;
    expect(offset, greaterThan(0));

    windowAlive.value = false; // the tuned channel turned out dead
    await tester.pump();
    expect(_rowsOffset(tester), offset);

    windowAlive.value = true; // another channel tuned
    await tester.pump();
    expect(_rowsOffset(tester), offset);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}

double _rowsOffset(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable))
    .where((s) => s.position.axis == Axis.vertical && s.position.maxScrollExtent > 0)
    .single
    .position
    .pixels;
