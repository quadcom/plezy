import 'media_item.dart';
import 'media_kind.dart';

/// The trailer among an item's [extras], for the fork's course and season
/// pages. Plex names it as the item's primary extra; otherwise the first
/// extra marked as a trailer: Plex `subtype="trailer"`, Jellyfin
/// `Type`/`ExtraType` "Trailer". Same rule as the detail screen's trailer
/// button. PMB gives a Master Class course at most one, from its `Trailers`
/// folder.
MediaItem? pickTrailer(MediaItem item, List<MediaItem> extras) {
  if (item case PlexMediaItem(:final trailerKey?)) {
    final primaryId = trailerKey.split('/').last;
    for (final extra in extras) {
      if (extra.id == primaryId) return extra;
    }
  }
  for (final extra in extras) {
    if (isTrailerExtra(extra)) return extra;
  }
  return null;
}

bool isTrailerExtra(MediaItem extra) {
  if (extra case PlexMediaItem(:final subtype?)) return subtype.toLowerCase() == 'trailer';
  final raw = extra.raw;
  return (raw?['ExtraType'] as String?)?.toLowerCase() == 'trailer' ||
      (raw?['Type'] as String?)?.toLowerCase() == 'trailer';
}

/// Whether [item] is a trailer or another extra (featurette, behind the
/// scenes, interview, deleted scene...) rather than main media. A Coming Soon
/// film's own video is its trailer, so it counts too. Home videos and music
/// videos are main media. The player skips display matching (frame rate,
/// resolution, Windows refresh rate and HDR) for these (Adrian, 2026-12-08,
/// local/plans/trailer-no-rate-switch.md).
bool isExtraVideo(MediaItem item) {
  if (isTrailerExtra(item) || item.isComingSoonStandIn) return true;
  if (item case PlexMediaItem(:final subtype?)) {
    final kind = subtype.toLowerCase();
    return item.kind == MediaKind.clip && kind != 'clip' && kind != 'musicvideo';
  }
  final extraType = item.raw?['ExtraType'];
  return extraType is String && extraType.isNotEmpty;
}

/// The season a trailer's name gives: "S02", "s2", "Season 2", "Season02",
/// anywhere in the name, first match wins. PMB's own rule
/// (`requests/app/trailers.py` `season_of`), shared with the web fork
/// (PlezyFin PLAN_PFN_109) so all three agree on edge cases.
final _seasonInName = RegExp(r'(?<![A-Za-z0-9])(?:season\s*(\d{1,3})|s(\d{1,3}))(?!\d)', caseSensitive: false);

/// A YouTube id PMB leaves on a downloaded file ("... [1PgKjIosF50]"). Cut
/// before matching, so an "_s12" inside one never reads as a season.
final _youTubeIdSuffix = RegExp(r'\s*\[[\w-]{11}\]$');

final _extension = RegExp(r'\.[A-Za-z0-9]{1,5}$');

/// The trailer's file name without folder or extension, when the server
/// sends its path (Jellyfin `Path`, Plex part `file`).
String? trailerFileStem(MediaItem trailer) {
  var path = trailer.raw?['Path'] as String?;
  if (path == null || path.isEmpty) {
    for (final version in trailer.mediaVersions ?? const []) {
      for (final part in version.parts) {
        final file = part.file;
        if (file != null && file.isNotEmpty) {
          path = file;
          break;
        }
      }
      if (path != null) break;
    }
  }
  if (path == null || path.isEmpty) return null;
  return path.split(RegExp(r'[/\\]')).last.replaceFirst(_extension, '');
}

/// The season named in [name], or null when it names none.
int? seasonNumberInName(String name) {
  final match = _seasonInName.firstMatch(name.replaceFirst(_youTubeIdSuffix, ''));
  if (match == null) return null;
  return int.parse((match.group(1) ?? match.group(2))!);
}

/// The season a trailer is named for, or null when it names none. Reads the
/// file name first: Jellyfin titles are unreliable (both of WAR's trailers
/// are titled "WAR"), then the title.
int? trailerSeasonNumber(MediaItem trailer) {
  final stem = trailerFileStem(trailer);
  final fromFile = stem == null ? null : seasonNumberInName(stem);
  return fromFile ?? seasonNumberInName(trailer.title ?? '');
}

/// One season's trailer: its own (from the season's [seasonExtras]) first,
/// else the show trailer named for [seasonNumber]. Never another season's.
/// The show page's Season trailers row uses this.
MediaItem? pickSeasonTrailer({
  required int? seasonNumber,
  required List<MediaItem> seasonExtras,
  required List<MediaItem> showExtras,
}) {
  for (final extra in seasonExtras) {
    if (isTrailerExtra(extra)) return extra;
  }
  if (seasonNumber == null || seasonNumber <= 0) return null;
  for (final extra in showExtras) {
    if (isTrailerExtra(extra) && trailerSeasonNumber(extra) == seasonNumber) return extra;
  }
  // Season 1 also takes the show's untagged trailer, newest first (Adrian, 2026-12-19: "The
  // trailer they have should be considered the first season trailer"; PlezyFin PLAN_PFN_147a,
  // plan 90 amendment). Matches the server's trailer buttons and the web.
  if (seasonNumber == 1) {
    MediaItem? newest;
    for (final extra in showExtras) {
      if (!isTrailerExtra(extra) || trailerSeasonNumber(extra) != null) continue;
      final stamp = extra.updatedAt ?? extra.addedAt ?? 0;
      if (newest == null || stamp > (newest.updatedAt ?? newest.addedAt ?? 0)) newest = extra;
    }
    return newest;
  }
  return null;
}

/// The trailer a season page's button plays, and whether it is the show's
/// rather than the season's. The season's own, then the show trailer named
/// for this season, then the show's first trailer that names no season,
/// then, as a last resort, the show trailer named for the highest season,
/// which is MediaBridge's show copy (Adrian, 2026-11-07: "every season
/// missing its trailer will play the show's trailer"; asked again, "play the
/// show copy"). Same order as the web fork (PLAN_PFN_109).
({MediaItem trailer, bool isShowTrailer})? pickSeasonPageTrailer({
  required int? seasonNumber,
  required List<MediaItem> seasonExtras,
  required List<MediaItem> showExtras,
}) {
  final own = pickSeasonTrailer(seasonNumber: seasonNumber, seasonExtras: seasonExtras, showExtras: showExtras);
  if (own != null) return (trailer: own, isShowTrailer: false);
  for (final extra in showExtras) {
    if (isTrailerExtra(extra) && trailerSeasonNumber(extra) == null) return (trailer: extra, isShowTrailer: true);
  }
  MediaItem? newest;
  var newestSeason = 0;
  for (final extra in showExtras) {
    if (!isTrailerExtra(extra)) continue;
    final season = trailerSeasonNumber(extra);
    if (season != null && season > newestSeason) {
      newest = extra;
      newestSeason = season;
    }
  }
  return newest == null ? null : (trailer: newest, isShowTrailer: true);
}

/// A season page's Trailers & Extras row: the season's own trailers, then its other extras,
/// then the show's extras. Of the show's trailers only those tagged for this season, plus on
/// season 1 the untagged one(s) when season 1 has no trailer of its own or S01-tagged (Adrian,
/// 2026-12-19: an untagged show trailer is season 1's). Never another season's. Non-trailer
/// show extras stay. A season-folder trailer and a show-level copy of the same file (same name,
/// and same size when both report one) count once, while Media Bridge moves every trailer into
/// the show's Trailers folder (PLAN_SHA_91, PlezyFin PLAN_PFN_149). Same as the web.
List<MediaItem> seasonPageExtras({
  required int? seasonNumber,
  required List<MediaItem> seasonExtras,
  required List<MediaItem> showExtras,
}) {
  final seen = <String>{};
  final files = <String, int?>{};

  // True when [trailer] is a file already listed (same name, and same size when both know it).
  bool sameFileListed(MediaItem trailer) {
    final stem = _trailerMatchStem(trailer);
    if (stem == null) return false;
    final size = _trailerFileSize(trailer);
    if (files.containsKey(stem)) {
      final listed = files[stem];
      if (listed == null || size == null || listed == size) return true;
      return false;
    }
    files[stem] = size;
    return false;
  }

  final seasonHasOwn =
      seasonExtras.any(isTrailerExtra) ||
      (seasonNumber != null &&
          showExtras.any((extra) => isTrailerExtra(extra) && trailerSeasonNumber(extra) == seasonNumber));

  bool showTrailerBelongs(MediaItem extra) {
    if (seasonNumber == null) return true;
    final named = trailerSeasonNumber(extra);
    if (named != null) return named == seasonNumber;
    return seasonNumber == 1 && !seasonHasOwn;
  }

  int stamp(MediaItem item) => item.updatedAt ?? item.addedAt ?? 0;
  final showTrailers = [
    for (final extra in showExtras)
      if (isTrailerExtra(extra) && showTrailerBelongs(extra)) extra,
  ]..sort((a, b) => stamp(b).compareTo(stamp(a)));

  return [
    for (final extra in seasonExtras)
      if (isTrailerExtra(extra) && seen.add(extra.id) && !sameFileListed(extra)) extra,
    for (final extra in seasonExtras)
      if (!isTrailerExtra(extra) && seen.add(extra.id)) extra,
    for (final extra in showTrailers)
      if (seen.add(extra.id) && !sameFileListed(extra)) extra,
    for (final extra in showExtras)
      if (!isTrailerExtra(extra) && seen.add(extra.id)) extra,
  ];
}

/// A trailer's file name for matching copies: lower case, YouTube id cut.
String? _trailerMatchStem(MediaItem trailer) {
  final stem = trailerFileStem(trailer);
  if (stem == null || stem.isEmpty) return null;
  return stem.replaceFirst(_youTubeIdSuffix, '').trim().toLowerCase();
}

/// The trailer file's size in bytes when the server reports it (Jellyfin `Size` or its first
/// media source's), else null.
int? _trailerFileSize(MediaItem trailer) {
  final raw = trailer.raw;
  if (raw == null) return null;
  final direct = raw['Size'];
  if (direct is num) return direct.toInt();
  final sources = raw['MediaSources'];
  if (sources is List && sources.isNotEmpty && sources.first is Map) {
    final size = (sources.first as Map)['Size'];
    if (size is num) return size.toInt();
  }
  return null;
}

/// The trailer a show's Trailer button plays: the show trailer named for
/// the highest season, else [pickTrailer], else [newestSeasonTrailer] (the
/// highest season's own, when the show has none). Other items keep
/// [pickTrailer].
MediaItem? pickShowTrailer(MediaItem item, List<MediaItem> extras, {MediaItem? newestSeasonTrailer}) {
  if (item.kind != MediaKind.show) return pickTrailer(item, extras);
  MediaItem? newest;
  var newestSeason = 0;
  for (final extra in extras) {
    if (!isTrailerExtra(extra)) continue;
    final season = trailerSeasonNumber(extra);
    if (season != null && season > newestSeason) {
      newest = extra;
      newestSeason = season;
    }
  }
  return newest ?? pickTrailer(item, extras) ?? newestSeasonTrailer;
}

/// The trailer the server chose for a show or season (PlezyFin PLAN_PFN_147; Plezy
/// local/plans/server-picks-trailer.md, PLAN_SHA_90). [trailer] null means "no trailer
/// button". [isShowTrailer] is true when a season gets the show's trailer ("Show trailer").
class ServerTrailerPick {
  final MediaItem? trailer;
  final bool isShowTrailer;

  const ServerTrailerPick({required this.trailer, required this.isShowTrailer});
}
