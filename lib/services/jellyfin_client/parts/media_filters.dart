part of '../../jellyfin_client.dart';

/// PlezyFin's picture / sound filters (PLAN_SHA_114 stage 3; server side
/// PLAN_PFN_151). `/Items` takes `VideoRanges`, `DvProfiles`, `VideoCodecs` and
/// `AudioFormats` as comma lists, and `/PlezyFin/MediaFilters` says which
/// values a library has. Plain Jellyfin and older PlezyFin servers don't list
/// the feature, so neither the filters nor the request are offered there.
abstract final class PlezyFinMediaFilters {
  /// The entry in `/System/Info/Public` `PlezyFinFeatures`.
  static const feature = 'media-filters';

  /// `?parentId=<library>&userId=<user>` -> `{"VideoRanges":[{"Value","Count"}], ...}`.
  static const valuesPath = '/PlezyFin/MediaFilters';

  /// The server's first answer per user and library can take half a minute
  /// (19 s films, 32 s shows, measured 2026-12-27); later ones come from its
  /// cache. Long enough for that first one.
  static const valuesTimeout = Duration(seconds: 60);

  /// How long an answer is used before it is asked for again (the server
  /// keeps its own counts about this long).
  static const freshFor = Duration(hours: 1);

  /// After a failed or timed-out ask, how long before the next one, so a
  /// struggling server is not asked again on every library open.
  static const retryAfter = Duration(minutes: 10);

  static const _cacheLimit = 20;

  /// The answer's list name for each field.
  static const _responseKeys = {
    MediaFilterField.videoRange: 'VideoRanges',
    MediaFilterField.dvProfile: 'DvProfiles',
    MediaFilterField.videoCodec: 'VideoCodecs',
    MediaFilterField.audioFormat: 'AudioFormats',
  };

  /// Every choice each field offers before the library's own answer is in.
  static Map<String, List<MediaFilterValue>> defaultValues() => {
    MediaFilterField.videoRange: [
      for (final v in MediaFilterField.videoRangeValues) value(MediaFilterField.videoRange, v),
    ],
    MediaFilterField.dvProfile: [
      for (final v in MediaFilterField.dvProfileValues) value(MediaFilterField.dvProfile, v),
    ],
    MediaFilterField.videoCodec: [
      for (final v in MediaFilterField.videoCodecValues) value(MediaFilterField.videoCodec, v),
    ],
    MediaFilterField.audioFormat: [
      for (final v in MediaFilterField.audioFormatValues) value(MediaFilterField.audioFormat, v),
    ],
  };

  /// The choice for the server's [raw] name of a [field] value, with the
  /// name a person reads.
  static MediaFilterValue value(String field, String raw) {
    final labels = t.libraries.advancedFilters;
    return switch (field) {
      MediaFilterField.videoRange => MediaFilterValue(
        key: raw,
        title: switch (raw) {
          'SDR' => labels.rangeSdr,
          'HDR10' => labels.rangeHdr10,
          'HDR10Plus' => labels.rangeHdr10Plus,
          'HLG' => labels.rangeHlg,
          'DolbyVision' => labels.rangeDolbyVision,
          _ => raw,
        },
        subtitle: raw == 'HDR10' ? labels.rangeHdr10Note : null,
      ),
      MediaFilterField.dvProfile => MediaFilterValue(
        key: raw,
        title: labels.dvProfileNumber(value: raw),
      ),
      MediaFilterField.videoCodec => MediaFilterValue(key: raw, title: codecLabel(raw)),
      MediaFilterField.audioFormat => MediaFilterValue(
        key: raw,
        title: switch (raw) {
          'Atmos' => labels.audioAtmos,
          'DTSX' => labels.audioDtsX,
          'TrueHD' => labels.audioTrueHd,
          'DTSHDMA' => labels.audioDtsHdMa,
          'DTS' => labels.audioDts,
          'DDPlus' => labels.audioDdPlus,
          'DD' => labels.audioDd,
          'AAC' => labels.audioAac,
          'FLAC' => labels.audioFlac,
          'PCM' => labels.audioPcm,
          'Opus' => labels.audioOpus,
          'MP3' => labels.audioMp3,
          _ => raw,
        },
      ),
      _ => MediaFilterValue(key: raw, title: raw),
    };
  }

  static const _codecLabels = {
    'hevc': 'HEVC',
    'h264': 'H.264',
    'av1': 'AV1',
    'vp9': 'VP9',
    'mpeg2video': 'MPEG-2',
    'vc1': 'VC-1',
    'mpeg4': 'MPEG-4',
  };

  /// A codec's common name; one Plezy doesn't know reads in capitals.
  static String codecLabel(String raw) => _codecLabels[raw.toLowerCase()] ?? raw.toUpperCase();

  /// The choices in a `/PlezyFin/MediaFilters` answer, by field: only values
  /// with a count, only range and sound names the server takes on `/Items`,
  /// in the server's order (profiles by number). Null when [data] isn't an
  /// answer.
  static Map<String, List<MediaFilterValue>>? parseValues(Object? data) {
    if (data is! Map) return null;
    final result = <String, List<MediaFilterValue>>{};
    for (final MapEntry(key: field, value: responseKey) in _responseKeys.entries) {
      final rows = data[responseKey];
      final names = <String>[];
      if (rows is List) {
        for (final row in rows) {
          if (row is! Map) continue;
          final count = row['Count'];
          if (count is num && count <= 0) continue;
          final name = switch (row['Value']) {
            final String s => s.trim(),
            final num n => n.toInt().toString(),
            _ => '',
          };
          if (name.isEmpty) continue;
          final known = switch (field) {
            MediaFilterField.videoRange => MediaFilterField.canonicalValue(MediaFilterField.videoRangeValues, name),
            MediaFilterField.audioFormat => MediaFilterField.canonicalValue(MediaFilterField.audioFormatValues, name),
            MediaFilterField.dvProfile => int.tryParse(name)?.toString(),
            _ => name.contains(',') ? null : name,
          };
          if (known != null && !names.contains(known)) names.add(known);
        }
      }
      if (field == MediaFilterField.dvProfile) names.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
      result[field] = [for (final name in names) value(field, name)];
    }
    return result;
  }
}

mixin _JellyfinMediaFilterMethods on _JellyfinClientInternals, _JellyfinLibraryLayoutMethods {
  /// Per library: its last answer and when it came.
  final Map<String, (Map<String, List<MediaFilterValue>>, DateTime)> _mediaFilterValues = {};
  final Map<String, Future<Map<String, List<MediaFilterValue>>?>> _mediaFilterInFlight = {};

  /// Per library: when the last ask failed.
  final Map<String, DateTime> _mediaFilterFailedAt = {};

  /// Whether this server answers the picture / sound filters.
  Future<bool> offersMediaFilters() async => (await plezyFinFeatures()).contains(PlezyFinMediaFilters.feature);

  /// The library's last answer, however old, without asking; null before the
  /// first one is in.
  Map<String, List<MediaFilterValue>>? cachedLibraryMediaFilterValues(String libraryId) =>
      _mediaFilterValues[libraryId]?.$1;

  /// The choices [libraryId] has for each picture / sound field, or null when
  /// the server doesn't say (no feature, failed, too slow).
  ///
  /// At most one request per library at a time, and one an hour: an answer
  /// is kept for [PlezyFinMediaFilters.freshFor], a failure holds the next
  /// ask off for [PlezyFinMediaFilters.retryAfter] (the last answer, if any,
  /// stands meanwhile). Callers never wait on it to show anything: the first
  /// answer can take half a minute.
  Future<Map<String, List<MediaFilterValue>>?> fetchLibraryMediaFilterValues(String libraryId) {
    final now = DateTime.now();
    final cached = _mediaFilterValues[libraryId];
    if (cached != null && now.difference(cached.$2) < PlezyFinMediaFilters.freshFor) {
      return Future.value(cached.$1);
    }
    final inFlight = _mediaFilterInFlight[libraryId];
    if (inFlight != null) return inFlight;
    final failedAt = _mediaFilterFailedAt[libraryId];
    if (failedAt != null && now.difference(failedAt) < PlezyFinMediaFilters.retryAfter) {
      return Future.value(cached?.$1);
    }
    final request = _loadLibraryMediaFilterValues(libraryId, previous: cached?.$1);
    _mediaFilterInFlight[libraryId] = request;
    return request.whenComplete(() {
      if (identical(_mediaFilterInFlight[libraryId], request)) _mediaFilterInFlight.remove(libraryId);
    });
  }

  Future<Map<String, List<MediaFilterValue>>?> _loadLibraryMediaFilterValues(
    String libraryId, {
    Map<String, List<MediaFilterValue>>? previous,
  }) async {
    try {
      if (!await offersMediaFilters()) return null;
      final response = await _http.get(
        PlezyFinMediaFilters.valuesPath,
        queryParameters: {'parentId': libraryId, 'userId': connection.userId},
        timeout: PlezyFinMediaFilters.valuesTimeout,
        // Slow is this route's normal first answer, not a dead endpoint: it
        // must never move the client to another address.
        allowEndpointFailover: false,
      );
      throwIfHttpError(response);
      final values = PlezyFinMediaFilters.parseValues(response.data);
      if (values == null) throw const FormatException('not a media filters answer');
      if (_mediaFilterValues.length >= PlezyFinMediaFilters._cacheLimit && !_mediaFilterValues.containsKey(libraryId)) {
        _mediaFilterValues.remove(_mediaFilterValues.keys.first);
      }
      _mediaFilterValues[libraryId] = (values, DateTime.now());
      _mediaFilterFailedAt.remove(libraryId);
      return values;
    } catch (e) {
      if (e is MediaServerHttpException && e.isCancellation) return previous;
      // Slow is expected on a first ask; the filters still work from the
      // fixed lists, so this is not an error.
      appLogger.d('JellyfinClient: media filter values unavailable for now: $e');
      _mediaFilterFailedAt[libraryId] = DateTime.now();
      return previous;
    }
  }
}
