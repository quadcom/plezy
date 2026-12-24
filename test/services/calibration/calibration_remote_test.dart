import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_remote.dart';

/// auto-calibration.md Amendment 9: Plezy tells Home Assistant what the
/// calibration is doing; Home Assistant turns laser dimming off and back.
void main() {
  late List<Map<String, dynamic>> sent;
  late bool connected;
  late ChangeNotifier changes;
  late void Function(Map<String, dynamic>) send;
  String? openRun;

  CalibrationRemote make({DateTime Function()? clock}) {
    sent = [];
    send = (m) => sent.add(m);
    connected = true;
    changes = ChangeNotifier();
    openRun = null;
    return CalibrationRemote(clock: clock, readOpenRun: () => openRun, writeOpenRun: (id) async => openRun = id);
  }

  void attach(CalibrationRemote remote) => remote.attach(send: send, connected: () => connected, changes: changes);

  test('begin pushes preparing, end pushes idle, both with the run id', () {
    final remote = make();
    attach(remote);
    final runId = remote.begin();
    expect(sent.single, {'runId': runId, 'state': 'preparing'});
    expect(openRun, runId);
    expect(remote.status.value.kind, CalibrationProjectorKind.waiting);

    remote.update(CalibrationRemoteState.measuring);
    remote.update(CalibrationRemoteState.verifying);
    remote.end();
    expect([for (final m in sent) m['state']], ['preparing', 'measuring', 'verifying', 'idle']);
    expect(sent.every((m) => m['runId'] == runId), isTrue);
    expect(openRun, isNull);
    expect(remote.runId, isNull);
  });

  test('an answer of off marks the item off; anything else marks it not off', () {
    final remote = make();
    attach(remote);
    final runId = remote.begin();
    remote.handle({'runId': runId, 'dynamicControl': 'limited', 'reason': 'projector busy'});
    expect(remote.status.value.kind, CalibrationProjectorKind.notOff);
    expect(remote.status.value.dynamicControl, 'limited');
    expect(remote.status.value.reason, 'projector busy');
    remote.handle({'runId': runId, 'dynamicControl': 'Off'});
    expect(remote.status.value.kind, CalibrationProjectorKind.off);
  });

  test('answers for another run, or restored notices, do not change the item', () {
    final remote = make();
    attach(remote);
    remote.begin();
    remote.handle({'runId': 'someone-else', 'dynamicControl': 'off'});
    expect(remote.status.value.kind, CalibrationProjectorKind.waiting);
    remote.handle({'dynamicControl': 'limited', 'restored': true});
    expect(remote.status.value.kind, CalibrationProjectorKind.waiting);
    // No run id counts for the run open now.
    remote.handle({'dynamicControl': 'off'});
    expect(remote.status.value.kind, CalibrationProjectorKind.off);
  });

  test('no answer within the timeout says so', () {
    fakeAsync((async) {
      final remote = make();
      attach(remote);
      remote.begin();
      async.elapse(const Duration(seconds: 9));
      expect(remote.status.value.kind, CalibrationProjectorKind.waiting);
      async.elapse(const Duration(seconds: 2));
      expect(remote.status.value.kind, CalibrationProjectorKind.noAnswer);
      remote.end();
    });
  });

  test('without a connected remote nothing is sent and the item stays manual', () {
    final remote = make();
    connected = false;
    attach(remote);
    remote.begin();
    expect(sent, isEmpty);
    expect(remote.status.value.kind, CalibrationProjectorKind.notConnected);
    var waited = false;
    remote.readyToMeasure().then((_) => waited = true);
    return Future<void>.delayed(Duration.zero, () => expect(waited, isTrue));
  });

  test('readyToMeasure waits for the answer, then lets the laser settle', () {
    fakeAsync((async) {
      final remote = make(clock: () => async.getClock(DateTime(2026)).now());
      attach(remote);
      final runId = remote.begin();
      var ready = false;
      remote.readyToMeasure().then((_) => ready = true);
      async.elapse(const Duration(seconds: 3));
      expect(ready, isFalse);
      remote.handle({'runId': runId, 'dynamicControl': 'off'});
      async.elapse(const Duration(seconds: 4));
      expect(ready, isFalse, reason: 'the laser gets 5 s to settle after going off');
      async.elapse(const Duration(seconds: 2));
      expect(ready, isTrue);
      remote.end();
    });
  });

  test('readyToMeasure gives up after the timeout when nobody answers', () {
    fakeAsync((async) {
      final remote = make(clock: () => async.getClock(DateTime(2026)).now());
      attach(remote);
      remote.begin();
      var ready = false;
      remote.readyToMeasure().then((_) => ready = true);
      async.elapse(const Duration(seconds: 9));
      expect(ready, isFalse);
      async.elapse(const Duration(seconds: 2));
      expect(ready, isTrue);
      remote.end();
    });
  });

  test('a run left open by an earlier start is closed when a remote connects', () {
    final remote = make();
    openRun = 'old-run';
    connected = false;
    attach(remote);
    expect(sent, isEmpty);
    expect(openRun, 'old-run', reason: 'kept until someone could be told');
    connected = true;
    changes.notifyListeners();
    expect(sent.single, {'runId': 'old-run', 'state': 'idle'});
    expect(openRun, isNull);
  });

  test('a remote that connects mid-run is told the run and asked again', () {
    final remote = make();
    connected = false;
    attach(remote);
    final runId = remote.begin();
    expect(remote.status.value.kind, CalibrationProjectorKind.notConnected);
    connected = true;
    changes.notifyListeners();
    expect(sent.single, {'runId': runId, 'state': 'preparing'});
    expect(remote.status.value.kind, CalibrationProjectorKind.waiting);
    remote.end();
  });

  test('detach only removes the sender it was given', () {
    final remote = make();
    attach(remote);
    remote.detach((_) {});
    remote.begin();
    expect(sent, hasLength(1));
    remote.end();
    remote.detach(send);
    remote.begin();
    expect(sent, hasLength(2), reason: 'nothing sent after detach');
    remote.end();
  });
}
