import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/library_query.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/services/library_query_translator.dart';

void main() {
  group('JellyfinLibraryQueryTranslator', () {
    const translator = JellyfinLibraryQueryTranslator(userId: 'user-1', parentId: 'lib-1', fields: 'Overview');

    test('always sets userId, ParentId, Recursive, IncludeItemTypes', () {
      final params = translator.toQueryParameters(const LibraryQuery());
      expect(params['userId'], 'user-1');
      expect(params['ParentId'], 'lib-1');
      expect(params['Recursive'], 'true');
      expect(params['Fields'], 'Overview');
      expect(params['IncludeItemTypes'], isNotEmpty);
      expect(params['EnableTotalRecordCount'], 'true');
      expect(params['EnableImageTypes'], 'Primary,Backdrop,Logo');
      expect(params['ImageTypeLimit'], '3');
    });

    test('movie kind maps to IncludeItemTypes=Movie', () {
      final params = translator.toQueryParameters(const LibraryQuery(kind: MediaKind.movie));
      expect(params['IncludeItemTypes'], 'Movie');
    });

    test('show kind maps to IncludeItemTypes=Series', () {
      final params = translator.toQueryParameters(const LibraryQuery(kind: MediaKind.show));
      expect(params['IncludeItemTypes'], 'Series');
    });

    test('multiple kinds map to combined IncludeItemTypes', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(kind: MediaKind.episode, includeKinds: [MediaKind.movie, MediaKind.show]),
      );
      expect(params['IncludeItemTypes'], 'Movie,Series');
    });

    test('collection kind maps to IncludeItemTypes=BoxSet', () {
      final params = translator.toQueryParameters(const LibraryQuery(kind: MediaKind.collection));
      expect(params['IncludeItemTypes'], 'BoxSet');
    });

    test('clip and photo kinds map to Jellyfin item types', () {
      expect(
        translator.toQueryParameters(const LibraryQuery(kind: MediaKind.clip))['IncludeItemTypes'],
        'Video,MusicVideo',
      );
      expect(translator.toQueryParameters(const LibraryQuery(kind: MediaKind.photo))['IncludeItemTypes'], 'Photo');
    });

    test('null kind falls back to multi-type include', () {
      final params = translator.toQueryParameters(const LibraryQuery());
      expect(params['IncludeItemTypes'], 'Movie,Series,Episode,Audio');
    });

    test('genre clause values join with the pipe separator Jellyfin ORs', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'genre', values: ['Action', 'Drama']),
          ],
        ),
      );
      expect(params['Genres'], 'Action|Drama');
    });

    test('year clause values join with a comma', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'year', values: ['2020', '2021']),
          ],
        ),
      );
      expect(params['Years'], '2020,2021');
    });

    test('fields MediaBrowser cannot filter on are dropped instead of sent raw', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'director', values: ['12345']),
            LibraryFilter(field: 'file', values: ['1080p']),
          ],
        ),
      );
      expect(params, isNot(contains('director')));
      expect(params, isNot(contains('file')));
      expect(params, isNot(contains('Filters')));
    });

    test('a second clause on one field is dropped: /Items cannot AND them', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'genre', values: ['Action']),
            LibraryFilter(field: 'genre', values: ['Drama']),
          ],
        ),
      );
      expect(params['Genres'], 'Action');
    });

    test('sort field "title" maps to SortName, "addedAt" to DateCreated', () {
      final titleSort = translator.toQueryParameters(
        const LibraryQuery(
          sort: LibrarySort(field: 'title', direction: LibrarySortDirection.ascending),
        ),
      );
      expect(titleSort['SortBy'], 'SortName');
      expect(titleSort['SortOrder'], 'Ascending');

      final addedSort = translator.toQueryParameters(const LibraryQuery(sort: LibrarySort(field: 'addedAt')));
      expect(addedSort['SortBy'], 'DateCreated');
      expect(addedSort['SortOrder'], 'Descending');
    });

    test('Streamyfin broad sort keys map to Jellyfin ItemSortBy values', () {
      const cases = {
        'criticRating': 'CriticRating',
        'viewCount': 'PlayCount',
        'productionYear': 'ProductionYear',
        'runtime': 'Runtime',
        'officialRating': 'OfficialRating',
        'startDate': 'StartDate',
        'airTime': 'AirTime',
        'studio': 'Studio',
        'episode.addedAt': 'DateLastContentAdded,SortName',
      };

      for (final entry in cases.entries) {
        final params = translator.toQueryParameters(LibraryQuery(sort: LibrarySort(field: entry.key)));
        expect(params['SortBy'], entry.value, reason: entry.key);
      }
    });

    test('show date played sort maps to Jellyfin series-specific sort field', () {
      final showSort = translator.toQueryParameters(
        const LibraryQuery(
          kind: MediaKind.show,
          sort: LibrarySort(field: 'lastViewedAt'),
        ),
      );
      expect(showSort['SortBy'], 'SeriesDatePlayed');

      final movieSort = translator.toQueryParameters(
        const LibraryQuery(
          kind: MediaKind.movie,
          sort: LibrarySort(field: 'lastViewedAt'),
        ),
      );
      expect(movieSort['SortBy'], 'DatePlayed');
    });

    test('episode added sort maps to Jellyfin series content added sort', () {
      final descending = translator.toQueryParameters(
        const LibraryQuery(
          kind: MediaKind.show,
          sort: LibrarySort(field: 'episode.addedAt'),
        ),
      );
      expect(descending['SortBy'], 'DateLastContentAdded,SortName');
      expect(descending['SortOrder'], 'Descending');

      final ascending = translator.toQueryParameters(
        const LibraryQuery(
          kind: MediaKind.show,
          sort: LibrarySort(field: 'episode.addedAt', direction: LibrarySortDirection.ascending),
        ),
      );
      expect(ascending['SortBy'], 'DateLastContentAdded,SortName');
      expect(ascending['SortOrder'], 'Ascending');
    });

    test('nameStartsWith="#" maps to NameLessThan=A', () {
      final params = translator.toQueryParameters(const LibraryQuery(nameStartsWith: '#'));
      expect(params['NameLessThan'], 'A');
      expect(params, isNot(contains('NameStartsWith')));
    });

    test('nameStartsWith=letter maps to NameStartsWith', () {
      final params = translator.toQueryParameters(const LibraryQuery(nameStartsWith: 'B'));
      expect(params['NameStartsWith'], 'B');
      expect(params, isNot(contains('NameLessThan')));
    });

    test('unwatched clause sets Filters=IsUnplayed', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'unwatched', values: ['1']),
          ],
        ),
      );
      expect(params['Filters'], 'IsUnplayed');
    });

    test('a negated unwatched clause asks for played items instead', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'unwatched', op: LibraryFilterOperator.isNot, values: ['1']),
          ],
        ),
      );
      expect(params['Filters'], 'IsPlayed');
    });

    test('favorite clause sets Filters=IsFavorite; a negated one is dropped', () {
      final favorite = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'favorite', values: ['1']),
          ],
        ),
      );
      expect(favorite['Filters'], 'IsFavorite');

      // `/Items` has no `IsNotFavorite`, and `isFavorite=false` is a UserData
      // join that also drops every item the user never touched (0 of 250
      // series on a library with no favorites), so there is no correct wire
      // form to approximate with.
      final notFavorite = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'favorite', op: LibraryFilterOperator.isNot, values: ['1']),
          ],
        ),
      );
      expect(notFavorite, isNot(contains('isFavorite')));
      expect(notFavorite, isNot(contains('Filters')));
    });

    test('unwatched + favorites combine into a comma-separated Filters list', () {
      final params = translator.toQueryParameters(
        const LibraryQuery(
          filters: [
            LibraryFilter(field: 'unwatched', values: ['1']),
            LibraryFilter(field: 'favorite', values: ['1']),
          ],
        ),
      );
      expect(params['Filters'], 'IsUnplayed,IsFavorite');
    });

    test('search puts text in SearchTerm', () {
      final params = translator.toQueryParameters(const LibraryQuery(search: 'matrix'));
      expect(params['SearchTerm'], 'matrix');
    });

    test('offset/limit pass through as StartIndex/Limit strings', () {
      final params = translator.toQueryParameters(const LibraryQuery(offset: 50, limit: 25));
      expect(params['StartIndex'], '50');
      expect(params['Limit'], '25');
    });

    group('PLAN_SHA_114 fields', () {
      Map<String, dynamic> paramsFor(List<LibraryFilter> filters) =>
          translator.toQueryParameters(LibraryQuery(filters: filters));

      test('resolution maps to a picture-width range', () {
        expect(
          paramsFor(const [
            LibraryFilter(field: 'resolution', values: ['4k']),
          ]),
          allOf(containsPair('MinWidth', '3200'), isNot(contains('MaxWidth'))),
        );
        final hd = paramsFor(const [
          LibraryFilter(field: 'resolution', values: ['1080']),
        ]);
        expect(hd['MinWidth'], '1800');
        expect(hd['MaxWidth'], '3199');
        final p720 = paramsFor(const [
          LibraryFilter(field: 'resolution', values: ['720']),
        ]);
        expect(p720['MinWidth'], '1200');
        expect(p720['MaxWidth'], '1799');
        expect(
          paramsFor(const [
            LibraryFilter(field: 'resolution', values: ['sd']),
          ]),
          allOf(containsPair('MaxWidth', '1199'), isNot(contains('MinWidth'))),
        );
      });

      test('several stored resolutions ask for their span; unknown ones are ignored', () {
        final span = paramsFor(const [
          LibraryFilter(field: 'resolution', values: ['720', '1080', '480']),
        ]);
        expect(span['MinWidth'], '1200');
        expect(span['MaxWidth'], '3199');
        expect(
          paramsFor(const [
            LibraryFilter(field: 'resolution', values: ['480']),
          ]),
          isNot(anyOf(contains('MinWidth'), contains('MaxWidth'))),
        );
      });

      test('3D, subtitles, trailer and extras send true, or false when negated', () {
        final yes = paramsFor(const [
          LibraryFilter(field: 'is3d', values: ['1']),
          LibraryFilter(field: 'hasSubtitles', values: ['1']),
          LibraryFilter(field: 'hasTrailer', values: ['1']),
          LibraryFilter(field: 'hasExtras', values: ['1']),
        ]);
        expect(yes['Is3D'], 'true');
        expect(yes['HasSubtitles'], 'true');
        expect(yes['HasTrailer'], 'true');
        expect(yes['HasSpecialFeature'], 'true');
        final no = paramsFor(const [
          LibraryFilter(field: 'is3d', op: LibraryFilterOperator.isNot, values: ['1']),
          LibraryFilter(field: 'hasSubtitles', op: LibraryFilterOperator.isNot, values: ['1']),
          LibraryFilter(field: 'hasTrailer', op: LibraryFilterOperator.isNot, values: ['1']),
          LibraryFilter(field: 'hasExtras', op: LibraryFilterOperator.isNot, values: ['1']),
        ]);
        expect(no['Is3D'], 'false');
        expect(no['HasSubtitles'], 'false');
        expect(no['HasTrailer'], 'false');
        expect(no['HasSpecialFeature'], 'false');
        // None of them touch the Filters list.
        expect(no, isNot(contains('Filters')));
      });

      test('minimum ratings map to MinCommunityRating and MinCriticRating', () {
        final params = paramsFor(const [
          LibraryFilter(field: 'communityRating', values: ['7']),
          LibraryFilter(field: 'criticRating', values: ['80']),
        ]);
        expect(params['MinCommunityRating'], '7');
        expect(params['MinCriticRating'], '80');
        expect(
          paramsFor(const [
            LibraryFilter(field: 'communityRating', values: ['7.5']),
          ])['MinCommunityRating'],
          '7.5',
        );
        expect(
          paramsFor(const [
            LibraryFilter(field: 'communityRating', values: ['high']),
          ]),
          isNot(contains('MinCommunityRating')),
        );
      });

      test('studios join by name with the pipe', () {
        expect(
          paramsFor(const [
            LibraryFilter(field: 'studio', values: ['Pixar', 'Studio Ghibli']),
          ])['Studios'],
          'Pixar|Studio Ghibli',
        );
      });

      test('actor and director send PersonIds with their role', () {
        const id1 = '0123456789abcdef0123456789abcdef';
        const id2 = '01234567-89ab-cdef-0123-456789abcdef';
        final actor = paramsFor(const [
          LibraryFilter(field: 'actor', values: [id1, id2]),
        ]);
        expect(actor['PersonIds'], '$id1,$id2');
        expect(actor['PersonTypes'], 'Actor');
        final director = paramsFor(const [
          LibraryFilter(field: 'director', values: [id1]),
        ]);
        expect(director['PersonIds'], id1);
        expect(director['PersonTypes'], 'Director');
      });

      test('only one person field reaches the wire: the first wins', () {
        const id1 = '0123456789abcdef0123456789abcdef';
        const id2 = 'fedcba9876543210fedcba9876543210';
        final params = paramsFor(const [
          LibraryFilter(field: 'director', values: [id2]),
          LibraryFilter(field: 'actor', values: [id1]),
        ]);
        expect(params['PersonIds'], id2);
        expect(params['PersonTypes'], 'Director');
      });

      test('person ids that are not GUIDs (another server\'s leftovers) are dropped', () {
        final params = paramsFor(const [
          LibraryFilter(field: 'actor', values: ['12345']),
        ]);
        expect(params, isNot(contains('PersonIds')));
        expect(params, isNot(contains('PersonTypes')));
      });

      test('release year bounds map to premiere date bounds, both kept', () {
        final params = paramsFor(const [
          LibraryFilter(field: 'releaseYear', op: LibraryFilterOperator.atLeast, values: ['1990']),
          LibraryFilter(field: 'releaseYear', op: LibraryFilterOperator.atMost, values: ['1999']),
        ]);
        expect(params['MinPremiereDate'], '1990-01-01T00:00:00.000Z');
        expect(params['MaxPremiereDate'], '1999-12-31T23:59:59.999Z');
        expect(
          paramsFor(const [
            LibraryFilter(field: 'releaseYear', op: LibraryFilterOperator.atMost, values: ['abc']),
          ]),
          isNot(contains('MaxPremiereDate')),
        );
      });

      test('series status sends known Jellyfin names comma-separated', () {
        expect(
          paramsFor(const [
            LibraryFilter(field: 'seriesStatus', values: ['Continuing', 'Ended', 'Bogus']),
          ])['SeriesStatus'],
          'Continuing,Ended',
        );
        expect(
          paramsFor(const [
            LibraryFilter(field: 'seriesStatus', values: ['Bogus']),
          ]),
          isNot(contains('SeriesStatus')),
        );
      });

      group('stage 3: PlezyFin picture and sound (PLAN_PFN_151)', () {
        test('picture ranges go out as the server spells them, comma-joined; unknown ones never', () {
          expect(
            paramsFor(const [
              LibraryFilter(field: 'videoRange', values: ['DolbyVision', 'hdr10plus', 'Bogus', 'HDR10']),
            ])['VideoRanges'],
            'DolbyVision,HDR10Plus,HDR10',
          );
          expect(
            paramsFor(const [
              LibraryFilter(field: 'videoRange', values: ['Bogus']),
            ]),
            isNot(contains('VideoRanges')),
          );
        });

        test('Dolby Vision profiles send whole numbers only', () {
          expect(
            paramsFor(const [
              LibraryFilter(field: 'dvProfile', values: ['5', '8', 'x', '8', '7.1']),
            ])['DvProfiles'],
            '5,8',
          );
          expect(
            paramsFor(const [
              LibraryFilter(field: 'dvProfile', values: ['x']),
            ]),
            isNot(contains('DvProfiles')),
          );
        });

        test('video codecs send the stored names, comma-joined', () {
          expect(
            paramsFor(const [
              LibraryFilter(field: 'videoCodec', values: ['hevc', 'av1', 'bad,name', ' ']),
            ])['VideoCodecs'],
            'hevc,av1',
          );
        });

        test('sound formats go out as the server spells them; unknown ones never', () {
          expect(
            paramsFor(const [
              LibraryFilter(field: 'audioFormat', values: ['atmos', 'DTSX', 'TrueHD', 'Dolby', 'DDPlus']),
            ])['AudioFormats'],
            'Atmos,DTSX,TrueHD,DDPlus',
          );
          expect(
            paramsFor(const [
              LibraryFilter(field: 'audioFormat', values: ['Dolby']),
            ]),
            isNot(contains('AudioFormats')),
          );
        });

        test('they combine with each other and with stock filters', () {
          final params = paramsFor(const [
            LibraryFilter(field: 'genre', values: ['Action']),
            LibraryFilter(field: 'videoRange', values: ['DolbyVision']),
            LibraryFilter(field: 'dvProfile', values: ['7']),
            LibraryFilter(field: 'videoCodec', values: ['hevc']),
            LibraryFilter(field: 'audioFormat', values: ['Atmos', 'TrueHD']),
            LibraryFilter(field: 'resolution', values: ['4k']),
          ]);
          expect(params['Genres'], 'Action');
          expect(params['VideoRanges'], 'DolbyVision');
          expect(params['DvProfiles'], '7');
          expect(params['VideoCodecs'], 'hevc');
          expect(params['AudioFormats'], 'Atmos,TrueHD');
          expect(params['MinWidth'], '3200');
          expect(params, isNot(contains('Filters')));
        });
      });
    });
  });

  group('LibraryQueryTranslator.parseSortParam', () {
    test('returns null for null/empty input', () {
      expect(LibraryQueryTranslator.parseSortParam(null), isNull);
      expect(LibraryQueryTranslator.parseSortParam(''), isNull);
    });

    test('parses bare field as ascending', () {
      final sort = LibraryQueryTranslator.parseSortParam('addedAt');
      expect(sort, isNotNull);
      expect(sort!.field, 'addedAt');
      expect(sort.direction, LibrarySortDirection.ascending);
    });

    test('parses field:desc as descending', () {
      final sort = LibraryQueryTranslator.parseSortParam('rating:desc');
      expect(sort, isNotNull);
      expect(sort!.field, 'rating');
      expect(sort.direction, LibrarySortDirection.descending);
    });

    test('handles dotted sort keys without losing the field', () {
      final sort = LibraryQueryTranslator.parseSortParam('episode.originallyAvailableAt:desc');
      expect(sort!.field, 'episode.originallyAvailableAt');
      expect(sort.direction, LibrarySortDirection.descending);
    });

    test('returns null when only the suffix is present', () {
      expect(LibraryQueryTranslator.parseSortParam(':desc'), isNull);
    });
  });

  // The browse tab holds the user's selection as clauses and assembles the
  // neutral query at the fetch boundary. Selections saved by prior versions
  // (and by the sheet) must survive that trip, so the assembly is pinned here.
  group('libraryQueryFromSelection', () {
    test('clauses, sort and alpha prefix reach the query together', () {
      final query = libraryQueryFromSelection(
        clauses: const [
          LibraryFilter(field: 'genre', values: ['Comedy']),
          LibraryFilter(field: 'unwatched', values: ['1']),
        ],
        sortParam: 'addedAt:desc',
        alphaPrefix: 'B',
      );
      expect(query.filters, const [
        LibraryFilter(field: 'genre', values: ['Comedy']),
        LibraryFilter(field: 'unwatched', values: ['1']),
      ]);
      expect(query.sort?.field, 'addedAt');
      expect(query.sort?.direction, LibrarySortDirection.descending);
      expect(query.nameStartsWith, 'B');
    });

    test('libraryKind overrides any grouping type parameter', () {
      final query = libraryQueryFromSelection(clauses: const [], typeParam: '1', libraryKind: MediaKind.show);
      expect(query.kind, MediaKind.show);
    });

    test('numeric grouping type maps to a kind when no libraryKind is given', () {
      final query = libraryQueryFromSelection(clauses: const [], typeParam: '1');
      expect(query.kind, MediaKind.movie);
    });

    test('multi-value type stays a type clause', () {
      // Shared libraries use `type=1,4` for movies+episodes — no single
      // MediaKind covers that.
      final query = libraryQueryFromSelection(clauses: const [], typeParam: '1,4');
      expect(query.kind, isNull);
      expect(query.filters.single.field, 'type');
      expect(query.filters.single.values, ['1', '4']);
    });

    test('an empty selection produces an empty query', () {
      final query = libraryQueryFromSelection(clauses: const []);
      expect(query.kind, isNull);
      expect(query.filters, isEmpty);
      expect(query.sort, isNull);
      expect(query.nameStartsWith, isNull);
      expect(query.search, isNull);
    });
  });
}
