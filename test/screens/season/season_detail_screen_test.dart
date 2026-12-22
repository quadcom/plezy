import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:plezy/focus/input_mode_tracker.dart';
import 'package:plezy/focus/page_back_scope.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/media/ids.dart';
import 'package:plezy/media/library_query.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/media/media_server_client.dart';
import 'package:plezy/providers/multi_server_provider.dart';
import 'package:plezy/screens/media_detail_screen.dart';
import 'package:plezy/screens/season/season_detail_screen.dart';
import 'package:plezy/screens/season/season_poster_row.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/theme/mono_theme.dart';
import 'package:plezy/utils/media_server_http_client.dart';
import 'package:plezy/utils/platform_detector.dart';
import 'package:plezy/widgets/app_bar_back_button.dart';
import 'package:provider/provider.dart';

import '../../test_helpers/multi_server_fixtures.dart';
import '../../test_helpers/prefs.dart';

const _serverId = 'srv-season';

const _show = MediaItem.jellyfin(
  id: 'show',
  kind: MediaKind.show,
  title: 'The Expanse',
  summary: 'A show about space.',
  year: 2015,
  contentRating: 'TV-14',
  serverId: _serverId,
);

MediaItem _season(int n) => MediaItem.jellyfin(
  id: 's$n',
  kind: MediaKind.season,
  title: 'Season $n',
  index: n,
  parentId: 'show',
  parentTitle: 'The Expanse',
  summary: 'Season $n summary.',
  serverId: _serverId,
);

MediaItem _episode(int season, int n, {int? viewCount}) => MediaItem.jellyfin(
  id: 'e$season-$n',
  kind: MediaKind.episode,
  title: 'Episode title $season-$n',
  summary: 'What happens in $season-$n.',
  index: n,
  parentIndex: season,
  parentId: 's$season',
  grandparentId: 'show',
  durationMs: 2700000,
  viewCount: viewCount,
  serverId: _serverId,
);

/// A not-yet-aired placeholder, as PlezyFin lists it from Sonarr.
MediaItem _upcoming(int season, int n, {String? title, String? summary}) => MediaItem.jellyfin(
  id: 'u$season-$n',
  kind: MediaKind.episode,
  title: title,
  summary: summary,
  index: n,
  parentIndex: season,
  parentId: 's$season',
  grandparentId: 'show',
  originallyAvailableAt: '2026-10-23',
  serverId: _serverId,
  raw: const {
    'LocationType': 'Virtual',
    'ProviderIds': {'Sonarr': '1'},
  },
);

/// A virtual episode that is not one of Sonarr's upcoming ones (a missing one).
MediaItem _missing(int season, int n) => MediaItem.jellyfin(
  id: 'm$season-$n',
  kind: MediaKind.episode,
  title: 'Missing $season-$n',
  index: n,
  parentIndex: season,
  parentId: 's$season',
  grandparentId: 'show',
  serverId: _serverId,
  raw: const {'LocationType': 'Virtual'},
);

class _ShowClient implements MediaServerClient {
  _ShowClient({required this.seasons, required this.episodes, this.onDeck, this.extras = const {}});

  final List<MediaItem> seasons;
  final Map<String, List<MediaItem>> episodes;
  final MediaItem? onDeck;
  final Map<String, List<MediaItem>> extras;

  @override
  final ServerId serverId = ServerId(_serverId);
  @override
  final String serverName = 'Server';

  @override
  Future<({MediaItem? item, MediaItem? onDeckEpisode})> fetchItemWithOnDeck(
    String id, {
    void Function(MediaItem item)? onItemReady,
  }) async {
    if (id == _show.id) return (item: _show, onDeckEpisode: onDeck);
    return (item: seasons.firstWhere((s) => s.id == id), onDeckEpisode: null);
  }

  @override
  Future<List<MediaItem>> fetchChildren(String parentId) async => seasons;

  @override
  Future<LibraryPage<MediaItem>> fetchChildrenPage(
    String parentId, {
    int? start,
    int? size,
    AbortController? abort,
  }) async {
    final all = episodes[parentId] ?? const <MediaItem>[];
    return LibraryPage(items: all, totalCount: all.length);
  }

  @override
  Future<LibraryPage<MediaItem>> fetchPlayableDescendantsPage(
    String parentId, {
    int? start,
    int? size,
    AbortController? abort,
  }) async {
    final all = [for (final list in episodes.values) ...list];
    return LibraryPage(items: all, totalCount: all.length);
  }

  @override
  Future<List<MediaItem>> fetchExtras(String id) async => extras[id] ?? const [];

  @override
  void close() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    LocaleSettings.setLocaleSync(AppLocale.en);
    await initializeDateFormatting('en');
  });

  // The Trailers & Extras row reads app settings.
  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
  });

  final seasons = [_season(1), _season(2)];
  final episodes = {
    's1': [_episode(1, 1, viewCount: 1), _episode(1, 2, viewCount: 1)],
    's2': [_episode(2, 1, viewCount: 1), _episode(2, 2), _episode(2, 3)],
  };

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    MediaItem? onDeck,
    Map<String, List<MediaItem>> extras = const {},
    Map<String, List<MediaItem>>? episodeMap,
    List<MediaItem>? seasonList,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final servers = testMultiServer(
      clients: [
        _ShowClient(seasons: seasonList ?? seasons, episodes: episodeMap ?? episodes, onDeck: onDeck, extras: extras),
      ],
    );
    await tester.pumpWidget(
      ChangeNotifierProvider<MultiServerProvider>.value(
        value: servers.provider,
        child: TranslationProvider(
          child: MaterialApp(theme: monoTheme(dark: true), home: home),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('opens on the season of the next episode, with its episodes in a row', (tester) async {
    await pump(tester, const SeasonDetailScreen(metadata: _show), onDeck: _episode(2, 2));

    expect(find.text('THE EXPANSE'), findsOneWidget);
    expect(find.text('Season 2'), findsOneWidget);
    expect(find.text('1 of 3 episodes watched'), findsOneWidget);
    expect(find.text('Resume: Episode 2 – Episode title 2-2'), findsOneWidget);
    expect(find.text('Season 2 summary.'), findsOneWidget);

    final titles = tester.widgetList<Text>(find.textContaining(RegExp(r'^Episode title 2-\d$')));
    expect(titles.map((t) => t.data), ['Episode title 2-1', 'Episode title 2-2', 'Episode title 2-3']);

    // The next episode is selected; only its description shows.
    expect(find.textContaining('Episode 2: Episode title 2-2'), findsOneWidget);
    expect(find.text('What happens in 2-2.'), findsOneWidget);
    expect(find.text('What happens in 2-3.'), findsNothing);

    // A tap picks another episode; its description replaces the other.
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(find.text('What happens in 2-3.'), findsOneWidget);
    expect(find.text('What happens in 2-2.'), findsNothing);
  });

  testWidgets('Down from Resume reaches an episode far along the row (Greatroom TV, 2026-11-08)', (tester) async {
    await pump(
      tester,
      const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
      onDeck: _episode(2, 12),
      episodeMap: {
        ...episodes,
        's2': [for (var n = 1; n <= 12; n++) _episode(2, n, viewCount: n < 12 ? 1 : null)],
      },
    );
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Season:Primary');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Season:Episode12');
  });

  group('upcoming episodes (local/plans/upcoming-episodes.md)', () {
    testWidgets('show greyed with their air date, and are not counted', (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
        episodeMap: {
          ...episodes,
          's2': [...episodes['s2']!, _upcoming(2, 4, title: 'How to Build the Box'), _missing(2, 5)],
        },
      );

      expect(find.text('UPCOMING'), findsOneWidget);
      expect(find.text('AIRS FRI'), findsOneWidget);
      expect(find.text('23 Oct'), findsOneWidget);
      expect(find.text('Airs Fri 23 Oct'), findsOneWidget);
      expect(find.text('How to Build the Box'), findsOneWidget);
      // Other virtual episodes stay off the page.
      expect(find.text('Missing 2-5'), findsNothing);
      // The header counts the three aired episodes only.
      expect(find.textContaining('·  3 episodes  ·'), findsOneWidget);
      expect(find.text('1 of 3 episodes watched'), findsOneWidget);

      // Picking it shows its air date and "No details yet", and a second tap
      // plays nothing: the page stays.
      await tester.tap(find.text('4'));
      await tester.pump();
      expect(find.textContaining('Episode 4: How to Build the Box'), findsOneWidget);
      expect(find.textContaining('Airs Friday 23 October'), findsOneWidget);
      expect(find.text('No details yet'), findsOneWidget);
      await tester.tap(find.text('4'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(SeasonDetailScreen), findsOneWidget);
      expect(find.text('No details yet'), findsOneWidget);
    });

    testWidgets('a season the server lists for upcoming episodes only says so', (tester) async {
      const upcomingSeason = MediaItem.jellyfin(
        id: 's3',
        kind: MediaKind.season,
        title: 'Season 3',
        index: 3,
        parentId: 'show',
        parentTitle: 'The Expanse',
        serverId: _serverId,
        raw: {
          'LocationType': 'Virtual',
          'ProviderIds': {'Sonarr': 'season'},
        },
      );
      await pump(
        tester,
        const SeasonDetailScreen(metadata: upcomingSeason),
        seasonList: [...seasons, upcomingSeason],
        episodeMap: {
          ...episodes,
          's3': [_upcoming(3, 1, title: 'Premiere')],
        },
      );

      expect(find.text('Season 3'), findsOneWidget);
      expect(find.textContaining('Upcoming'), findsOneWidget);
      expect(find.textContaining('0 episodes'), findsNothing);
      expect(find.text('Premiere'), findsOneWidget);
      expect(find.text('Play'), findsNothing);
    });

    testWidgets('a season of upcoming episodes only has nothing to play', (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
        episodeMap: {
          ...episodes,
          's2': [_upcoming(2, 1), _upcoming(2, 2)],
        },
      );

      expect(find.text('UPCOMING'), findsNWidgets(2));
      expect(find.text('TBA'), findsNWidgets(2));
      expect(find.text('Play'), findsNothing);
    });
  });

  testWidgets('opens the season it was asked for, at the episode it was asked for', (tester) async {
    await pump(tester, const SeasonDetailScreen(metadata: _show, initialSeasonId: 's1', initialEpisodeId: 'e1-2'));

    expect(find.text('Season 1'), findsOneWidget);
    expect(find.text('What happens in 1-2.'), findsOneWidget);
  });

  testWidgets('a flattened show puts every episode in one row, badged by season', (tester) async {
    await pump(tester, const SeasonDetailScreen(metadata: _show, wholeShow: true));

    expect(find.text('The Expanse'), findsOneWidget);
    expect(find.textContaining('2015  ·  TV-14  ·  5 episodes  ·  '), findsOneWidget);
    expect(find.text('3 of 5 episodes watched'), findsOneWidget);
    expect(find.text('S1 · E1'), findsOneWidget);
    expect(find.text('S2 · E3'), findsOneWidget);
  });

  testWidgets('a season opens on its own page', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(mediaDetailRoute(metadata: _season(1))),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(SeasonDetailScreen), findsOneWidget);
    expect(find.text('Season 1'), findsOneWidget);
  });

  group('season trailers (PLAN_PMB_56)', () {
    MediaItem trailer(String id, String title) => MediaItem.jellyfin(
      id: id,
      kind: MediaKind.clip,
      title: title,
      serverId: _serverId,
      raw: const {'ExtraType': 'Trailer'},
    );

    testWidgets("a season with its own trailer offers it", (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
        extras: {
          's2': [trailer('own2', 'The Expanse S02')],
        },
      );
      expect(find.text('Watch trailer'), findsOneWidget);
    });

    testWidgets("a season without one uses the show's trailer named for it", (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's1'),
        extras: {
          'show': [trailer('t1', 'The Expanse S01'), trailer('t2', 'The Expanse S02')],
        },
      );
      expect(find.text('Watch trailer'), findsOneWidget);
    });

    testWidgets("with nothing else, a season plays the show copy as the show's trailer", (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's1'),
        extras: {
          'show': [trailer('t2', 'The Expanse S02')],
          's2': [trailer('own2', 'The Expanse S02')],
        },
      );
      expect(find.text('Watch trailer'), findsNothing);
      expect(find.text('Show trailer'), findsOneWidget);
    });

    testWidgets("a season without one plays the show's trailer (Adrian, 2026-11-07)", (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
        extras: {
          'show': [trailer('t1', 'The Expanse S01'), trailer('plain', 'The Expanse -')],
        },
      );
      expect(find.text('Show trailer'), findsOneWidget);
      expect(find.text('Watch trailer'), findsNothing);
    });

    // Adrian, 2026-12-19: an untagged show trailer is season 1's own.
    testWidgets("season 1 plays the untagged show trailer as its own", (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's1'),
        extras: {
          'show': [trailer('t2', 'The Expanse S02'), trailer('plain', 'The Expanse -')],
        },
      );
      expect(find.text('Watch trailer'), findsOneWidget);
      expect(find.text('Show trailer'), findsNothing);
    });

    testWidgets('the season page lists trailers and extras under the episodes', (tester) async {
      await pump(
        tester,
        const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
        extras: {
          's2': [trailer('own2', 'The Expanse S02')],
          'show': [trailer('plain', 'The Expanse -')],
        },
      );
      expect(find.text('Trailers & Extras'), findsOneWidget);
    });

    testWidgets('no row when there are no extras', (tester) async {
      await pump(tester, const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'));
      expect(find.text('Trailers & Extras'), findsNothing);
    });
  });

  group('Go to show (local/plans/season-page-show-link.md)', () {
    testWidgets('a season of a show with several seasons offers it', (tester) async {
      await pump(tester, const SeasonDetailScreen(metadata: _show, initialSeasonId: 's1', initialEpisodeId: 'e1-2'));
      expect(find.text('Go to show'), findsOneWidget);
    });

    testWidgets('also for a show with one season, which has its own show page now', (tester) async {
      // local/plans/one-season-show-page.md
      await pump(tester, const SeasonDetailScreen(metadata: _show), seasonList: [_season(1)]);
      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('Go to show'), findsOneWidget);
    });

    testWidgets('not for a show laid out in one row', (tester) async {
      await pump(tester, const SeasonDetailScreen(metadata: _show, wholeShow: true));
      expect(find.text('S1 · E1'), findsOneWidget);
      expect(find.text('Go to show'), findsNothing);
    });

    testWidgets('goes back to the show page when it opened the season', (tester) async {
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const SeasonDetailScreen(metadata: _show, initialSeasonId: 's1', openedFromShowPage: true),
              ),
            ),
            child: const Text('show page'),
          ),
        ),
      );
      await tester.tap(find.text('show page'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(SeasonDetailScreen), findsOneWidget);

      await tester.tap(find.text('Go to show'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(SeasonDetailScreen), findsNothing);
      expect(find.text('show page'), findsOneWidget);
    });
  });

  testWidgets('a remote-focused episode has one ring, not two (Adrian, 2026-11-25)', (tester) async {
    await pump(
      tester,
      const InputModeTracker(
        child: SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
      ),
      onDeck: _episode(2, 2),
    );
    final ring = find.byKey(const ValueKey('railSelectedRing'));
    // Touch and mouse: the picked episode wears its own ring.
    expect(ring, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Season:Episode2');
    // Focused by the remote: only the focus ring.
    expect(ring, findsNothing);

    // Back up to the buttons: the picked episode gets its ring back.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Season:Primary');
    expect(ring, findsOneWidget);
  });

  testWidgets('season posters are labelled with the season, not the show', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: SeasonPosterRow(
          seasons: [
            _season(1),
            _season(2),
            const MediaItem.jellyfin(id: 's9', kind: MediaKind.season, index: 9),
          ],
          client: null,
          focusNodes: const [],
          onOpen: (_) {},
        ),
      ),
    );

    expect(find.text('Season 1'), findsOneWidget);
    expect(find.text('Season 2'), findsOneWidget);
    expect(find.text('Season 9'), findsOneWidget);
    expect(find.text('The Expanse'), findsNothing);
  });

  testWidgets('a highlighted season is scrolled clear of the poster cover', (tester) async {
    // local/plans/cast-row-cutoff.md: the last seasons can come out from under the cover.
    final nodes = [for (var i = 0; i < 8; i++) FocusNode(debugLabel: 'season_$i')];
    addTearDown(() {
      for (final n in nodes) {
        n.dispose();
      }
    });
    await pump(
      tester,
      Scaffold(
        body: SeasonPosterRow(
          seasons: [for (var i = 1; i <= 8; i++) _season(i)],
          client: null,
          focusNodes: nodes,
          onOpen: (_) {},
          trailingInset: 1400,
        ),
      ),
    );
    // The window is 1920 wide (pump); the cover leaves 520. Season 4 sits at
    // 3 * 166 = 498..648, partly under it.
    nodes[3].requestFocus();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final tile = tester.getRect(find.text('Season 4'));
    expect(tile.right, lessThanOrEqualTo(1920 - 1400));
  });

  // The theater PC, 2026-12-22: an episode opened "for details" lands here, and
  // the remote's Back did nothing (local/plans/episode-detail-back.md).
  group('Back leaves the season page on a TV', () {
    setUp(() {
      TvDetectionService.debugSetTvOverride(true);
      DesktopBackFallback.debugEnabledOverride = false;
    });
    tearDown(() {
      TvDetectionService.debugSetTvOverride(null);
      DesktopBackFallback.debugEnabledOverride = null;
    });

    Future<void> openSeason(WidgetTester tester) async {
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SeasonDetailScreen(metadata: _show, initialSeasonId: 's2'),
                    ),
                  ),
                  child: const Text('show page'),
                ),
              ),
            ),
            child: const Text('home'),
          ),
        ),
      );
      await tester.tap(find.text('home'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(find.text('show page'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(SeasonDetailScreen), findsOneWidget);
      expect(find.byType(AppBarBackButton), findsNothing);
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // The theater remote's Back arrives as browserBack (windows runner); Escape is a keyboard's.
    for (final key in [LogicalKeyboardKey.browserBack, LogicalKeyboardKey.escape]) {
      testWidgets('${key.keyLabel} goes back one page, once', (tester) async {
        await openSeason(tester);
        expect(FocusManager.instance.primaryFocus?.debugLabel, startsWith('Season:'));

        await tester.sendKeyEvent(key, platform: 'windows');
        await settle(tester);

        expect(find.byType(SeasonDetailScreen), findsNothing);
        expect(find.text('show page'), findsOneWidget);
      });
    }
  });
}
