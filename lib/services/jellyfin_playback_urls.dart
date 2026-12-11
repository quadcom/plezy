/// [mediaSegment] selects the endpoint family: Jellyfin serves the identical
/// static-stream contract under `/Videos/{id}/stream` and `/Audio/{id}/stream`
/// — music track playback passes `'Audio'`.
String buildJellyfinDirectStreamUrl({
  required String baseUrl,
  required String accessToken,
  required String tokenQueryParam,
  required String deviceId,
  required String itemId,
  String mediaSegment = 'Videos',
  String? container,
  String? mediaSourceId,
  String? playSessionId,
  String? liveStreamId,
  int? audioStreamIndex,
  bool containerExtension = false,
}) {
  final params = <String, String>{
    'Static': 'true',
    tokenQueryParam: accessToken,
    'DeviceId': deviceId,
    'Container': ?container,
    'MediaSourceId': ?mediaSourceId,
    'PlaySessionId': ?playSessionId,
    'LiveStreamId': ?liveStreamId,
    'AudioStreamIndex': ?audioStreamIndex?.toString(),
  };
  final encodedItem = Uri.encodeComponent(itemId);
  // `stream.{container}` is the canonical direct-play shape Jellyfin's own
  // clients hand external players: the extension is the only hint a player
  // gets about the payload (a bare `stream` path gives it nothing to sniff
  // for, which is fatal for disc images like ISO). Restricted to callers that
  // opt in via [containerExtension]; the extension is sanitized to a plain
  // alphanumeric suffix so a malformed Container can't inject path segments.
  final extension = containerExtension ? _safeContainerExtension(container) : null;
  final streamPath = extension == null ? 'stream' : 'stream.$extension';
  return '$baseUrl/$mediaSegment/$encodedItem/$streamPath?${_encodeQuery(params)}';
}

String? _safeContainerExtension(String? container) {
  final value = container?.trim();
  if (value == null || value.isEmpty) return null;
  // Lowercased to match jellyfin-web's `stream.{container}` construction.
  return RegExp(r'^[A-Za-z0-9]+$').hasMatch(value) ? value.toLowerCase() : null;
}

String buildJellyfinTrickplayTileUrl({
  required String baseUrl,
  required String accessToken,
  required String tokenQueryParam,
  required String deviceId,
  required String itemId,
  required int width,
  required int sheetIndex,
  String? mediaSourceId,
}) {
  final params = <String, String>{tokenQueryParam: accessToken, 'DeviceId': deviceId, 'MediaSourceId': ?mediaSourceId};
  final encodedItem = Uri.encodeComponent(itemId);
  return '$baseUrl/Videos/$encodedItem/Trickplay/$width/$sheetIndex.jpg?${_encodeQuery(params)}';
}

String _encodeQuery(Map<String, String> params) =>
    params.entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&');

/// Converted-download URL (local/plans/download-quality-and-folder.md): one
/// progressive `stream.mkv` from Jellyfin's transcoder, picture and sound
/// each either converted to the given caps or copied untouched. MKV because
/// a copied track can be anything (TrueHD, DTS, HEVC) and Plezy's own player
/// is the only one reading the file.
///
/// [playSessionId] keeps the conversion job apart from whatever this device
/// is playing at the same time.
String buildJellyfinDownloadConversionUrl({
  required String baseUrl,
  required String accessToken,
  required String tokenQueryParam,
  required String deviceId,
  required String itemId,
  required String playSessionId,
  String? mediaSourceId,
  int? audioStreamIndex,
  required bool convertVideo,
  int? videoBitrateKbps,
  int? maxWidth,
  int? maxHeight,
  required bool convertAudio,
  int? audioBitrateKbps,
  int? audioChannels,
}) {
  final params = <String, String>{
    'Static': 'false',
    tokenQueryParam: accessToken,
    'DeviceId': deviceId,
    'MediaSourceId': ?mediaSourceId,
    'PlaySessionId': playSessionId,
    'Container': 'mkv',
    'AudioStreamIndex': ?audioStreamIndex?.toString(),
    'VideoCodec': convertVideo ? 'h264' : 'copy',
    'AllowVideoStreamCopy': convertVideo ? 'false' : 'true',
    if (convertVideo) ...{
      'VideoBitrate': ?(videoBitrateKbps == null ? null : '${videoBitrateKbps * 1000}'),
      'MaxWidth': ?maxWidth?.toString(),
      'MaxHeight': ?maxHeight?.toString(),
    },
    'AudioCodec': convertAudio ? 'aac' : 'copy',
    'AllowAudioStreamCopy': convertAudio ? 'false' : 'true',
    if (convertAudio) ...{
      'AudioBitrate': ?(audioBitrateKbps == null ? null : '${audioBitrateKbps * 1000}'),
      'AudioChannels': ?audioChannels?.toString(),
      'MaxAudioChannels': ?audioChannels?.toString(),
    },
    // Subtitles travel as side files; nothing is burned into the picture.
    'SubtitleMethod': 'Drop',
  };
  return '$baseUrl/Videos/${Uri.encodeComponent(itemId)}/stream.mkv?${_encodeQuery(params)}';
}
