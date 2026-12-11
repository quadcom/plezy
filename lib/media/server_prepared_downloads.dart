/// Server-prepared downloads (local/plans/server-prepared-downloads.md, PLAN_SHA_86; PlezyFin
/// PLAN_PFN_141): the server converts several downloads at once into finished files, and the
/// device downloads each finished file as a plain, resumable file.
library;

import '../utils/json_utils.dart';

/// PlezyFin answers in Jellyfin's PascalCase (`RequestId`); its first notes used camelCase.
/// Either is read.
Object? _field(Map<dynamic, dynamic> json, String camelName) {
  if (json.containsKey(camelName)) return json[camelName];
  return json[camelName[0].toUpperCase() + camelName.substring(1)];
}

/// A backend that can convert downloads ahead on the server. Only PlezyFin servers with
/// `/PlezyFin/Downloads` answer; [serverDownloadsInfo] is null everywhere else.
abstract interface class ServerPreparedDownloadsClient {
  /// `GET /PlezyFin/Downloads/Info`, kept for a while; null = not supported (404, or an error).
  Future<ServerDownloadsInfo?> serverDownloadsInfo();

  /// `POST /PlezyFin/Downloads/Prepare`: one call for the whole batch; answers in the same order.
  Future<List<ServerDownloadRequest>> prepareServerDownloads(List<ServerDownloadPrepareItem> items);

  /// `GET /PlezyFin/Downloads?ids=...`: this device's requests among [requestIds].
  Future<List<ServerDownloadRequest>> fetchServerDownloads(List<String> requestIds);

  /// Download address of a ready request's file (`Content-Length` + `Range`).
  String serverDownloadFileUrl(String requestId);

  /// `DELETE /PlezyFin/Downloads/{id}`: the file was saved and checked, or the download was cancelled.
  Future<void> releaseServerDownload(String requestId);
}

class ServerDownloadsInfo {
  final int version;
  final int? maxJobs;
  final int? keepDays;

  const ServerDownloadsInfo({required this.version, this.maxJobs, this.keepDays});

  factory ServerDownloadsInfo.fromJson(Object? json) {
    final map = json is Map ? json : const {};
    return ServerDownloadsInfo(
      version: flexibleInt(_field(map, 'version')) ?? 1,
      maxJobs: flexibleInt(_field(map, 'maxJobs')),
      keepDays: flexibleInt(_field(map, 'keepDays')),
    );
  }
}

class ServerDownloadPrepareItem {
  final String itemId;
  final String? mediaSourceId;

  /// Plezy's tags: `original`, `p1080_8mbps`, `p720_3mbps`, `p480_1_5mbps`.
  final String quality;

  /// `original`, `surround` or `stereo`.
  final String audio;
  final int? audioStreamIndex;

  const ServerDownloadPrepareItem({
    required this.itemId,
    required this.quality,
    required this.audio,
    this.mediaSourceId,
    this.audioStreamIndex,
  });

  Map<String, Object?> toJson() => {
    'itemId': itemId,
    'mediaSourceId': ?mediaSourceId,
    'quality': quality,
    'audio': audio,
    'audioStreamIndex': ?audioStreamIndex,
  };
}

enum ServerDownloadState {
  /// Nothing to convert: download the original file as usual.
  original,
  queued,
  converting,
  ready,
  failed,

  /// A state this version of Plezy does not know.
  unknown;

  /// Still on the server's queue or being converted.
  bool get isWaiting => this == queued || this == converting;

  static ServerDownloadState parse(Object? value) {
    for (final state in values) {
      if (state.name == value) return state;
    }
    return unknown;
  }
}

class ServerDownloadRequest {
  final String requestId;
  final String? itemId;
  final ServerDownloadState state;
  final int? position;
  final int? percent;
  final int? sizeBytes;
  final String? reason;
  final DateTime? expires;

  const ServerDownloadRequest({
    required this.requestId,
    required this.state,
    this.itemId,
    this.position,
    this.percent,
    this.sizeBytes,
    this.reason,
    this.expires,
  });

  /// Null for an entry that is not an object. An entry the server refused before making a
  /// request (not a film or episode, a disc folder) is `failed` with an empty [requestId].
  static ServerDownloadRequest? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = _field(json, 'requestId');
    final state = ServerDownloadState.parse(_field(json, 'state'));
    if (id is! String || (id.isEmpty && state != ServerDownloadState.failed)) return null;
    final expires = _field(json, 'expires');
    return ServerDownloadRequest(
      requestId: id,
      itemId: _field(json, 'itemId') as String?,
      state: state,
      position: flexibleInt(_field(json, 'position')),
      percent: flexibleInt(_field(json, 'percent')),
      sizeBytes: flexibleInt(_field(json, 'sizeBytes')),
      reason: _field(json, 'reason') as String?,
      expires: expires is String ? DateTime.tryParse(expires) : null,
    );
  }

  /// The `Requests` list of a Prepare or status answer; malformed entries come back null.
  static List<ServerDownloadRequest?> listFromJson(Object? json) {
    final list = json is Map ? _field(json, 'requests') : null;
    if (list is! List) return const [];
    return [for (final entry in list) fromJson(entry)];
  }
}
