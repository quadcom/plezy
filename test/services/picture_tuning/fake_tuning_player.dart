import 'dart:async';

import 'package:plezy/mpv/mpv.dart';

/// A player that answers mpv property reads from [properties] and records every
/// write, with file-loaded and playback-restart events the test fires itself.
class FakeTuningPlayer implements Player {
  FakeTuningPlayer({Map<String, String>? properties}) : properties = properties ?? defaultProperties();

  static Map<String, String> defaultProperties() => {
    'current-vo': 'gpu-next',
    'video-params/gamma': 'pq',
    'target-peak': 'auto',
    'target-contrast': 'auto',
    'tone-mapping': 'auto',
    'brightness': '0',
    'hdr-contrast-recovery': '0.300000',
  };

  final Map<String, String> properties;
  final List<(String, String)> writes = [];

  final StreamController<void> fileLoadedController = StreamController<void>.broadcast();
  final StreamController<void> restartController = StreamController<void>.broadcast();

  Future<void> loadFile() async {
    fileLoadedController.add(null);
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> restart() async {
    restartController.add(null);
    await Future<void>.delayed(Duration.zero);
  }

  @override
  late final PlayerStreams streams = PlayerStreams(
    playing: const Stream.empty(),
    completed: const Stream.empty(),
    buffering: const Stream.empty(),
    position: const Stream.empty(),
    duration: const Stream.empty(),
    seekable: const Stream.empty(),
    buffer: const Stream.empty(),
    volume: const Stream.empty(),
    rate: const Stream.empty(),
    tracks: const Stream.empty(),
    track: const Stream.empty(),
    log: const Stream.empty(),
    error: const Stream.empty(),
    audioDevice: const Stream.empty(),
    audioDevices: const Stream.empty(),
    bufferRanges: const Stream.empty(),
    playbackRestart: restartController.stream,
    fileLoaded: fileLoadedController.stream,
    backendSwitched: const Stream.empty(),
  );

  @override
  String get playerType => 'mpv';

  @override
  Future<String?> getProperty(String name) async => properties[name];

  @override
  Future<void> setProperty(String name, String value) async {
    writes.add((name, value));
    properties[name] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
