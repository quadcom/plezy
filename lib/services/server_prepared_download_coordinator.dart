import 'dart:async';

import '../media/server_prepared_downloads.dart';
import '../utils/app_logger.dart';

/// Keeps track of downloads the server is converting ahead (local/plans/server-prepared-downloads.md,
/// PLAN_SHA_86): batches new requests into one Prepare call per server, polls their state in one
/// call per server while anything waits, and tells the download queue when something is ready.
///
/// Downloads it holds are "waiting": the queue skips them until a poll finds them ready, original
/// or failed, then [onSettled] re-drives the queue, which reads [lastKnown] for each.
class ServerPreparedDownloadCoordinator {
  ServerPreparedDownloadCoordinator({
    required this.onSettled,
    required this.onRequestCreated,
    required this.onStatus,
    this.pollInterval = const Duration(seconds: 20),
  });

  /// At least one waiting download became ready, original or failed.
  final void Function(Object client) onSettled;

  /// Prepare answered: store [requestId] on the download's row.
  final Future<void> Function(String globalKey, String requestId) onRequestCreated;

  /// The latest server state of a waiting download, for the progress display.
  final void Function(String globalKey, ServerDownloadRequest request) onStatus;

  /// 15-30 s keeps PlezyFin's load low (PFN_141: polling only, no push).
  final Duration pollInterval;

  final Map<String, ({ServerPreparedDownloadsClient client, ServerDownloadPrepareItem item})> _pending = {};
  final Map<String, ({ServerPreparedDownloadsClient client, String requestId})> _waiting = {};
  final Map<String, ServerDownloadRequest> _lastKnown = {};
  Timer? _timer;
  bool _polling = false;

  /// Downloads the queue must skip for now.
  Set<String> get waitingKeys => {..._pending.keys, ..._waiting.keys};

  bool get isIdle => _pending.isEmpty && _waiting.isEmpty;

  /// The last state the server gave for [globalKey], if any.
  ServerDownloadRequest? lastKnown(String globalKey) => _lastKnown[globalKey];

  /// A download that needs a new request; sent with the next [flush].
  void addPending(String globalKey, ServerPreparedDownloadsClient client, ServerDownloadPrepareItem item) {
    _waiting.remove(globalKey);
    _lastKnown.remove(globalKey);
    _pending[globalKey] = (client: client, item: item);
  }

  /// A download whose request already exists and is still on the server's queue.
  void addWaiting(String globalKey, ServerPreparedDownloadsClient client, String requestId) {
    _pending.remove(globalKey);
    _waiting[globalKey] = (client: client, requestId: requestId);
    _ensureTimer();
  }

  /// Stop tracking [globalKey] (cancelled, deleted, or downloaded).
  void remove(String globalKey) {
    _pending.remove(globalKey);
    _waiting.remove(globalKey);
    _lastKnown.remove(globalKey);
    if (isIdle) _stopTimer();
  }

  /// Send every pending download in one Prepare call per server. A failed call leaves those
  /// downloads out of [waitingKeys] with no state, so the queue falls back to live conversion.
  Future<void> flush() async {
    if (_pending.isEmpty) return;
    final byClient = <ServerPreparedDownloadsClient, List<String>>{};
    for (final entry in _pending.entries) {
      (byClient[entry.value.client] ??= []).add(entry.key);
    }
    var settledAny = false;
    Object? settledClient;
    for (final entry in byClient.entries) {
      final client = entry.key;
      final keys = entry.value;
      final items = [for (final key in keys) _pending[key]!.item];
      List<ServerDownloadRequest> answers;
      try {
        answers = await client.prepareServerDownloads(items);
      } catch (e) {
        appLogger.w('Server prepare failed for ${keys.length} download(s); converting them live instead', error: e);
        for (final key in keys) {
          _pending.remove(key);
          _lastKnown[key] = ServerDownloadRequest(requestId: '', state: ServerDownloadState.failed, reason: '$e');
        }
        settledAny = true;
        settledClient = client;
        continue;
      }
      for (var i = 0; i < keys.length; i++) {
        final key = keys[i];
        if (!_pending.containsKey(key)) continue; // cancelled while the call ran
        _pending.remove(key);
        final answer = answers[i];
        _lastKnown[key] = answer;
        // Refused before a request existed (failed, no id): nothing to store; it converts live.
        if (answer.requestId.isNotEmpty) await onRequestCreated(key, answer.requestId);
        onStatus(key, answer);
        if (answer.state.isWaiting) {
          _waiting[key] = (client: client, requestId: answer.requestId);
        } else {
          settledAny = true;
          settledClient = client;
        }
      }
    }
    if (_waiting.isNotEmpty) _ensureTimer();
    if (settledAny && settledClient != null) onSettled(settledClient);
  }

  /// One status call per server for everything waiting on it.
  Future<void> poll() async {
    if (_polling || _waiting.isEmpty) return;
    _polling = true;
    try {
      final byClient = <ServerPreparedDownloadsClient, Map<String, String>>{};
      for (final entry in _waiting.entries) {
        (byClient[entry.value.client] ??= {})[entry.value.requestId] = entry.key;
      }
      for (final entry in byClient.entries) {
        final client = entry.key;
        final keysByRequest = entry.value;
        List<ServerDownloadRequest> answers;
        try {
          answers = await client.fetchServerDownloads(keysByRequest.keys.toList());
        } catch (e) {
          appLogger.w('Server download status failed; asking again next time', error: e);
          continue;
        }
        var settledAny = false;
        final answered = <String>{};
        for (final answer in answers) {
          final key = keysByRequest[answer.requestId];
          if (key == null || !_waiting.containsKey(key)) continue;
          answered.add(answer.requestId);
          _lastKnown[key] = answer;
          onStatus(key, answer);
          if (!answer.state.isWaiting) {
            _waiting.remove(key);
            settledAny = true;
          }
        }
        // A request the server no longer knows (expired, server reset): prepare it again.
        for (final missing in keysByRequest.keys.where((id) => !answered.contains(id))) {
          final key = keysByRequest[missing]!;
          if (!_waiting.containsKey(key)) continue;
          _waiting.remove(key);
          _lastKnown[key] = ServerDownloadRequest(requestId: missing, state: ServerDownloadState.unknown);
          settledAny = true;
        }
        if (settledAny) onSettled(client);
      }
    } finally {
      _polling = false;
      if (_waiting.isEmpty) _stopTimer();
    }
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(pollInterval, (_) => unawaited(poll()));
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _stopTimer();
    _pending.clear();
    _waiting.clear();
    _lastKnown.clear();
  }
}
