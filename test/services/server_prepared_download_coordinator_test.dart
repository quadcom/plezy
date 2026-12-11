import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/server_prepared_downloads.dart';
import 'package:plezy/services/server_prepared_download_coordinator.dart';

// Plan 86 (local/plans/server-prepared-downloads.md): batched Prepare, batched polling.
class _FakeServer implements ServerPreparedDownloadsClient {
  final List<List<ServerDownloadPrepareItem>> prepareCalls = [];
  final List<List<String>> statusCalls = [];
  final Map<String, ServerDownloadRequest> states = {};
  Object? prepareError;
  var _next = 0;

  @override
  Future<ServerDownloadsInfo?> serverDownloadsInfo() async => const ServerDownloadsInfo(version: 1);

  @override
  Future<List<ServerDownloadRequest>> prepareServerDownloads(List<ServerDownloadPrepareItem> items) async {
    prepareCalls.add(items);
    final error = prepareError;
    if (error != null) throw error;
    return [
      for (final _ in items)
        states.putIfAbsent(
          'r${_next++}',
          () => ServerDownloadRequest(requestId: 'r${_next - 1}', state: ServerDownloadState.queued),
        ),
    ];
  }

  @override
  Future<List<ServerDownloadRequest>> fetchServerDownloads(List<String> requestIds) async {
    statusCalls.add(requestIds);
    return [for (final id in requestIds) ?states[id]];
  }

  @override
  String serverDownloadFileUrl(String requestId) => 'https://jf.example.test/PlezyFin/Downloads/$requestId/File';

  @override
  Future<void> releaseServerDownload(String requestId) async {}
}

class _RefusingServer extends _FakeServer {
  @override
  Future<List<ServerDownloadRequest>> prepareServerDownloads(List<ServerDownloadPrepareItem> items) async => [
    for (final _ in items)
      const ServerDownloadRequest(requestId: '', state: ServerDownloadState.failed, reason: 'Refused.'),
  ];
}

ServerDownloadPrepareItem _item(String id) =>
    ServerDownloadPrepareItem(itemId: id, quality: 'p720_3mbps', audio: 'stereo', mediaSourceId: 'src-$id');

void main() {
  late _FakeServer server;
  late List<Object> settled;
  late Map<String, String> created;
  late ServerPreparedDownloadCoordinator coordinator;

  setUp(() {
    server = _FakeServer();
    settled = [];
    created = {};
    coordinator = ServerPreparedDownloadCoordinator(
      onSettled: settled.add,
      onRequestCreated: (key, id) async => created[key] = id,
      onStatus: (_, _) {},
      pollInterval: const Duration(hours: 1), // tests poll by hand
    );
  });

  tearDown(() => coordinator.dispose());

  test('a whole season goes to the server in one Prepare call', () async {
    for (final e in ['e1', 'e2', 'e3']) {
      coordinator.addPending('srv:$e', server, _item(e));
    }
    expect(coordinator.waitingKeys, {'srv:e1', 'srv:e2', 'srv:e3'});

    await coordinator.flush();

    expect(server.prepareCalls, hasLength(1));
    expect(server.prepareCalls.single.map((i) => i.itemId), ['e1', 'e2', 'e3']);
    expect(created, {'srv:e1': 'r0', 'srv:e2': 'r1', 'srv:e3': 'r2'});
    expect(coordinator.waitingKeys, {'srv:e1', 'srv:e2', 'srv:e3'});
    expect(settled, isEmpty);
  });

  test('one status call for everything waiting; a ready file settles and re-drives the queue', () async {
    coordinator.addPending('srv:e1', server, _item('e1'));
    coordinator.addPending('srv:e2', server, _item('e2'));
    await coordinator.flush();

    server.states['r0'] = const ServerDownloadRequest(requestId: 'r0', state: ServerDownloadState.ready, sizeBytes: 10);
    server.states['r1'] = const ServerDownloadRequest(
      requestId: 'r1',
      state: ServerDownloadState.converting,
      percent: 40,
    );
    await coordinator.poll();

    expect(server.statusCalls, [
      ['r0', 'r1'],
    ]);
    expect(settled, [server]);
    expect(coordinator.waitingKeys, {'srv:e2'});
    expect(coordinator.lastKnown('srv:e1')?.state, ServerDownloadState.ready);
    expect(coordinator.lastKnown('srv:e2')?.percent, 40);
  });

  test('a request the server forgot comes back as unknown, so it is prepared again', () async {
    coordinator.addPending('srv:e1', server, _item('e1'));
    await coordinator.flush();
    server.states.clear();

    await coordinator.poll();

    expect(coordinator.waitingKeys, isEmpty);
    expect(coordinator.lastKnown('srv:e1')?.state, ServerDownloadState.unknown);
    expect(settled, [server]);
  });

  test('a failed Prepare call falls back to live conversion', () async {
    server.prepareError = StateError('server down');
    coordinator.addPending('srv:e1', server, _item('e1'));

    await coordinator.flush();

    expect(coordinator.waitingKeys, isEmpty);
    expect(coordinator.lastKnown('srv:e1')?.state, ServerDownloadState.failed);
    expect(settled, [server]);
  });

  test('an entry refused with no request id stores nothing and converts live', () async {
    final refusing = _RefusingServer();
    coordinator.addPending('srv:disc', refusing, _item('disc'));
    await coordinator.flush();
    expect(created, isEmpty);
    expect(coordinator.waitingKeys, isEmpty);
    expect(coordinator.lastKnown('srv:disc')?.state, ServerDownloadState.failed);
    expect(settled, [refusing]);
  });

  test('nothing waiting means no status calls', () async {
    await coordinator.poll();
    expect(server.statusCalls, isEmpty);
  });

  test('a download cancelled before the answer is not tracked', () async {
    coordinator.addPending('srv:e1', server, _item('e1'));
    coordinator.remove('srv:e1');
    await coordinator.flush();
    expect(server.prepareCalls, isEmpty);
    expect(coordinator.isIdle, isTrue);
  });

  group('JSON', () {
    test('reads every state PlezyFin sends', () {
      final list = ServerDownloadRequest.listFromJson({
        'requests': [
          {'requestId': 'a', 'state': 'queued', 'position': 2},
          {'requestId': 'b', 'state': 'converting', 'percent': 55},
          {'requestId': 'c', 'state': 'ready', 'sizeBytes': 1234, 'expires': '2026-12-18T00:00:00Z'},
          {'requestId': 'd', 'state': 'failed', 'reason': 'The file could not be read.'},
          {'requestId': 'e', 'state': 'original'},
          {'requestId': 'f', 'state': 'something-new'},
          {'state': 'queued'},
        ],
      });
      expect(list.map((r) => r?.state), [
        ServerDownloadState.queued,
        ServerDownloadState.converting,
        ServerDownloadState.ready,
        ServerDownloadState.failed,
        ServerDownloadState.original,
        ServerDownloadState.unknown,
        null,
      ]);
      expect(list[0]!.position, 2);
      expect(list[1]!.percent, 55);
      expect(list[2]!.sizeBytes, 1234);
      expect(list[2]!.expires, DateTime.utc(2026, 12, 18));
      expect(list[3]!.reason, 'The file could not be read.');
    });

    test('a prepare item leaves out what it does not know', () {
      expect(const ServerDownloadPrepareItem(itemId: 'x', quality: 'p720_3mbps', audio: 'stereo').toJson(), {
        'itemId': 'x',
        'quality': 'p720_3mbps',
        'audio': 'stereo',
      });
    });

    test('Info reads the server numbers', () {
      final info = ServerDownloadsInfo.fromJson({'version': 1, 'maxJobs': 3, 'keepDays': 7});
      expect(info.maxJobs, 3);
      expect(info.keepDays, 7);
    });
  });
}
