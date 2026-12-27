/// Where a server-converted (transcoded) HLS stream starts (PLAN_SHA_115).
///
/// PlezyFin's converted stream is an HLS playlist that always starts at
/// segment 0 (3 s segments, so position p sits in segment floor(p / 3)). The
/// player opens it with mpv's `start=` at the resume point, but libavformat
/// first fetches the init file and probes the first segments, and the server
/// starts its ffmpeg wherever the init request lands: at 0:00, until it knows
/// better. [plezyStartTicksParam] on the master playlist URL tells it where
/// the player is about to jump, so its first ffmpeg can start there.
///
/// Never `StartTimeTicks`: the server copies the master playlist's query onto
/// every segment URL, and the segment route refuses `StartTimeTicks`, so every
/// segment would fail. Servers that do not know the parameter ignore it.
library;

import 'package:flutter/foundation.dart';

import '../media/media_server_client.dart';
import '../utils/jellyfin_time.dart';
import 'jellyfin_client.dart';

/// Query parameter PlezyFin reads on a converted stream's master playlist.
const String plezyStartTicksParam = 'PlezyStartTicks';

/// The `PlezyFinFeatures` entry a server lists once it honours
/// [plezyStartTicksParam] with exactly one ffmpeg per start (it answers
/// libavformat's segment-0 probe without restarting the job). Plezy only adds
/// the parameter when the server lists it (PLAN_SHA_115, plezyfin PFN_152).
const String transcodeStartHintFeature = 'hls-start-hint';

/// Tests replace the server check; null = ask the server.
@visibleForTesting
Future<bool> Function(MediaServerClient? client)? debugTranscodeStartHintOverride;

/// Whether [client]'s server lists [transcodeStartHintFeature] (cached with
/// the rest of `/System/Info/Public`).
Future<bool> serverTakesTranscodeStartHint(MediaServerClient? client) async {
  final override = debugTranscodeStartHintOverride;
  if (override != null) return override(client);
  if (client is! JellyfinClient) return false;
  return (await client.plezyFinFeatures()).contains(transcodeStartHintFeature);
}

/// Length of one converted-stream segment (PlezyFin's HLS segment length).
const Duration transcodeSegmentLength = Duration(seconds: 3);

/// The segment a converted stream serves [position] from.
int transcodeSegmentIndex(Duration position) =>
    position.inMilliseconds <= 0 ? 0 : position.inMilliseconds ~/ transcodeSegmentLength.inMilliseconds;

/// Whether [url] is a server-converted HLS master playlist (`…/master.m3u8`),
/// the only URL [withTranscodeStartPosition] changes.
bool isTranscodeMasterPlaylistUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && uri.path.toLowerCase().endsWith('/master.m3u8');
}

/// Whether a converted open at [position] names its start to the server. The
/// same threshold as the player's own `start=` (a whole second), so the URL
/// and the player never disagree about where playback begins.
bool transcodeStartPositionApplies(Duration? position) => position != null && position.inSeconds > 0;

/// [url] carrying [plezyStartTicksParam] for [position] when it is a converted
/// stream's master playlist and the open starts past 0:00; otherwise [url]
/// unchanged. A position-0 open drops a parameter an earlier open left on the
/// URL. Every other query parameter, `ApiKey` included, is kept as it was.
String withTranscodeStartPosition(String url, Duration? position) {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.path.toLowerCase().endsWith('/master.m3u8')) return url;
  final applies = transcodeStartPositionApplies(position);
  final query = <String, List<String>>{
    for (final entry in uri.queryParametersAll.entries)
      if (entry.key != plezyStartTicksParam) entry.key: entry.value,
  };
  if (!applies && query.length == uri.queryParametersAll.length) return url;
  if (applies) query[plezyStartTicksParam] = ['${msToJellyfinTicks(position!.inMilliseconds)}'];
  if (query.isEmpty) return uri.replace(query: '').toString().replaceFirst(RegExp(r'\?$'), '');
  return uri.replace(queryParameters: query).toString();
}
