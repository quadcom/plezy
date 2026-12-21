import '../media/media_kind.dart';

/// Numeric metadata type codes the library browse grouping and the live TV
/// recording entries use (`1` = movie, `2` = show, …).
///
/// Centralised here so call sites can reference a named constant instead
/// of an inline magic number, and bridge to [MediaKind] in one place. The
/// values are an established vocabulary; do not renumber.
class MediaTypeCode {
  static const int movie = 1;
  static const int show = 2;
  static const int season = 3;
  static const int episode = 4;
  static const int artist = 8;
  static const int album = 9;
  static const int track = 10;

  /// `1,2,3,4` — the standard "everything except music" filter used
  /// by the All / shared-library views, where music libraries surface as
  /// their own top-level kind.
  static const String videoCsv = '1,2,3,4';

  /// The [MediaKind] for a type code; `null` for unknown codes.
  static MediaKind? kindFor(int? type) => switch (type) {
    movie => MediaKind.movie,
    show => MediaKind.show,
    season => MediaKind.season,
    episode => MediaKind.episode,
    artist => MediaKind.artist,
    album => MediaKind.album,
    track => MediaKind.track,
    _ => null,
  };
}
