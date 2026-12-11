part of '../../jellyfin_client.dart';

/// Server-prepared downloads through PlezyFin (PLAN_PFN_141, routes `/PlezyFin/Downloads`).
/// Plan: local/plans/server-prepared-downloads.md (PLAN_SHA_86).
mixin _JellyfinServerDownloadMethods on _JellyfinClientInternals implements ServerPreparedDownloadsClient {
  static const _base = '/PlezyFin/Downloads';

  /// How long a "not supported" or failed Info read is kept before asking again, so a server
  /// updated while Plezy runs is picked up within the hour without asking on every download.
  static const _infoRecheckAfter = Duration(hours: 1);

  ServerDownloadsInfo? _serverDownloadsInfo;
  DateTime? _serverDownloadsInfoReadAt;
  Future<ServerDownloadsInfo?>? _serverDownloadsInfoRequest;

  @override
  Future<ServerDownloadsInfo?> serverDownloadsInfo() {
    final readAt = _serverDownloadsInfoReadAt;
    if (readAt != null && (_serverDownloadsInfo != null || DateTime.now().difference(readAt) < _infoRecheckAfter)) {
      return Future.value(_serverDownloadsInfo);
    }
    return _serverDownloadsInfoRequest ??= _readServerDownloadsInfo().whenComplete(
      () => _serverDownloadsInfoRequest = null,
    );
  }

  Future<ServerDownloadsInfo?> _readServerDownloadsInfo() async {
    try {
      final response = await _http.get('$_base/Info');
      if (response.statusCode == 404) {
        _serverDownloadsInfo = null;
      } else {
        throwIfHttpError(response);
        _serverDownloadsInfo = ServerDownloadsInfo.fromJson(response.data);
      }
    } catch (e) {
      appLogger.w('JellyfinClient: PlezyFin download info failed', error: e);
      _serverDownloadsInfo = null;
    }
    _serverDownloadsInfoReadAt = DateTime.now();
    return _serverDownloadsInfo;
  }

  @override
  Future<List<ServerDownloadRequest>> prepareServerDownloads(List<ServerDownloadPrepareItem> items) async {
    if (items.isEmpty) return const [];
    final response = await _http.post(
      '$_base/Prepare',
      body: {
        'items': [for (final item in items) item.toJson()],
      },
    );
    throwIfHttpError(response);
    final entries = ServerDownloadRequest.listFromJson(response.data);
    if (entries.length != items.length) {
      throw StateError('PlezyFin answered ${entries.length} download requests for ${items.length} items');
    }
    return [
      for (final entry in entries) entry ?? (throw const FormatException('PlezyFin download request without an id')),
    ];
  }

  @override
  Future<List<ServerDownloadRequest>> fetchServerDownloads(List<String> requestIds) async {
    if (requestIds.isEmpty) return const [];
    final response = await _http.get(_base, queryParameters: {'ids': requestIds.join(',')});
    throwIfHttpError(response);
    return ServerDownloadRequest.listFromJson(response.data).whereType<ServerDownloadRequest>().toList();
  }

  @override
  String serverDownloadFileUrl(String requestId) => _withApiKey('$_base/${_segment(requestId)}/File');

  @override
  Future<void> releaseServerDownload(String requestId) async {
    final response = await _http.delete('$_base/${_segment(requestId)}');
    // Already gone counts as released.
    if (response.statusCode == 404) return;
    throwIfHttpError(response);
  }
}
