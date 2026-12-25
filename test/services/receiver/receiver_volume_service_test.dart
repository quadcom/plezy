import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/services/receiver/eiscp.dart';
import 'package:plezy/services/receiver/receiver_volume_service.dart';
import 'package:plezy/services/settings_service.dart';

import '../../test_helpers/prefs.dart';
import 'eiscp_test.dart' show receiverPacket;

/// A pretend Onkyo on localhost: records each message, answers volume and
/// mute the way a receiver does.
class FakeReceiver {
  late final ServerSocket server;
  final messages = <String>[];
  final sockets = <Socket>[];
  int volume = 0x50;
  bool muted = false;
  int connections = 0;

  int get port => server.port;

  Future<void> start() async {
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((socket) {
      connections++;
      sockets.add(socket);
      final reader = EiscpReader();
      socket.listen((chunk) {
        for (final message in reader.add(chunk)) {
          messages.add(message);
          switch (message) {
            case 'MVLUP':
              volume++;
              socket.add(receiverPacket('MVL${volume.toRadixString(16).toUpperCase().padLeft(2, '0')}'));
            case 'MVLDOWN':
              volume--;
              socket.add(receiverPacket('MVL${volume.toRadixString(16).toUpperCase().padLeft(2, '0')}'));
            case 'MVLQSTN':
              socket.add(receiverPacket('MVL${volume.toRadixString(16).toUpperCase().padLeft(2, '0')}'));
            case 'AMTTG':
              muted = !muted;
              socket.add(receiverPacket(muted ? 'AMT01' : 'AMT00'));
            case 'AMTQSTN':
              socket.add(receiverPacket(muted ? 'AMT01' : 'AMT00'));
          }
        }
      }, onError: (_) {});
    });
  }

  Future<void> dropClients() async {
    for (final socket in sockets) {
      socket.destroy();
    }
    sockets.clear();
  }

  Future<void> stop() async {
    await dropClients();
    await server.close();
  }
}

Future<void> eventually(bool Function() condition, {Duration timeout = const Duration(seconds: 3)}) async {
  final end = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(end)) fail('condition not met in $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late ReceiverVolumeService service;
  final captures = <bool>[];
  final toasts = <String>[];

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
    LocaleSettings.setLocaleSync(AppLocale.en);
    captures.clear();
    toasts.clear();
    service = ReceiverVolumeService()
      ..setNativeCapture = (capture) async {
        captures.add(capture);
        return true;
      }
      ..showFailure = toasts.add
      ..shellRunning = (() async => true);
  });

  tearDown(() => service.reset());

  group('Keep Windows volume at 100%', () {
    late List<String> calls;
    late Map<String, Object> windows;
    setUp(() {
      calls = [];
      windows = {'volume': 10, 'muted': false};
      service
        ..debugForceWindows = true
        ..systemVolume = (action) async {
          calls.add(action);
          if (action == 'set:100') windows = {'volume': 100, 'muted': false};
          return Map<Object?, Object?>.from(windows);
        };
    });

    test('off (the default): Windows volume is never touched', () async {
      expect(SettingsService.instance.read(SettingsService.keepWindowsVolumeFull), isFalse);
      expect(await service.keepWindowsVolumeFull(), isFalse);
      await service.start();
      expect(calls, isEmpty);
    });

    test('on: start-up puts it back to 100%; already 100% and unmuted -> only a read', () async {
      await SettingsService.instance.write(SettingsService.keepWindowsVolumeFull, true);
      await service.start();
      expect(calls, ['get', 'set:100']);
      calls.clear();
      expect(await service.keepWindowsVolumeFull(), isFalse, reason: 'nothing drifted');
      expect(calls, ['get']);
    });

    test('on: a muted or lowered volume is restored (the playback-start / periodic check)', () async {
      await SettingsService.instance.write(SettingsService.keepWindowsVolumeFull, true);
      windows = {'volume': 100, 'muted': true};
      expect(await service.keepWindowsVolumeFull(), isTrue);
      windows = {'volume': 35, 'muted': false};
      expect(await service.keepWindowsVolumeFull(), isTrue);
      expect(calls, ['get', 'set:100', 'get', 'set:100']);
    });

    test('turning it on applies at once', () async {
      await service.start();
      expect(calls, isEmpty);
      await SettingsService.instance.write(SettingsService.keepWindowsVolumeFull, true);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(calls, ['get', 'set:100']);
    });
  });

  Future<void> turnOn(String host, int port) async {
    final settings = SettingsService.instance;
    await settings.write(SettingsService.receiverAddress, host);
    await settings.write(SettingsService.receiverPort, port);
    await settings.write(SettingsService.receiverVolumeEnabled, true);
    await service.applySettings();
  }

  group('off', () {
    test('by default: no capture, no connection, keys ignored', () async {
      var connects = 0;
      service.connect = (host, port, timeout) async {
        connects++;
        throw const SocketException('no');
      };
      await service.applySettings();
      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(service.active, isFalse);
      expect(captures, isEmpty);
      expect(connects, 0);
    });

    test('on without an address stays off', () async {
      await SettingsService.instance.write(SettingsService.receiverVolumeEnabled, true);
      await service.applySettings();
      expect(service.active, isFalse);
      expect(captures, isEmpty);
    });

    test('turning it off releases the keys', () async {
      service.connect = (host, port, timeout) => Completer<Socket>().future;
      await turnOn('192.0.2.40', 60128);
      await SettingsService.instance.write(SettingsService.receiverVolumeEnabled, false);
      await service.applySettings();
      expect(captures, [true, false]);
    });
  });

  group('with a receiver', () {
    late FakeReceiver receiver;

    setUp(() async {
      receiver = FakeReceiver();
      await receiver.start();
    });

    tearDown(() => receiver.stop());

    test('connects, asks the state, sends a step and shows the reply', () async {
      await turnOn('127.0.0.1', receiver.port);
      expect(captures, [true]);
      await eventually(() => receiver.messages.contains('MVLQSTN') && receiver.messages.contains('AMTQSTN'));
      await eventually(() => service.debugVolume == 0x50);
      expect(service.badge.value, isNull, reason: 'no badge without a button press');

      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
      service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.key);
      await eventually(() => service.badge.value?.volume == 0x51);
      expect(receiver.messages.where((m) => m == 'MVLUP'), hasLength(1));
      expect(receiver.connections, 1);
    });

    test('mute toggles and the badge says so', () async {
      await turnOn('127.0.0.1', receiver.port);
      service.handleKey(VolumeKey.mute, pressed: true, source: VolumeKeySource.appCommand);
      await eventually(() => service.badge.value?.muted == true);
      expect(receiver.messages, contains('AMTTG'));
    });

    test('no badge while another source has the screen', () async {
      await turnOn('127.0.0.1', receiver.port);
      service.away = true;
      service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.appCommand);
      await eventually(() => receiver.messages.contains('MVLDOWN'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(service.badge.value, isNull);
    });

    test('reconnects after the receiver drops the connection', () async {
      await turnOn('127.0.0.1', receiver.port);
      await eventually(() => service.connected);
      await receiver.dropClients();
      await eventually(() => receiver.connections == 2, timeout: const Duration(seconds: 4));
    });

    test('settings test reads the volume on its own connection', () async {
      final result = await service.test('127.0.0.1', receiver.port);
      expect(result.reached, isTrue);
      expect(result.volume, 0x50);
      expect(result.muted, isFalse);
      expect(service.connected, isFalse);
    });
  });

  test('settings test of a closed port says not reached', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    await server.close();
    final result = await service.test('127.0.0.1', port, timeout: const Duration(seconds: 1));
    expect(result.reached, isFalse);
  });

  test('a press with no receiver reachable shows one toast', () async {
    service.connect = (host, port, timeout) async => throw const SocketException('refused');
    await turnOn('192.0.2.40', 60128);
    service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.appCommand);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.appCommand);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(toasts, [t.receiverVolume.unreachable]);
  });

  group('presses (no network)', () {
    late List<String> sent;

    Future<void> setUpPresses(FakeAsync async) async {
      sent = [];
      service
        ..connect = ((host, port, timeout) => Completer<Socket>().future)
        ..clock = (() => DateTime(2026, 12, 22).add(async.elapsed))
        ..debugOnCommand = sent.add;
    }

    void turnOnSync(FakeAsync async) {
      unawaited(turnOn('192.0.2.40', 60128));
      async.flushMicrotasks();
      expect(service.active, isTrue);
      service.debugVolume = 0x50; // as if the receiver said 40.0
    }

    test('holding repeats every 150 ms after 400 ms, and stops on release', () {
      fakeAsync((async) {
        unawaited(setUpPresses(async));
        turnOnSync(async);
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
        async.elapse(const Duration(milliseconds: 399));
        expect(sent, [Eiscp.volumeUp]);
        async.elapse(const Duration(milliseconds: 1)); // 400: first repeat
        async.elapse(const Duration(milliseconds: 600)); // 4 more
        expect(sent, hasLength(6));
        // Windows' own auto-repeat of the held key changes nothing.
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
        service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.key);
        async.elapse(const Duration(seconds: 2));
        expect(sent, hasLength(6));
      });
    });

    test('a release that never comes stops after the repeat cap', () {
      fakeAsync((async) {
        unawaited(setUpPresses(async));
        turnOnSync(async);
        service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.key);
        async.elapse(const Duration(seconds: 30));
        expect(sent, hasLength(1 + 1 + ReceiverVolumeService.maxRepeats - 1));
        expect(sent.toSet(), {Eiscp.volumeDown});
      });
    });

    test('the same press from the key hook and the HID report counts once', () {
      fakeAsync((async) {
        unawaited(setUpPresses(async));
        turnOnSync(async);
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
        async.elapse(const Duration(milliseconds: 5));
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.hid);
        service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.hid);
        service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.key);
        async.elapse(const Duration(seconds: 1));
        expect(sent, [Eiscp.volumeUp]);
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.hid);
        service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.hid);
        async.elapse(const Duration(seconds: 1));
        expect(sent, hasLength(2), reason: 'a second, later press counts');
      });
    });

    // PLAN_SHA_107: the remote's Volume +/- reach Plezy only through its filter
    // driver, as "hid" presses with no Windows key twin.
    test('a held volume key from the driver alone repeats until it is released', () {
      fakeAsync((async) {
        unawaited(setUpPresses(async));
        turnOnSync(async);
        service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.hid);
        async.elapse(const Duration(seconds: 1));
        service.handleKey(VolumeKey.down, pressed: false, source: VolumeKeySource.hid);
        final held = sent.length;
        expect(held, greaterThan(1), reason: 'holding repeats');
        expect(sent.toSet(), {Eiscp.volumeDown});
        async.elapse(const Duration(seconds: 2));
        expect(sent, hasLength(held), reason: 'the release stops the repeat');
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.hid);
        service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.hid);
        async.elapse(const Duration(seconds: 1));
        expect(sent.last, Eiscp.volumeUp);
        expect(sent, hasLength(held + 1), reason: 'a tap is one step');
      });
    });

    test('mute does not repeat; commands are one step each', () {
      fakeAsync((async) {
        unawaited(setUpPresses(async));
        turnOnSync(async);
        service.handleKey(VolumeKey.mute, pressed: true, source: VolumeKeySource.key);
        async.elapse(const Duration(seconds: 2));
        service.handleKey(VolumeKey.mute, pressed: false, source: VolumeKeySource.key);
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.appCommand);
        async.elapse(const Duration(seconds: 2));
        expect(sent, [Eiscp.muteToggle, Eiscp.volumeUp]);
      });
    });

    test('a burst is spaced out and capped, never a flood', () {
      fakeAsync((async) {
        unawaited(setUpPresses(async));
        turnOnSync(async);
        final times = <Duration>[];
        service.debugOnCommand = (command) {
          sent.add(command);
          times.add(async.elapsed);
        };
        for (var i = 0; i < 12; i++) {
          service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.appCommand);
        }
        async.elapse(const Duration(seconds: 2));
        expect(sent, hasLength(1 + ReceiverVolumeService.maxQueued));
        for (var i = 1; i < times.length; i++) {
          expect(times[i] - times[i - 1], greaterThanOrEqualTo(ReceiverVolumeService.minGap));
        }
      });
    });
  });
  group('maximum volume', () {
    late FakeReceiver receiver;

    setUp(() async {
      receiver = FakeReceiver();
      await receiver.start();
    });

    tearDown(() => receiver.stop());

    test('defaults to 70 and is kept', () async {
      final settings = SettingsService.instance;
      expect(settings.read(SettingsService.receiverMaxVolume), 70);
      await settings.write(SettingsService.receiverMaxVolume, 55);
      SettingsService.resetForTesting();
      final again = await SettingsService.getInstance();
      expect(again.read(SettingsService.receiverMaxVolume), 55);
    });

    test('Up at the maximum is dropped and the badge says max; Down still goes', () async {
      receiver.volume = 140; // 70.0
      await turnOn('127.0.0.1', receiver.port);
      await eventually(() => service.debugVolume == 140);
      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.appCommand);
      await eventually(() => service.badge.value?.atMax == true);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(receiver.messages, isNot(contains('MVLUP')));
      expect(service.badge.value?.volume, 140);

      service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.appCommand);
      await eventually(() => receiver.messages.contains('MVLDOWN'));
      await eventually(() => service.debugVolume == 139);
    });

    test('a lower maximum from settings applies at once', () async {
      receiver.volume = 100; // 50.0
      await turnOn('127.0.0.1', receiver.port);
      await eventually(() => service.debugVolume == 100);
      await SettingsService.instance.write(SettingsService.receiverMaxVolume, 50);
      await service.applySettings();
      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.appCommand);
      await eventually(() => service.badge.value?.atMax == true);
      expect(receiver.messages, isNot(contains('MVLUP')));
    });

    test('with the level unknown, Up asks first and sends nothing', () {
      fakeAsync((async) {
        final sent = <String>[];
        service
          ..connect = ((host, port, timeout) => Completer<Socket>().future)
          ..clock = (() => DateTime(2026, 12, 22).add(async.elapsed))
          ..debugOnCommand = sent.add;
        unawaited(turnOn('192.0.2.40', 60128));
        async.flushMicrotasks();
        expect(service.debugVolume, isNull);
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
        async.elapse(const Duration(seconds: 1));
        service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.key);
        expect(sent, isNot(contains(Eiscp.volumeUp)));
        service.debugVolume = 0x50;
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.appCommand);
        async.elapse(const Duration(milliseconds: 200));
        expect(sent, contains(Eiscp.volumeUp));
      });
    });

    test('a long hold stops at the maximum, not past it', () {
      fakeAsync((async) {
        final sent = <String>[];
        service
          ..connect = ((host, port, timeout) => Completer<Socket>().future)
          ..clock = (() => DateTime(2026, 12, 22).add(async.elapsed))
          ..debugOnCommand = sent.add;
        unawaited(turnOn('192.0.2.40', 60128));
        async.flushMicrotasks();
        service.debugVolume = 134; // 67.0: three whole steps below 70
        service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
        async.elapse(const Duration(seconds: 5));
        expect(sent.where((c) => c == Eiscp.volumeUp), hasLength(3));
      });
    });
  });

  group('Windows volume when the Windows desktop is not running (kiosk)', () {
    late List<String> actions;
    late int level;
    late bool muted;

    setUp(() {
      actions = [];
      level = 40;
      muted = false;
      service
        ..shellRunning = (() async => false)
        ..systemVolume = (action) async {
          actions.add(action);
          if (action == 'up') level += 2;
          if (action == 'down') level -= 2;
          if (action == 'mute') muted = !muted;
          return {'volume': level, 'muted': muted};
        };
    });

    test('receiver off + no desktop: Plezy catches the keys and changes Windows volume', () async {
      await service.applySettings();
      expect(service.windowsMode, isTrue);
      expect(service.active, isFalse);
      expect(captures, [true]);
      service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.key);
      service.handleKey(VolumeKey.down, pressed: false, source: VolumeKeySource.key);
      await Future<void>.delayed(Duration.zero);
      expect(actions, ['down']);
      expect(service.badge.value?.percent, 38);
      expect(service.badge.value?.volume, isNull);
      service.handleKey(VolumeKey.mute, pressed: true, source: VolumeKeySource.hid);
      await Future<void>.delayed(Duration.zero);
      expect(actions, ['down', 'mute']);
      expect(service.badge.value?.muted, isTrue);
    });

    test('the same press from the hook and the remote counts once', () async {
      await service.applySettings();
      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.hid);
      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
      service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.hid);
      await Future<void>.delayed(Duration.zero);
      expect(actions, ['up']);
    });

    test('with the Windows desktop running the keys stay with Windows', () async {
      service.shellRunning = () async => true;
      await service.applySettings();
      expect(service.windowsMode, isFalse);
      expect(captures, isEmpty);
      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
      await Future<void>.delayed(Duration.zero);
      expect(actions, isEmpty);
    });

    test('the desktop starting later hands the keys back', () async {
      var shell = false;
      service.shellRunning = () async => shell;
      await service.applySettings();
      expect(service.windowsMode, isTrue);
      shell = true;
      await service.applySettings();
      expect(service.windowsMode, isFalse);
      expect(captures, [true, false]);
    });

    test('receiver chosen: volume goes to the receiver, not Windows', () async {
      service.connect = (host, port, timeout) => Completer<Socket>().future;
      await turnOn('192.0.2.40', 60128);
      expect(service.active, isTrue);
      expect(service.windowsMode, isFalse);
      service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.key);
      await Future<void>.delayed(Duration.zero);
      expect(actions, isEmpty);
    });

    test('no badge while another source has the screen', () async {
      await service.applySettings();
      service.away = true;
      service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.key);
      await Future<void>.delayed(Duration.zero);
      expect(actions, ['down']);
      expect(service.badge.value, isNull);
    });

    test('while a film plays the keys move the player volume, not Windows', () async {
      final film = _FakeFilm(volume: 50);
      service.playback = film;
      await service.applySettings();
      service.handleKey(VolumeKey.up, pressed: true, source: VolumeKeySource.key);
      service.handleKey(VolumeKey.up, pressed: false, source: VolumeKeySource.key);
      await Future<void>.delayed(Duration.zero);
      expect(actions, isEmpty);
      expect(film.volume, 52);
      expect(service.badge.value?.percent, 52);
      service.handleKey(VolumeKey.mute, pressed: true, source: VolumeKeySource.hid);
      await Future<void>.delayed(Duration.zero);
      expect(film.mutes, 1);
      expect(service.badge.value?.muted, isTrue);
    });

    test('with the sound passed through untouched the badge says the receiver controls it', () async {
      final film = _FakeFilm(volume: 50, bitstream: true);
      service.playback = film;
      await service.applySettings();
      service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.key);
      await Future<void>.delayed(Duration.zero);
      expect(film.volume, 50);
      expect(actions, isEmpty);
      expect(service.badge.value?.receiverControls, isTrue);
    });

    test('no film playing: Windows volume again', () async {
      service.playback = null;
      await service.applySettings();
      service.handleKey(VolumeKey.down, pressed: true, source: VolumeKeySource.key);
      await Future<void>.delayed(Duration.zero);
      expect(actions, ['down']);
    });
  });
}

class _FakeFilm implements PlaybackVolumeTarget {
  _FakeFilm({required this.volume, this.bitstream = false});

  @override
  double volume;
  final bool bitstream;
  int mutes = 0;
  double _beforeMute = 0;

  @override
  void adjust(double delta) => volume = (volume + delta).clamp(0, 100);

  @override
  void toggleMute() {
    mutes++;
    if (volume > 0) {
      _beforeMute = volume;
      volume = 0;
    } else {
      volume = _beforeMute;
    }
  }

  @override
  Future<bool> bitstreaming() async => bitstream;
}
