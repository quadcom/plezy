import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/library_query.dart';
import 'package:plezy/media/media_filter.dart';
import 'package:plezy/screens/libraries/filters_bottom_sheet.dart';
import 'package:plezy/screens/libraries/state_messages.dart';
import 'package:plezy/widgets/bottom_sheet_header.dart';
import 'package:plezy/widgets/bottom_sheet_page_scaffold.dart';
import 'package:plezy/widgets/overlay_sheet.dart';

final _filters = [
  MediaFilter(filter: 'unwatched', filterType: MediaFilterType.boolean, key: '', title: 'Unwatched', type: 'filter'),
  MediaFilter(filter: 'genre', filterType: MediaFilterType.tag, key: 'genre', title: 'Genre', type: 'filter'),
  MediaFilter(filter: 'studio', filterType: MediaFilterType.tag, key: 'studio', title: 'Studio', type: 'filter'),
  MediaFilter(filter: 'file', filterType: MediaFilterType.string, key: '', title: 'File Path', type: 'filter'),
  MediaFilter(
    filter: 'duration',
    filterType: MediaFilterType.integer,
    key: '',
    title: 'Duration',
    type: 'filter',
    unit: MediaFilterUnit.duration,
  ),
  MediaFilter(filter: 'addedAt', filterType: MediaFilterType.date, key: '', title: 'Date Added', type: 'filter'),
  MediaFilter(
    // Equality only, as MediaBrowser declares its value facets.
    filter: 'tag',
    filterType: MediaFilterType.tag,
    key: 'tag',
    title: 'Tag',
    type: 'filter',
    operators: const [LibraryFilterOperator.is_],
  ),
];

MediaFilterValue _value(String key, String title) => MediaFilterValue(key: key, title: title);

void main() {
  testWidgets('filter switch rejects an obsolete success and its presentation effects', (tester) async {
    final requests = _FilterRequests();
    await _pumpSheet(tester, loader: requests.load);

    await _openFilter(tester, 'Genre');
    await _goBack(tester);
    await _openFilter(tester, 'Studio');

    requests.request('studio').complete([_value('studio-b', 'Current Studio')]);
    await tester.pumpAndSettle();
    expect(find.text('Current Studio'), findsOneWidget);

    requests.request('genre').complete([_value('genre-a', 'Obsolete Genre')]);
    await tester.pumpAndSettle();

    expect(find.text('Current Studio'), findsOneWidget);
    expect(find.text('Obsolete Genre'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('same-filter reopen rejects the first request completion', (tester) async {
    final requests = _FilterRequests();
    await _pumpSheet(tester, loader: requests.load);

    await _openFilter(tester, 'Genre');
    await _goBack(tester);
    await _openFilter(tester, 'Genre');

    requests.request('genre', 1).complete([_value('new', 'New Genre')]);
    await tester.pumpAndSettle();
    requests.request('genre').complete([_value('old', 'Old Genre')]);
    await tester.pumpAndSettle();

    expect(find.text('New Genre'), findsOneWidget);
    expect(find.text('Old Genre'), findsNothing);
  });

  testWidgets('stale failure cannot replace a newer successful value list', (tester) async {
    final requests = _FilterRequests();
    await _pumpSheet(tester, loader: requests.load);

    await _openFilter(tester, 'Genre');
    await _goBack(tester);
    await _openFilter(tester, 'Studio');
    requests.request('studio').complete([_value('current', 'Current Studio')]);
    await tester.pumpAndSettle();

    requests.request('genre').completeError(StateError('obsolete failure'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorStateWidget), findsNothing);
    expect(find.text('Current Studio'), findsOneWidget);
  });

  testWidgets('library replacement retires the old owner request', (tester) async {
    final requests = _FilterRequests();
    final harness = await _pumpSheet(tester, loader: requests.load);

    await _openFilter(tester, 'Genre');
    harness.config.value = harness.config.value.copyWith(libraryKey: 'library-b');
    await tester.pump();

    requests.request('genre').complete([_value('old-owner', 'Old Library Genre')]);
    await tester.pumpAndSettle();

    expect(find.text('Old Library Genre'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Filters'), findsOneWidget);
  });

  testWidgets('back then clear retires a loading request and keeps the editor open', (tester) async {
    final requests = _FilterRequests();
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(
      tester,
      loader: requests.load,
      selectedFilters: const [
        LibraryFilter(field: 'studio', values: ['selected']),
      ],
      onChanged: applied.add,
    );

    await _openFilter(tester, 'Genre');
    await _goBack(tester);
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();

    expect(applied, hasLength(1));
    expect(applied.single, isEmpty);
    // Editing stages; the host commits on dismissal, so clearing must not
    // close the editor out from under a user who is still adding criteria.
    expect(find.byType(FiltersBottomSheet), findsOneWidget);

    requests.request('genre').complete([_value('late', 'Late Genre')]);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing selected value is preserved until explicit user action', (tester) async {
    final requests = _FilterRequests();
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(
      tester,
      loader: requests.load,
      selectedFilters: const [
        LibraryFilter(field: 'genre', values: ['missing']),
      ],
      onChanged: applied.add,
    );

    await _openFilter(tester, 'Genre');
    requests.request('genre').complete([_value('available', 'Available Genre')]);
    await tester.pumpAndSettle();
    await _goBack(tester);

    expect(find.text('Clear All'), findsOneWidget);
    expect(applied, isEmpty);
  });

  testWidgets('load failure has retry state while empty success remains selectable', (tester) async {
    final requests = _FilterRequests();
    await _pumpSheet(tester, loader: requests.load);

    await _openFilter(tester, 'Genre');
    requests.request('genre').completeError(StateError('temporary failure'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorStateWidget), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('All'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    requests.request('genre', 1).complete(const []);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorStateWidget), findsNothing);
    expect(find.text('All'), findsOneWidget);
  });

  testWidgets('settled filter-values states hug while the transient one holds the height', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final requests = _FilterRequests();
    await _pumpSheet(tester, loader: requests.load);

    const cap = 800 * 0.75;
    double sheetHeight() => tester.getSize(find.byType(BottomSheetPageScaffold)).height;

    // The root filters list must hug too — nothing else in the suite pins it.
    // (`sheet == header + list` is a layout identity for a min-Column with no
    // divider, so it holds even under a full fill; only the cap bound below
    // actually discriminates.)
    final filtersListHeight = sheetHeight();
    expect(filtersListHeight, lessThan(cap), reason: 'two filters must not fill the cap');

    // Drilling in is a setState page swap inside one sheet, so the transient
    // spinner must hold the outgoing height: a change here moves the header and
    // its Back button, and moves them straight back when the values land.
    await _openFilter(tester, 'Genre');
    expect(sheetHeight(), filtersListHeight, reason: 'the transient spinner must not move the sheet');

    // Settled states hug — that is the empty space this change exists to remove.
    requests.request('genre').completeError(StateError('temporary failure'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorStateWidget), findsOneWidget);
    expect(sheetHeight(), lessThan(cap), reason: 'error state must not fill the cap');

    await tester.tap(find.text('Retry'));
    await tester.pump();
    requests.request('genre', 1).complete([_value('action', 'Action')]);
    await tester.pumpAndSettle();
    expect(find.text('Action'), findsOneWidget);
    expect(sheetHeight(), lessThan(cap), reason: 'short value list must not fill the cap');
  });

  testWidgets('values accumulate instead of applying and closing on the first tap', (tester) async {
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(
      tester,
      loader: (_) async => const [],
      onChanged: applied.add,
      cachedValues: {
        'genre': [_value('1', 'Action'), _value('2', 'Comedy')],
      },
    );

    await tester.tap(find.text('Genre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comedy'));
    await tester.pumpAndSettle();

    expect(find.byType(FiltersBottomSheet), findsOneWidget, reason: 'a multi-select page cannot close on each tap');
    expect(applied.last, const [
      LibraryFilter(field: 'genre', values: ['1', '2']),
    ]);

    // Re-tapping removes just that value.
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'genre', values: ['2']),
    ]);
  });

  testWidgets('the exclude row negates the clause and survives a value change', (tester) async {
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(
      tester,
      loader: (_) async => const [],
      onChanged: applied.add,
      cachedValues: {
        'genre': [_value('1', 'Action')],
      },
    );

    await tester.tap(find.text('Genre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exclude').last);
    await tester.pumpAndSettle();

    expect(applied.last, const [
      LibraryFilter(field: 'genre', op: LibraryFilterOperator.isNot, values: ['1']),
    ]);
  });

  testWidgets('a field the backend cannot negate offers no exclude control', (tester) async {
    await _pumpSheet(
      tester,
      loader: (_) async => const [],
      cachedValues: {
        'tag': [_value('t1', 'Christmas')],
      },
    );

    await tester.tap(find.text('Tag'));
    await tester.pumpAndSettle();

    expect(find.text('Christmas'), findsOneWidget);
    expect(find.text('Exclude'), findsNothing);
  });

  testWidgets('a boolean field cycles Any -> Yes -> No in place', (tester) async {
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(tester, loader: (_) async => const [], onChanged: applied.add);

    await tester.tap(find.text('Unwatched'));
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'unwatched', values: ['1']),
    ]);
    // Still the category list: a boolean has no page to drill into.
    expect(find.text('Genre'), findsOneWidget);

    await tester.tap(find.text('Unwatched'));
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'unwatched', op: LibraryFilterOperator.isNot, values: ['1']),
    ]);

    await tester.tap(find.text('Unwatched'));
    await tester.pumpAndSettle();
    expect(applied.last, isEmpty);
  });

  testWidgets('a boolean row is one focus stop, not one per segment', (tester) async {
    // The segmented control is a pointer affordance. Left in the traversal
    // order it would put three extra stops on every boolean row, and the
    // rows sort to the top of the category list.
    await _pumpSheet(tester, loader: (_) async => const []);

    final rows = find.byType(ListTile);
    final firstRow = tester.widget<ListTile>(rows.at(0));
    firstRow.focusNode!.requestFocus();
    await tester.pumpAndSettle();
    expect(firstRow.focusNode!.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    // One Tab moves to the next row, not into the first row's segments.
    expect(tester.widget<ListTile>(rows.at(1)).focusNode?.hasFocus, isTrue);
    expect(firstRow.focusNode!.hasFocus, isFalse);
  });

  testWidgets('a numeric range emits two clauses in the field\'s stored unit', (tester) async {
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(tester, loader: (_) async => const [], onChanged: applied.add);

    await tester.tap(find.text('Duration'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '90');
    await tester.pumpAndSettle();

    // Durations are kept in milliseconds: sent as typed, `duration>>=90`
    // would match every item in the library.
    expect(applied.last, const [
      LibraryFilter(field: 'duration', op: LibraryFilterOperator.atLeast, values: ['5400000']),
    ]);

    await tester.enterText(find.byType(TextField).last, '150');
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'duration', op: LibraryFilterOperator.atLeast, values: ['5400000']),
      LibraryFilter(field: 'duration', op: LibraryFilterOperator.atMost, values: ['9000000']),
    ]);
  });

  testWidgets('a stored bound is shown back in the unit it was typed in', (tester) async {
    await _pumpSheet(
      tester,
      loader: (_) async => const [],
      selectedFilters: const [
        LibraryFilter(field: 'duration', op: LibraryFilterOperator.atLeast, values: ['5400000']),
      ],
    );

    await tester.tap(find.text('Duration'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField).first).controller?.text, '90');
  });

  testWidgets('a relative date window emits one bounded clause', (tester) async {
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(tester, loader: (_) async => const [], onChanged: applied.add);

    await tester.tap(find.text('Date Added'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last 30 days'));
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'addedAt', op: LibraryFilterOperator.atLeast, values: ['-30d']),
    ]);

    await tester.tap(find.text('Older than 30 days'));
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'addedAt', op: LibraryFilterOperator.atMost, values: ['-30d']),
    ]);
  });

  testWidgets('a text match mode changes the clause operator, not the value', (tester) async {
    final applied = <List<LibraryFilter>>[];
    await _pumpSheet(tester, loader: (_) async => const [], onChanged: applied.add);

    await tester.tap(find.text('File Path'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '2160p');
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'file', values: ['2160p']),
    ]);

    await tester.tap(find.text('Does not contain'));
    await tester.pumpAndSettle();
    expect(applied.last, const [
      LibraryFilter(field: 'file', op: LibraryFilterOperator.isNot, values: ['2160p']),
    ]);
  });

  testWidgets('a free-text field does not take the entry focus', (tester) async {
    // A focused text input opens the TV keyboard on arrival, which would bury
    // the sheet before the viewer asked to type, so the page's first stop is
    // the clear row instead.
    await _pumpSheet(tester, loader: (_) async => const []);

    await tester.tap(find.text('File Path'));
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasFocus, isFalse);

    // Entering a D-pad session on this page moves onto a row, not into the
    // field: the row above the input is the page's first stop.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    // The sheet's own entry node, which the page puts on the row above the
    // input rather than on the field.
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'FiltersBottomSheetInitialFocus');
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isFalse);
  });

  testWidgets('cached values bypass the lazy loader', (tester) async {
    var loadCount = 0;
    await _pumpSheet(
      tester,
      loader: (_) async {
        loadCount++;
        return const [];
      },
      cachedValues: {
        'genre': [_value('cached', 'Cached Genre')],
      },
    );

    await tester.tap(find.text('Genre'));
    await tester.pumpAndSettle();
    expect(find.text('Cached Genre'), findsOneWidget);
    expect(loadCount, 0);
  });

  group('PLAN_SHA_114', () {
    final resolution = MediaFilter(
      filter: MediaFilterField.resolution,
      filterType: MediaFilterType.tag,
      key: 'jellyfin:resolution',
      title: 'Resolution',
      type: 'filter',
      operators: const [LibraryFilterOperator.is_],
      singleChoice: true,
    );
    final resolutionValues = {
      MediaFilterField.resolution: [_value('4k', '4K'), _value('1080', '1080p (Full HD)'), _value('sd', 'SD')],
    };
    MediaFilter person(String field, String title) => MediaFilter(
      filter: field,
      filterType: MediaFilterType.search,
      key: '',
      title: title,
      type: 'filter',
      operators: const [LibraryFilterOperator.is_],
    );
    const actorId = '0123456789abcdef0123456789abcdef';

    testWidgets('a single-choice list replaces its value instead of adding to it', (tester) async {
      final applied = <List<LibraryFilter>>[];
      await _pumpSheet(
        tester,
        loader: (_) async => const [],
        filters: [resolution],
        cachedValues: resolutionValues,
        onChanged: applied.add,
      );

      await tester.tap(find.text('Resolution'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsNothing);

      await tester.tap(find.text('4K'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1080p (Full HD)'));
      await tester.pumpAndSettle();
      expect(applied.last, const [
        LibraryFilter(field: 'resolution', values: ['1080']),
      ]);

      // Picking the chosen value again clears the field.
      await tester.tap(find.text('1080p (Full HD)'));
      await tester.pumpAndSettle();
      expect(applied.last, isEmpty);
    });

    testWidgets('a restored value the listing names reads by name on the category row', (tester) async {
      await _pumpSheet(
        tester,
        loader: (_) async => const [],
        filters: [resolution],
        cachedValues: resolutionValues,
        selectedFilters: const [
          LibraryFilter(field: 'resolution', values: ['sd']),
        ],
      );
      expect(find.text('SD'), findsOneWidget);
    });

    testWidgets('typing in a long list offers to tick every match at once', (tester) async {
      final applied = <List<LibraryFilter>>[];
      final tags = [
        for (var i = 0; i < 18; i++) _value(i.isEven ? 'action-$i' : 'drama-$i', i.isEven ? 'Action $i' : 'Drama $i'),
      ];
      await _pumpSheet(tester, loader: (_) async => const [], cachedValues: {'tag': tags}, onChanged: applied.add);

      await tester.tap(find.text('Tag'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('filter-select-all-matches')), findsNothing);

      await tester.enterText(find.byType(TextField), 'action');
      await tester.pumpAndSettle();
      expect(find.text('Select all 9 matches'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('filter-select-all-matches')));
      await tester.pumpAndSettle();
      expect(applied.last.single.field, 'tag');
      expect(applied.last.single.values, [for (var i = 0; i < 18; i += 2) 'action-$i']);
      // Everything shown is ticked, so the offer goes away.
      expect(find.byKey(const ValueKey('filter-select-all-matches')), findsNothing);
    });

    testWidgets('a person page searches after a pause in typing and ticks the pick', (tester) async {
      final applied = <List<LibraryFilter>>[];
      final searches = <String>[];
      await _pumpSheet(
        tester,
        loader: (_) async => const [],
        filters: [person(MediaFilterField.actor, 'Actor')],
        onChanged: applied.add,
        searchFilterValues: (filter, term) async {
          searches.add('${filter.filter}:$term');
          return [_value(actorId, 'Tom Hanks')];
        },
      );

      await tester.tap(find.text('Actor'));
      await tester.pumpAndSettle();
      expect(find.text('Type at least 2 letters'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 't');
      await tester.pump(const Duration(milliseconds: 500));
      expect(searches, isEmpty);

      await tester.enterText(find.byType(TextField), 'to');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'tom');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(searches, ['actor:tom']);

      await tester.tap(find.text('Tom Hanks'));
      await tester.pumpAndSettle();
      expect(applied.last, const [
        LibraryFilter(field: 'actor', values: [actorId]),
      ]);

      await _goBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('Tom Hanks'), findsOneWidget);
    });

    testWidgets('picking an actor clears a director, and the page says so first', (tester) async {
      final applied = <List<LibraryFilter>>[];
      await _pumpSheet(
        tester,
        loader: (_) async => const [],
        filters: [person(MediaFilterField.actor, 'Actor'), person(MediaFilterField.director, 'Director')],
        selectedFilters: const [
          LibraryFilter(field: 'director', values: ['fedcba9876543210fedcba9876543210']),
        ],
        onChanged: applied.add,
        searchFilterValues: (_, _) async => [_value(actorId, 'Tom Hanks')],
      );

      await tester.tap(find.text('Actor'));
      await tester.pumpAndSettle();
      expect(find.textContaining('clears the Director filter'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'tom');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tom Hanks'));
      await tester.pumpAndSettle();
      expect(applied.last, const [
        LibraryFilter(field: 'actor', values: [actorId]),
      ]);
    });
  });

  group('PLAN_SHA_114 stage 3: picture and sound', () {
    MediaFilter media(String field, String title) => MediaFilter(
      filter: field,
      filterType: MediaFilterType.tag,
      key: 'jellyfin:$field',
      title: title,
      type: 'filter',
      operators: const [LibraryFilterOperator.is_],
    );
    final picture = media(MediaFilterField.videoRange, 'Picture');
    final sound = media(MediaFilterField.audioFormat, 'Sound');
    // What the listing carries before the server's counts arrive: every
    // choice, with friendly labels.
    final fixed = {
      MediaFilterField.videoRange: [
        _value('SDR', 'SDR'),
        MediaFilterValue(key: 'HDR10', title: 'HDR10', subtitle: 'Includes Dolby Vision and HDR10+ files'),
        _value('HDR10Plus', 'HDR10+'),
        _value('HLG', 'HLG'),
        _value('DolbyVision', 'Dolby Vision'),
      ],
      MediaFilterField.audioFormat: [_value('Atmos', 'Dolby Atmos'), _value('DTSX', 'DTS:X')],
    };

    testWidgets('several picture kinds can be ticked at once, shown by their friendly names', (tester) async {
      final applied = <List<LibraryFilter>>[];
      await _pumpSheet(
        tester,
        loader: (_) async => const [],
        filters: [picture, sound],
        cachedValues: fixed,
        onChanged: applied.add,
      );

      await tester.tap(find.text('Picture'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsNWidgets(5));
      expect(find.text('HDR10+'), findsOneWidget);
      expect(find.text('Includes Dolby Vision and HDR10+ files'), findsOneWidget);

      await tester.tap(find.text('Dolby Vision'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('HDR10+'));
      await tester.pumpAndSettle();
      expect(applied.last, const [
        LibraryFilter(field: 'videoRange', values: ['DolbyVision', 'HDR10Plus']),
      ]);
    });

    testWidgets('the library\'s own choices replace the fixed list on an open page when they arrive', (tester) async {
      final arrived = ValueNotifier<Map<String, List<MediaFilterValue>>>(const {});
      addTearDown(arrived.dispose);
      await _pumpSheet(
        tester,
        loader: (_) async => const [],
        filters: [picture, sound],
        cachedValues: fixed,
        liveValues: arrived,
      );

      await tester.tap(find.text('Picture'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsNWidgets(5));

      arrived.value = {
        MediaFilterField.videoRange: [_value('SDR', 'SDR'), _value('DolbyVision', 'Dolby Vision')],
      };
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
      expect(find.text('HLG'), findsNothing);

      // Fields the answer doesn't carry keep the listing's values.
      await _goBack(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sound'));
      await tester.pumpAndSettle();
      expect(find.text('DTS:X'), findsOneWidget);
    });

    testWidgets('a page opened after the answer reads the library\'s own choices', (tester) async {
      final arrived = ValueNotifier<Map<String, List<MediaFilterValue>>>({
        MediaFilterField.audioFormat: [_value('Atmos', 'Dolby Atmos')],
      });
      addTearDown(arrived.dispose);
      await _pumpSheet(
        tester,
        loader: (_) async => const [],
        filters: [picture, sound],
        cachedValues: fixed,
        liveValues: arrived,
        selectedFilters: const [
          LibraryFilter(field: 'audioFormat', values: ['Atmos']),
        ],
      );
      // The restored choice reads by its friendly name.
      expect(find.text('Dolby Atmos'), findsOneWidget);

      await tester.tap(find.text('Sound'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(find.text('DTS:X'), findsNothing);
    });
  });
}

Future<_SheetHarness> _pumpSheet(
  WidgetTester tester, {
  required Future<List<MediaFilterValue>> Function(MediaFilter filter) loader,
  List<LibraryFilter> selectedFilters = const [],
  Map<String, List<MediaFilterValue>>? cachedValues,
  ValueChanged<List<LibraryFilter>>? onChanged,
  List<MediaFilter>? filters,
  FilterValueSearch? searchFilterValues,
  ValueListenable<Map<String, List<MediaFilterValue>>>? liveValues,
}) async {
  final config = ValueNotifier(
    _SheetConfig(
      serverId: 'server',
      libraryKey: 'library-a',
      selectedFilters: selectedFilters,
      cachedValues: cachedValues,
      loader: loader,
    ),
  );

  await tester.pumpWidget(
    MaterialApp(
      home: OverlaySheetHost(
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              OverlaySheetController.of(context).show<void>(
                builder: (_) => ValueListenableBuilder(
                  valueListenable: config,
                  builder: (_, value, _) => FiltersBottomSheet(
                    key: const ValueKey('filters-sheet'),
                    filters: filters ?? _filters,
                    searchFilterValues: searchFilterValues,
                    selectedFilters: value.selectedFilters,
                    onFiltersChanged: onChanged ?? (_) {},
                    serverId: value.serverId,
                    libraryKey: value.libraryKey,
                    loadFilterValues: value.loader,
                    cachedValues: value.cachedValues,
                    liveValues: liveValues,
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  final harness = _SheetHarness(config);
  addTearDown(harness.dispose);
  return harness;
}

Future<void> _openFilter(WidgetTester tester, String title) async {
  await tester.tap(find.text(title));
  await tester.pump();
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  await _settleSheetResize(tester);
}

Future<void> _goBack(WidgetTester tester) async {
  final headerRect = tester.getRect(find.byType(BottomSheetHeader));
  await tester.tapAt(headerRect.centerLeft + const Offset(20, 0));
  await tester.pump();
  await _settleSheetResize(tester);
}

/// Advances past the host's 180ms resize tween. A page swap changes the sheet's
/// height, and mid-tween the content is laid out at its final size but clipped
/// by the still-animating box — so header geometry is not tappable until this
/// completes. `pumpAndSettle` cannot be used: the spinner never settles.
Future<void> _settleSheetResize(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 200));
}

class _FilterRequests {
  final Map<String, List<Completer<List<MediaFilterValue>>>> _requests = {};

  Future<List<MediaFilterValue>> load(MediaFilter filter) {
    final request = Completer<List<MediaFilterValue>>();
    _requests.putIfAbsent(filter.filter, () => []).add(request);
    return request.future;
  }

  Completer<List<MediaFilterValue>> request(String filter, [int index = 0]) => _requests[filter]![index];
}

class _SheetConfig {
  const _SheetConfig({
    required this.serverId,
    required this.libraryKey,
    required this.selectedFilters,
    required this.loader,
    this.cachedValues,
  });

  final String serverId;
  final String libraryKey;
  final List<LibraryFilter> selectedFilters;
  final Future<List<MediaFilterValue>> Function(MediaFilter filter) loader;
  final Map<String, List<MediaFilterValue>>? cachedValues;

  _SheetConfig copyWith({String? libraryKey}) => _SheetConfig(
    serverId: serverId,
    libraryKey: libraryKey ?? this.libraryKey,
    selectedFilters: selectedFilters,
    loader: loader,
    cachedValues: cachedValues,
  );
}

class _SheetHarness {
  const _SheetHarness(this.config);

  final ValueNotifier<_SheetConfig> config;

  void dispose() => config.dispose();
}
