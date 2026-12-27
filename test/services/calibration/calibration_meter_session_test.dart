import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_meter.dart';

const _prompt = 'Hit ESC or Q to exit, any other key to take a reading: ';

String _result(Xyz xyz) =>
    '\n Result is XYZ: ${xyz.x.toStringAsFixed(6)} ${xyz.y.toStringAsFixed(6)} ${xyz.z.toStringAsFixed(6)}, '
    'Yxy: ${xyz.y.toStringAsFixed(6)} ${xyz.cx.toStringAsFixed(6)} ${xyz.cy.toStringAsFixed(6)}\n\n';

/// A pretend long-running spotread: prints its prompt, answers each key with
/// the next reading, quits on 'q'. No meter, no real process.
class _FakeSpotread implements SpotreadProcess {
  _FakeSpotread(this.readings, {this.prints = true, this.stallAfter, this.failWith}) {
    if (prints) {
      Future<void>.delayed(Duration.zero, () {
        // The opening help text comes in pieces, the prompt split across two.
        _out.add('\nPlace instrument on spot to be measured,\nand hit [A-Z] to read white\n');
        _out.add('Hit ESC or Q to exit, any other key to take a ');
        _out.add('reading: ');
      });
    }
  }

  final List<Xyz> readings;
  final bool prints;

  /// Stops answering keys after this many readings.
  final int? stallAfter;

  /// Printed instead of a reading.
  final String? failWith;

  final StreamController<String> _out = StreamController<String>();
  final Completer<int> _exit = Completer<int>();
  final List<String> writes = [];
  var killed = false;
  var _answered = 0;

  @override
  Stream<String> get output => _out.stream;

  @override
  void write(String text) {
    writes.add(text);
    if (text == 'q\n') {
      if (!_exit.isCompleted) _exit.complete(0);
      return;
    }
    if (text != SpotreadSession.trigger) return;
    if (stallAfter != null && _answered >= stallAfter!) return;
    final fail = failWith;
    final xyz = readings[_answered++ % readings.length];
    Future<void>.delayed(Duration.zero, () {
      if (fail != null) {
        _out.add('\nInstrument read failed\nHit Esc or Q to give up, any other key to retry:');
        return;
      }
      _out.add('\n');
      _out.add(_result(xyz));
      _out.add(_prompt);
    });
  }

  @override
  Future<int> get exitCode => _exit.future;

  @override
  void kill() {
    killed = true;
    if (!_exit.isCompleted) _exit.complete(-1);
  }

  bool get gone => _exit.isCompleted;
}

class _Rig {
  _Rig({required this.oneShot, this.fake, this.readTimeout = const Duration(seconds: 2)}) {
    meter = ArgyllMeter(
      name: 'i1',
      port: 2,
      spotread: () async => 'spotread.exe',
      run: (exe, args) async {
        oneShotCalls.add(args);
        return ProcessResult(1, 0, _result(oneShot()), '');
      },
      start: fake == null
          ? null
          : (exe, args, env) async {
              startArgs.add(args);
              environment = env;
              return fake!;
            },
      log: logs.add,
      sessionStartTimeout: const Duration(milliseconds: 200),
      sessionReadTimeout: readTimeout,
    );
  }

  final Xyz Function() oneShot;
  final _FakeSpotread? fake;
  final Duration readTimeout;
  late final ArgyllMeter meter;
  final oneShotCalls = <List<String>>[];
  final startArgs = <List<String>>[];
  Map<String, String>? environment;
  final logs = <String>[];
}

void main() {
  final white = Xyz.fromxyY(0.3127, 0.3290, 100);
  final grey = Xyz.fromxyY(0.3130, 0.3292, 20);
  final red = Xyz.fromxyY(0.64, 0.33, 21);

  group('spotread session', () {
    test('after a matching self-check, readings come from one long-running spotread', () async {
      final fake = _FakeSpotread([white.scale(1.004), grey, red]);
      final rig = _Rig(oneShot: () => white, fake: fake);

      final first = await rig.meter.read();
      expect(first.y, closeTo(100, 1e-3), reason: 'the first reading is the one-shot reference');
      expect(rig.meter.path, 'session');
      expect((await rig.meter.read()).y, closeTo(20, 1e-3));
      expect((await rig.meter.read()).y, closeTo(21, 1e-3));

      expect(rig.oneShotCalls, hasLength(1));
      expect(rig.oneShotCalls.single, contains('-O'));
      expect(rig.startArgs.single, isNot(contains('-O')));
      expect(rig.startArgs.single, containsAllInOrder(['-e', '-x', '-c', '2']));
      expect(rig.environment, {'ARGYLL_NOT_INTERACTIVE': '1'});
      // Self-check + two readings: one key each, never during a reading.
      expect(fake.writes, [SpotreadSession.trigger, SpotreadSession.trigger, SpotreadSession.trigger]);

      await rig.meter.close();
      expect(fake.writes.last, 'q\n');
      expect(fake.gone, isTrue);
      expect(fake.killed, isFalse);
      final summary = rig.logs.last;
      expect(summary, contains('3 readings'));
      expect(summary, contains('spotread session'));
      expect(summary, contains('session 2'));
      expect(summary, contains('one-shot 1'));
      expect(summary, isNot(contains('fell back')));
    });

    test('a session that stalls is dropped and the pass carries on one call per reading', () async {
      final fake = _FakeSpotread([white], stallAfter: 1);
      final rig = _Rig(oneShot: () => white, fake: fake, readTimeout: const Duration(milliseconds: 100));
      expect(rig.meter.path, 'one-shot');

      await rig.meter.read();
      expect(rig.meter.path, 'session');
      final second = await rig.meter.read();
      expect(second.y, closeTo(100, 1e-3), reason: 'the stalled reading is retaken one-shot');
      expect(rig.meter.path, 'one-shot');
      expect(rig.meter.fallbackReason, contains('stalled'));
      expect(fake.gone, isTrue, reason: 'the stalled spotread was told to quit');
      expect(rig.oneShotCalls, hasLength(2));

      await rig.meter.read();
      expect(rig.startArgs, hasLength(1), reason: 'no second session in the same pass');
      expect(rig.oneShotCalls, hasLength(3));
      await rig.meter.close();
      expect(rig.logs.last, contains('fell back'));
    });

    test('a session that never shows its prompt falls back after the start timeout', () async {
      final fake = _FakeSpotread([white], prints: false);
      final rig = _Rig(oneShot: () => white, fake: fake);
      await rig.meter.read();
      expect(rig.meter.path, 'one-shot');
      expect(rig.meter.fallbackReason, contains('did not start'));
      expect(fake.gone, isTrue);
      await rig.meter.read();
      expect(rig.oneShotCalls, hasLength(2));
    });

    test('a self-check that differs by more than 1% Y or 0.002 xy keeps one call per reading', () async {
      final fake = _FakeSpotread([white.scale(1.02)]);
      final rig = _Rig(oneShot: () => white, fake: fake);
      await rig.meter.read();
      expect(rig.meter.path, 'one-shot');
      expect(rig.meter.fallbackReason, contains('mismatch'));
      expect(fake.gone, isTrue);

      expect(ArgyllMeter.sessionAgrees(white, white.scale(1.009)), isTrue);
      expect(ArgyllMeter.sessionAgrees(white, white.scale(1.011)), isFalse);
      expect(ArgyllMeter.sessionAgrees(white, Xyz.fromxyY(0.3127, 0.3290 + 0.0015, 100)), isTrue);
      expect(ArgyllMeter.sessionAgrees(white, Xyz.fromxyY(0.3127 + 0.0025, 0.3290, 100)), isFalse);
    });

    test('a failed session reading (spotread asks to retry) falls back at once', () async {
      final fake = _FakeSpotread([white], failWith: 'retry');
      final rig = _Rig(oneShot: () => white, fake: fake);
      await rig.meter.read();
      expect(rig.meter.path, 'one-shot');
      expect(rig.meter.fallbackReason, contains('give up'));
    });

    test('the self-check waits for a patch bright enough to judge', () async {
      var answer = Xyz.fromxyY(0.31, 0.33, 0.05);
      final fake = _FakeSpotread([white]);
      final rig = _Rig(oneShot: () => answer, fake: fake);
      await rig.meter.read();
      expect(rig.startArgs, isEmpty);
      answer = white;
      await rig.meter.read();
      expect(rig.startArgs, hasLength(1));
      expect(rig.meter.path, 'session');
      await rig.meter.close();
    });

    test('closing on cancel ends a reading in progress and starts no one-shot reading', () async {
      final fake = _FakeSpotread([white], stallAfter: 1);
      final rig = _Rig(oneShot: () => white, fake: fake, readTimeout: const Duration(seconds: 30));
      await rig.meter.read();
      expect(rig.meter.path, 'session');

      final pending = rig.meter.read();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final failed = expectLater(pending, throwsA(isA<MeterException>()));
      await rig.meter.close();
      await failed;
      expect(fake.writes.last, 'q\n');
      expect(fake.gone, isTrue);
      expect(rig.oneShotCalls, hasLength(1));
      // A second close is harmless.
      await rig.meter.close();
    });

    test('a meter without a starter (tests faking run only) never opens a session', () async {
      final rig = _Rig(oneShot: () => white);
      await rig.meter.read();
      await rig.meter.read();
      expect(rig.meter.path, 'one-shot');
      expect(rig.oneShotCalls, hasLength(2));
      await rig.meter.close();
      expect(rig.logs.last, contains('one spotread per reading'));
    });

    test('the simulated meter still reads and closes', () async {
      final meter = SimulatedMeter(delay: Duration.zero);
      meter.onPatch(const [1, 1, 1], 25);
      expect((await meter.read()).y, greaterThan(50));
      await meter.close();
    });
  });
}
