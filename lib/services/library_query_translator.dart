import '../media/library_query.dart';
import '../media/media_filter.dart';
import '../media/media_kind.dart';
import 'media_type_codes.dart';

/// Browse responses retain up to three backdrops so hero surfaces can rotate
/// artwork without allowing image-tag payloads to grow without bound.
const jellyfinBackdropImageLimit = 3;

/// `Thumb` is deliberately absent: `JellyfinMappers` never reads
/// `ImageTags['Thumb']`, and `parentThumbPath`/`grandparentThumbPath` are built
/// from the season/series *Primary* tags. Asking for it added a dead image type
/// to ~40 requests and widened the server's inherited-image parent walk.
const jellyfinImageQueryParameters = <String, String>{
  'EnableImageTypes': 'Primary,Backdrop,Logo',
  'ImageTypeLimit': '$jellyfinBackdropImageLimit',
};

/// Translates a backend-neutral [LibraryQuery] into the query-parameter map
/// the server's browse endpoint (`/Items`) expects.
///
/// Pulled out of the clients so the translation can be unit-tested without
/// spinning up an HTTP layer, and so the filter/sort name mappings live in
/// one place.
abstract class LibraryQueryTranslator {
  Map<String, dynamic> toQueryParameters(LibraryQuery query);

  /// Parse a sort string (`field` or `field:desc`) into the
  /// backend-neutral [LibrarySort] consumed by the translators. Returns
  /// `null` when the input is empty or the field portion is missing.
  static LibrarySort? parseSortParam(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    const descSuffix = ':desc';
    const ascSuffix = ':asc';
    final descending = raw.endsWith(descSuffix);
    final ascending = raw.endsWith(ascSuffix);
    final field = descending
        ? raw.substring(0, raw.length - descSuffix.length)
        : ascending
        ? raw.substring(0, raw.length - ascSuffix.length)
        : raw;
    if (field.isEmpty) return null;
    return LibrarySort(
      field: field,
      direction: descending ? LibrarySortDirection.descending : LibrarySortDirection.ascending,
    );
  }
}

/// Assemble the neutral [LibraryQuery] the library browse surfaces run.
///
/// [clauses] is the user's filter selection; [typeParam] is the grouping's
/// [MediaTypeCode] (a single number folds into [LibraryQuery.kind], a CSV
/// stays a `type` clause); [sortParam] is the `field:desc` string the sort
/// sheet produces.
///
/// `libraryKind` overrides any [typeParam] — both can be sources of truth in
/// the browse tab and the explicit argument wins.
LibraryQuery libraryQueryFromSelection({
  required List<LibraryFilter> clauses,
  MediaKind? libraryKind,
  String? typeParam,
  String? sortParam,
  String? alphaPrefix,
  String? search,
  int offset = 0,
  int limit = 50,
}) {
  String? nonEmpty(String? raw) => (raw == null || raw.isEmpty) ? null : raw;

  final typeRaw = nonEmpty(typeParam);
  final kindFromType = (typeRaw != null && !typeRaw.contains(','))
      ? MediaTypeCode.kindFor(int.tryParse(typeRaw))
      : null;
  final kind = libraryKind ?? kindFromType;

  final filters = <LibraryFilter>[
    ...clauses,
    // Multi-value `type` can't fold into `kind`; keep it as a clause.
    if (typeRaw != null && typeRaw.contains(',')) LibraryFilter(field: 'type', values: typeRaw.split(',')),
  ];

  return LibraryQuery(
    kind: (kind == null || kind == MediaKind.unknown) ? null : kind,
    offset: offset,
    limit: limit,
    nameStartsWith: nonEmpty(alphaPrefix),
    search: nonEmpty(search),
    sort: LibraryQueryTranslator.parseSortParam(nonEmpty(sortParam)),
    filters: filters,
  );
}

/// Jellyfin's `/Items` accepts a richer parameter set with separate keys
/// for filters (`Genres`, `OfficialRatings`, `Tags`, `Years`), sort
/// (`SortBy`/`SortOrder`), pagination (`StartIndex`/`Limit`), and
/// item-type narrowing (`IncludeItemTypes`).
///
/// The translator needs the calling user's id (every Jellyfin browse
/// query is user-scoped) and the parent library id; both are passed in
/// at construction time so the resulting map round-trips through
/// `_http.get('/Items', queryParameters: ...)` without further mutation.
class JellyfinLibraryQueryTranslator implements LibraryQueryTranslator {
  final String userId;
  final String parentId;
  final String fields;

  const JellyfinLibraryQueryTranslator({required this.userId, required this.parentId, required this.fields});

  @override
  Map<String, dynamic> toQueryParameters(LibraryQuery query) {
    final params = <String, dynamic>{
      'userId': userId,
      'ParentId': parentId,
      'Recursive': 'true',
      'StartIndex': query.offset.toString(),
      'Limit': query.limit.toString(),
      'EnableTotalRecordCount': 'true',
      'IncludeItemTypes': _includeTypesFor(query),
      'Fields': fields,
      ...jellyfinImageQueryParameters,
    };
    _applyFilterClauses(query.filters, params);
    final sort = query.sort;
    if (sort != null) {
      params['SortBy'] = _sortFieldFor(sort.field, query.kind);
      params['SortOrder'] = sort.direction == LibrarySortDirection.descending ? 'Descending' : 'Ascending';
    }
    if (query.search != null && query.search!.isNotEmpty) {
      params['SearchTerm'] = query.search;
    }
    final prefix = query.nameStartsWith;
    if (prefix != null && prefix.isNotEmpty) {
      // `#` is the alpha-bar sentinel for "non-alphabetic" — match the JF
      // web client by asking for everything sorted before "A".
      if (prefix == '#') {
        params['NameLessThan'] = 'A';
      } else {
        params['NameStartsWith'] = prefix;
      }
    }
    return params;
  }

  /// Lower neutral clauses onto `/Items` parameters.
  ///
  /// MediaBrowser has no generic per-field negation, so only the booleans
  /// support exclusion (`IsPlayed`, `Is3D=false`, `HasSubtitles=false`, …) — that limit is
  /// declared per field in `fetchLibraryFiltersWithValues`, so the UI cannot
  /// build a clause this drops. Multi-value clauses OR.
  /// A second clause on the same field would have to AND, which `/Items`
  /// cannot express, so the first clause for a field wins.
  static void _applyFilterClauses(List<LibraryFilter> clauses, Map<String, dynamic> params) {
    final wireFilters = <String>[];
    final claimed = <String>{};
    for (final clause in clauses) {
      final values = clause.values.where((value) => value.isNotEmpty).toList();
      if (values.isEmpty) continue;
      // A year range is two clauses on one field, and they map to two
      // different parameters, so both are kept.
      if (clause.field == MediaFilterField.releaseYear) {
        _applyReleaseYear(clause.op, values.first, params);
        continue;
      }
      // Actor and director share `PersonIds`/`PersonTypes`: the first wins.
      final claimKey = MediaFilterField.exclusiveWith(clause.field) != null ? 'person' : clause.field;
      if (!claimed.add(claimKey)) continue;
      final negated = clause.op.isNegated;
      switch (clause.field) {
        case MediaFilterField.unwatched:
          if (values.first != '1') break;
          wireFilters.add(negated ? 'IsPlayed' : 'IsUnplayed');
        case MediaFilterField.favorite:
          // Equality only — see `fetchLibraryFiltersWithValues`. A negated
          // clause cannot be built through the editor and has no correct wire
          // form, so it is dropped rather than approximated.
          if (values.first != '1' || negated) break;
          wireFilters.add('IsFavorite');
        case MediaFilterField.genre:
          params['Genres'] = values.join('|');
        case MediaFilterField.contentRating:
          params['OfficialRatings'] = values.join('|');
        case MediaFilterField.tag:
          params['Tags'] = values.join('|');
        case MediaFilterField.year:
          final years = values.map(int.tryParse).whereType<int>().toList();
          if (years.isNotEmpty) params['Years'] = years.join(',');
        case MediaFilterField.threeD:
          if (values.first == '1') params['Is3D'] = negated ? 'false' : 'true';
        case MediaFilterField.hasSubtitles:
          if (values.first == '1') params['HasSubtitles'] = negated ? 'false' : 'true';
        case MediaFilterField.hasTrailer:
          if (values.first == '1') params['HasTrailer'] = negated ? 'false' : 'true';
        case MediaFilterField.hasExtras:
          if (values.first == '1') params['HasSpecialFeature'] = negated ? 'false' : 'true';
        case MediaFilterField.resolution:
          _applyResolution(values, params);
        case MediaFilterField.communityRating:
          final rating = double.tryParse(values.first);
          if (rating != null) params['MinCommunityRating'] = _number(rating);
        case MediaFilterField.criticRating:
          final rating = double.tryParse(values.first);
          if (rating != null) params['MinCriticRating'] = _number(rating);
        case MediaFilterField.studio:
          // Names, pipe-separated (`studios` is a pipe-delimited list).
          params['Studios'] = values.join('|');
        case MediaFilterField.actor || MediaFilterField.director:
          // Jellyfin person ids are GUIDs; anything else is a leftover from
          // another server (a Plex numeric id) and would fail the request.
          final ids = values.where(_isGuid).toList();
          if (ids.isEmpty) break;
          params['PersonIds'] = ids.join(',');
          params['PersonTypes'] = clause.field == MediaFilterField.actor ? 'Actor' : 'Director';
        case MediaFilterField.seriesStatus:
          final statuses = values.where(MediaFilterField.seriesStatusValues.contains).toList();
          if (statuses.isNotEmpty) params['SeriesStatus'] = statuses.join(',');
        // PLAN_SHA_114 stage 3 (PlezyFin PLAN_PFN_151): comma lists, any
        // value matches. The server refuses an unknown range or sound name
        // with a 400, so only its own names go out.
        case MediaFilterField.videoRange:
          final ranges = _canonicalList(values, MediaFilterField.videoRangeValues);
          if (ranges.isNotEmpty) params['VideoRanges'] = ranges.join(',');
        case MediaFilterField.dvProfile:
          final profiles = <int>{
            for (final value in values)
              if (int.tryParse(value.trim()) case final int profile when profile >= 0) profile,
          };
          if (profiles.isNotEmpty) params['DvProfiles'] = profiles.join(',');
        case MediaFilterField.videoCodec:
          final codecs = <String>{
            for (final value in values)
              if (value.trim() case final String codec when codec.isNotEmpty && !codec.contains(',')) codec,
          };
          if (codecs.isNotEmpty) params['VideoCodecs'] = codecs.join(',');
        case MediaFilterField.audioFormat:
          final formats = _canonicalList(values, MediaFilterField.audioFormatValues);
          if (formats.isNotEmpty) params['AudioFormats'] = formats.join(',');
      }
    }
    if (wireFilters.isNotEmpty) {
      params['Filters'] = wireFilters.join(',');
    }
  }

  /// Picture widths per resolution value, inclusive; null is open-ended.
  /// By width, because a 2.39:1 film at 1920x800 is still 1080p.
  static const _resolutionWidths = <String, ({int? min, int? max})>{
    MediaFilterField.resolution4k: (min: 3200, max: null),
    MediaFilterField.resolution1080: (min: 1800, max: 3199),
    MediaFilterField.resolution720: (min: 1200, max: 1799),
    MediaFilterField.resolutionSd: (min: null, max: 1199),
  };

  /// The editor offers one resolution at a time. Should a stored clause hold
  /// several, the span from the lowest to the highest is asked for: `/Items`
  /// has one width range, not a list of them.
  static void _applyResolution(List<String> values, Map<String, dynamic> params) {
    final ranges = values.map((value) => _resolutionWidths[value]).whereType<({int? min, int? max})>().toList();
    if (ranges.isEmpty) return;
    final openBelow = ranges.any((range) => range.min == null);
    final openAbove = ranges.any((range) => range.max == null);
    if (!openBelow) {
      params['MinWidth'] = ranges.map((range) => range.min!).reduce((a, b) => a < b ? a : b).toString();
    }
    if (!openAbove) {
      params['MaxWidth'] = ranges.map((range) => range.max!).reduce((a, b) => a > b ? a : b).toString();
    }
  }

  /// `releaseYear>>=2000` is from 1 January 2000; `releaseYear<<=2010` is up
  /// to the end of 2010.
  static void _applyReleaseYear(LibraryFilterOperator op, String value, Map<String, dynamic> params) {
    final year = int.tryParse(value);
    if (year == null || year < 1 || year > 9999) return;
    final padded = year.toString().padLeft(4, '0');
    switch (op) {
      case LibraryFilterOperator.atLeast:
        params['MinPremiereDate'] = '$padded-01-01T00:00:00.000Z';
      case LibraryFilterOperator.atMost:
        params['MaxPremiereDate'] = '$padded-12-31T23:59:59.999Z';
      case LibraryFilterOperator.is_:
        params['MinPremiereDate'] = '$padded-01-01T00:00:00.000Z';
        params['MaxPremiereDate'] = '$padded-12-31T23:59:59.999Z';
      default:
        break;
    }
  }

  /// [values] spelled as the server names them, unknown ones dropped,
  /// repeats removed, in the order picked.
  static List<String> _canonicalList(List<String> values, List<String> allowed) =>
      <String>{for (final value in values) ?MediaFilterField.canonicalValue(allowed, value)}.toList();

  static String _number(double value) => value == value.truncateToDouble() ? value.toInt().toString() : '$value';

  static final _guidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{12}$',
  );

  static bool _isGuid(String value) => _guidPattern.hasMatch(value);

  static String _includeTypesFor(LibraryQuery query) {
    if (query.includeKinds.isNotEmpty) {
      return query.includeKinds.map(_includeTypesForKind).join(',');
    }
    return _includeTypesForKind(query.kind);
  }

  static String _includeTypesForKind(MediaKind? kind) {
    return switch (kind) {
      MediaKind.movie => 'Movie',
      MediaKind.show => 'Series',
      MediaKind.season => 'Season',
      MediaKind.episode => 'Episode',
      MediaKind.artist => 'MusicArtist',
      MediaKind.album => 'MusicAlbum',
      MediaKind.track => 'Audio',
      MediaKind.collection => 'BoxSet',
      MediaKind.playlist => 'Playlist',
      MediaKind.clip => 'Video,MusicVideo',
      MediaKind.photo => 'Photo',
      _ => 'Movie,Series,Episode,Audio',
    };
  }

  /// The Jellyfin `SortBy` value Plezy sends for the neutral sort [neutral],
  /// as the PlezyFin account record stores a library page's sort (PLAN_SHA_12).
  static String jellyfinSortBy(String neutral, MediaKind? kind) => _sortFieldFor(neutral, kind);

  static String _sortFieldFor(String neutral, MediaKind? kind) {
    return switch (neutral) {
      'addedAt' => 'DateCreated',
      'episode.addedAt' => 'DateLastContentAdded,SortName',
      'dateCreated' => 'DateCreated',
      'originallyAvailableAt' => 'PremiereDate',
      'premiereDate' => 'PremiereDate',
      'lastViewedAt' || 'datePlayed' => kind == MediaKind.show ? 'SeriesDatePlayed' : 'DatePlayed',
      'title' => 'SortName',
      'name' => 'SortName',
      'rating' || 'communityRating' => 'CommunityRating',
      'viewCount' || 'playCount' => 'PlayCount',
      'productionYear' => 'ProductionYear',
      'runtime' => 'Runtime',
      'officialRating' => 'OfficialRating',
      'criticRating' => 'CriticRating',
      'startDate' => 'StartDate',
      'airTime' => 'AirTime',
      'studio' => 'Studio',
      'random' => 'Random',
      _ => neutral,
    };
  }
}
