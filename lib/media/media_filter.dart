import 'package:json_annotation/json_annotation.dart';

import 'library_query.dart';

part 'media_filter.g.dart';

/// Which editor a filter category needs. Derived from the backend-declared
/// field type plus whether the backend can list the field's values.
enum FilterEditorKind {
  /// Tri-state Any/Yes/No, edited inline on the category row.
  toggle,

  /// Multi-select list of server-listed values.
  valueList,

  /// Inclusive numeric lower/upper bound.
  number,

  /// Relative date window (added in the last N days, …).
  date,

  /// Free-text with a match mode.
  text,

  /// Typed lookup of server values too many to list (people): the viewer
  /// types a name and ticks matches. Values are opaque server ids.
  search,
}

/// Unit a numeric field is stored in. The editor asks for the unit a person
/// would type and scales. Jellyfin declares no units, so its filters use
/// [none].
enum MediaFilterUnit {
  /// Stored as typed.
  none(1, null),

  /// Milliseconds; entered in minutes.
  duration(60000, 'min'),

  /// Bytes; entered in gigabytes.
  fileSize(1000000000, 'GB');

  const MediaFilterUnit(this.scale, this.suffix);

  /// Multiplier from the entered unit to the stored one.
  final int scale;

  /// Short label appended to the bound's title, or null when there is none.
  final String? suffix;
}

/// Field types a backend can declare. Jellyfin's filters use `boolean`,
/// `integer` (year) and `tag`.
abstract final class MediaFilterType {
  static const boolean = 'boolean';
  static const integer = 'integer';
  static const date = 'date';
  static const string = 'string';
  static const tag = 'tag';

  /// Values found by a typed lookup rather than listed up front — see
  /// [FilterEditorKind.search].
  static const search = 'search';
}

/// Field names Plezy gives its own meaning to, independent of backend.
abstract final class MediaFilterField {
  static const unwatched = 'unwatched';
  static const favorite = 'favorite';
  static const genre = 'genre';
  static const year = 'year';
  static const contentRating = 'contentRating';
  static const tag = 'tag';

  /// Substring match over the item's full file path. No Jellyfin filter
  /// offers it.
  static const file = 'file';

  // PLAN_SHA_114 stage 2: fields the stock Jellyfin `/Items` call answers.

  /// One of [resolutionValues], by picture width (cropped films keep their
  /// width, not their height).
  static const resolution = 'resolution';
  static const threeD = 'is3d';
  static const hasSubtitles = 'hasSubtitles';
  static const hasTrailer = 'hasTrailer';
  static const hasExtras = 'hasExtras';

  /// Minimum community rating, 0-10.
  static const communityRating = 'communityRating';

  /// Minimum critic rating, 0-100.
  static const criticRating = 'criticRating';

  /// Studio names.
  static const studio = 'studio';

  /// Person ids, as an actor.
  static const actor = 'actor';

  /// Person ids, as a director.
  static const director = 'director';

  /// Release year bounds (`atLeast` / `atMost`).
  static const releaseYear = 'releaseYear';

  /// One or more of [seriesStatusValues].
  static const seriesStatus = 'seriesStatus';

  static const resolution4k = '4k';
  static const resolution1080 = '1080';
  static const resolution720 = '720';
  static const resolutionSd = 'sd';
  static const resolutionValues = [resolution4k, resolution1080, resolution720, resolutionSd];

  /// Jellyfin's `SeriesStatus` names, sent as they are.
  static const seriesStatusValues = ['Continuing', 'Ended'];

  // PLAN_SHA_114 stage 3: fields only a PlezyFin server answers (PLAN_PFN_151,
  // feature `media-filters`). Values OR within a field; films and shows alike
  // (a show matches through its episodes).

  /// One or more of [videoRangeValues] (`VideoRanges`).
  static const videoRange = 'videoRange';

  /// Dolby Vision profile numbers (`DvProfiles`).
  static const dvProfile = 'dvProfile';

  /// Video codecs by the server's stored names (`VideoCodecs`).
  static const videoCodec = 'videoCodec';

  /// One or more of [audioFormatValues] (`AudioFormats`); any audio track.
  static const audioFormat = 'audioFormat';

  /// The four PlezyFin media fields, in the order the sheet lists them.
  static const plezyFinMediaFields = [videoRange, dvProfile, videoCodec, audioFormat];

  /// The server's names, in its order. `HDR10` means a PQ picture, so Dolby
  /// Vision and HDR10+ files with an HDR10 base count too. Anything else gets
  /// a 400, so only these are ever sent.
  static const videoRangeValues = ['SDR', 'HDR10', 'HDR10Plus', 'HLG', 'DolbyVision'];

  /// Shown before the server's counts arrive.
  static const dvProfileValues = ['5', '7', '8'];

  /// Shown before the server's counts arrive; the server takes any name.
  static const videoCodecValues = ['hevc', 'h264', 'av1', 'vp9', 'mpeg2video', 'vc1', 'mpeg4'];

  /// The server's names; anything else gets a 400, so only these are sent.
  static const audioFormatValues = [
    'Atmos',
    'DTSX',
    'TrueHD',
    'DTSHDMA',
    'DTS',
    'DDPlus',
    'DD',
    'AAC',
    'FLAC',
    'PCM',
    'Opus',
    'MP3',
  ];

  /// [raw] spelled as in [allowed] (case ignored), or null when it isn't one.
  static String? canonicalValue(List<String> allowed, String raw) {
    final needle = raw.trim().toLowerCase();
    for (final value in allowed) {
      if (value.toLowerCase() == needle) return value;
    }
    return null;
  }

  /// `/Items` takes one person list with one role list, so an actor and a
  /// director cannot both be asked for: picking one clears the other.
  static String? exclusiveWith(String field) => switch (field) {
    actor => director,
    director => actor,
    _ => null,
  };
}

/// One filter category offered for a library, with the comparisons the
/// backend can actually evaluate for it.
@JsonSerializable()
class MediaFilter {
  /// Wire field name.
  @JsonKey(defaultValue: '')
  final String filter;

  /// Backend-declared field type — see [MediaFilterType].
  @JsonKey(defaultValue: 'string')
  final String filterType;

  /// Endpoint listing this field's selectable values, or empty when the field
  /// has no enumerable values (free text, numbers, dates).
  @JsonKey(defaultValue: '')
  final String key;

  @JsonKey(defaultValue: '')
  final String title;

  @JsonKey(defaultValue: 'filter')
  final String type;

  /// Unit the backend stores this field in — see [MediaFilterUnit].
  @JsonKey(includeFromJson: false, includeToJson: false)
  final MediaFilterUnit unit;

  /// Comparisons this backend supports for this field. Excluded from JSON:
  /// rows read back from JSON carry no operator vocabulary, so those fall
  /// back to [defaultOperatorsFor].
  @JsonKey(includeFromJson: false, includeToJson: false)
  final List<LibraryFilterOperator> operators;

  /// A value list where only one value can be picked (resolution, minimum
  /// ratings): its values are not alternatives the server can OR.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool singleChoice;

  MediaFilter({
    required this.filter,
    required this.filterType,
    required this.key,
    required this.title,
    required this.type,
    List<LibraryFilterOperator>? operators,
    this.unit = MediaFilterUnit.none,
    this.singleChoice = false,
  }) : operators = operators ?? defaultOperatorsFor(filterType);

  factory MediaFilter.fromJson(Map<String, dynamic> json) => _$MediaFilterFromJson(json);

  Map<String, dynamic> toJson() => _$MediaFilterToJson(this);

  /// Whether the backend can enumerate this field's values.
  bool get hasValueList => key.isNotEmpty;

  bool get isBoolean => filterType == MediaFilterType.boolean;

  /// Whether a clause's values are server ids that need a remembered name to
  /// read well (value lists and typed lookups).
  bool get hasNamedValues => hasValueList || filterType == MediaFilterType.search;

  /// Whether the user can express "not this" for this field.
  bool get supportsExclusion => operators.any((op) => op.isNegated);

  FilterEditorKind get editorKind {
    if (isBoolean) return FilterEditorKind.toggle;
    if (filterType == MediaFilterType.search) return FilterEditorKind.search;
    if (hasValueList) return FilterEditorKind.valueList;
    return switch (filterType) {
      MediaFilterType.integer => FilterEditorKind.number,
      MediaFilterType.date => FilterEditorKind.date,
      _ => FilterEditorKind.text,
    };
  }

  /// Comparisons assumed when the backend declares a field type but no
  /// operator list. Deliberately conservative: only the basic comparisons for
  /// that type.
  static List<LibraryFilterOperator> defaultOperatorsFor(String filterType) {
    return switch (filterType) {
      MediaFilterType.boolean => const [LibraryFilterOperator.is_, LibraryFilterOperator.isNot],
      MediaFilterType.integer => const [
        LibraryFilterOperator.is_,
        LibraryFilterOperator.isNot,
        LibraryFilterOperator.atLeast,
        LibraryFilterOperator.atMost,
      ],
      // A date only takes the two bounds.
      MediaFilterType.date => const [LibraryFilterOperator.atLeast, LibraryFilterOperator.atMost],
      _ => const [LibraryFilterOperator.is_, LibraryFilterOperator.isNot],
    };
  }
}

@JsonSerializable(includeIfNull: false)
class MediaFilterValue {
  @JsonKey(defaultValue: '')
  final String key;
  @JsonKey(defaultValue: '')
  final String title;
  final String? type;

  /// A second line under the title on the value page (what "HDR10" also
  /// covers). Not stored: saved filters keep only the value ids.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? subtitle;

  MediaFilterValue({required this.key, required this.title, this.type, this.subtitle});

  factory MediaFilterValue.fromJson(Map<String, dynamic> json) => _$MediaFilterValueFromJson(json);

  Map<String, dynamic> toJson() => _$MediaFilterValueToJson(this);
}

/// Canonical filter identity carried by query/path keys or plain backend ids.
///
/// Value ids that arrive already percent-encoded (`5%2E1`, `16%2B`) are
/// decoded here so the id kept in a clause is the literal value: encoding it
/// a second time on the wire selects nothing.
String libraryFilterValueId(String key, String filterName) {
  if (key.contains('?')) {
    final queryString = key.substring(key.indexOf('?') + 1);
    return Uri.splitQueryString(queryString)[filterName] ?? key;
  }
  final raw = key.startsWith('/') ? key.split('/').last : key;
  return _decodeValueId(raw);
}

String _decodeValueId(String raw) {
  if (!raw.contains('%')) return raw;
  try {
    return Uri.decodeComponent(raw);
  } on ArgumentError {
    // Not an encoding after all — a literal `%` in a tag.
    return raw;
  }
}
