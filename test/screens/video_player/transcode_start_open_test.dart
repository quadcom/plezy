import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plezy/database/app_database.dart';
import 'package:plezy/media/ids.dart';
import 'package:plezy/media/media_backend.dart';
import 'package:plezy/media/media_server_client.dart';
import 'package:plezy/media/server_capabilities.dart';
import 'package:plezy/models/transcode_quality_preset.dart';
import 'package:plezy/mpv/mpv.dart';
import 'package:plezy/providers/account_preferences_controller.dart';
import 'package:plezy/providers/multi_server_provider.dart';
import 'package:plezy/providers/offline_mode_provider.dart';
import 'package:plezy/providers/playback_state_provider.dart';
import 'package:plezy/screens/video_player_screen.dart';
import 'package:plezy/services/download_storage_service.dart';
import 'package:plezy/services/jellyfin_client.dart';
import 'package:plezy/services/offline_watch_sync_service.dart';
import 'package:plezy/services/playback_coordinator.dart';
import 'package:plezy/services/playback_initialization_types.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/services/transcode_start_position.dart';
import 'package:plezy/utils/video_player_navigation.dart';
import 'package:plezy/widgets/video_controls/video_controls.dart';
import 'package:provider/provider.dart';

import '../../test_helpers/backend_client_fixtures.dart';
import '../../test_helpers/http_fixtures.dart';
import '../../test_helpers/io_fakes.dart';
import '../../test_helpers/media_items.dart';
import '../../test_helpers/mock_player_channels.dart';
import '../../test_helpers/multi_server_fixtures.dart';
import '../../test_helpers/playback_report_fakes.dart';
import '../../test_helpers/prefs.dart';
import '../../test_helpers/subtitle_fonts.dart';
import '../../test_helpers/watch_together_fakes.dart';

/// PLAN_SHA_115: a converted (transcoded) open starts where it means to. The
/// player is opened with `start=<pos>` and no seek after the load; the master
/// playlist URL carries PlezyStartTicks (never StartTimeTicks) so the server's
/// first ffmpeg can start there; and the HLS fetches ride out a transcode
/// swap's 404s instead of ending the stream.
///
/// Amendment 1 (2-second starts): a converted start buffers 2 s, and only once
/// it moves does a stall refill 4 s again; and on Android mpv a same-film
/// source switch skips the first-frame display hold once this screen already
/// negotiated the film's display.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmpRoot;
  late PathProviderPlatform previousPathProvider;
  late AppDatabase db;

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    DownloadStorageService.resetForTesting();
    await SettingsService.getInstance();
    tmpRoot = await Directory.systemTemp.createTemp('transcode_start_open_test_');
    previousPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = FakePathProvider(tmpRoot);
    installFakeSubtitleFonts();
    await DownloadStorageService.instance.initialize(SettingsService.instance);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    // The fake client isn't a JellyfinClient; act as a server that takes the
    // hint, but only when the open really names a server.
    debugTranscodeStartHintOverride = (client) async => client != null;
  });

  tearDown(() async {
    debugTranscodeStartHintOverride = null;
    await db.close();
    DownloadStorageService.resetForTesting();
    SettingsService.resetForTesting();
    PathProviderPlatform.instance = previousPathProvider;
    if (await tmpRoot.exists()) {
      await tmpRoot.delete(recursive: true);
    }
  });

  Future<PlaybackSourceChangeOutcome> switchSource(
    WidgetTester tester,
    GlobalKey<VideoPlayerScreenState> key, {
    int? newAudioStreamId,
    TranscodeQualityPreset? newPreset,
  }) async {
    PlaybackSourceChangeOutcome? outcome;
    final switching = key.currentState!
        .debugSwitchPlaybackSourceForTesting(newAudioStreamId: newAudioStreamId, newPreset: newPreset)
        .then((value) => outcome = value);
    for (var i = 0; i < 400 && outcome == null; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (outcome == null) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
      }
    }
    await switching;
    return outcome!;
  }

  Future<void> runWithScreen(
    WidgetTester tester,
    Future<void> Function(GlobalKey<VideoPlayerScreenState> key, _OpenPlayer player, _OpenClient client) body, {
    required bool transcodes,
    Duration position = const Duration(minutes: 91, seconds: 40),
    _OpenPlayer Function(Duration position)? makePlayer,
  }) async {
    final fakePlayer = makePlayer?.call(position) ?? _OpenPlayer(position: position);
    final client = _OpenClient(transcodes: transcodes);
    await withMockPlayerChannels(
      methodChannelName: 'com.plezy/mpv_player',
      eventChannelName: 'com.plezy/mpv_player/events',
      testBody: () async {
        final key = await _pushScreen(tester, db: db, fakePlayer: fakePlayer, client: client);
        await body(key, fakePlayer, client);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  }

  testWidgets('without the server\'s hls-start-hint feature no PlezyStartTicks is sent, but start= still is', (
    tester,
  ) async {
    debugTranscodeStartHintOverride = null;
    await runWithScreen(transcodes: true, tester, (key, player, client) async {
      await switchSource(tester, key, newPreset: TranscodeQualityPreset.p1080_8mbps);
      final media = player.opened.single;
      expect(media.start, const Duration(minutes: 91, seconds: 40));
      expect(Uri.parse(media.uri).queryParameters.containsKey(plezyStartTicksParam), isFalse);
    });
  });

  testWidgets('a fresh start at a resume point asks its own server and sends PlezyStartTicks', (tester) async {
    // No override: the real check, against a real client's /System/Info/Public.
    debugTranscodeStartHintOverride = null;
    const position = Duration(hours: 1, minutes: 56, seconds: 21);
    final paths = <String>[];
    final client = _hintServer(paths);
    final fakePlayer = _OpenPlayer(position: Duration.zero);
    await withMockPlayerChannels(
      methodChannelName: 'com.plezy/mpv_player',
      eventChannelName: 'com.plezy/mpv_player/events',
      testBody: () async {
        final key = await _pushScreen(
          tester,
          db: db,
          fakePlayer: fakePlayer,
          client: client,
          preset: TranscodeQualityPreset.p1080_8mbps,
          initialPosition: position,
        );
        unawaited(key.currentState!.debugStartPlaybackForTesting());
        for (var i = 0; i < 400 && fakePlayer.opened.isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
        }

        expect(fakePlayer.opened, hasLength(1));
        final media = fakePlayer.opened.single;
        final uri = Uri.parse(media.uri);
        expect(uri.path, '/Videos/pick/master.m3u8');
        expect(media.start, position);
        expect(uri.queryParameters[plezyStartTicksParam], '${position.inMilliseconds * 10_000}');
        expect(paths, contains('/System/Info/Public'));

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  });

  testWidgets('a quality switch opens the converted stream at the playhead with PlezyStartTicks and no seek', (
    tester,
  ) async {
    await runWithScreen(transcodes: true, tester, (key, player, client) async {
      player.commandLog.clear();
      expect(
        await switchSource(tester, key, newPreset: TranscodeQualityPreset.p1080_8mbps),
        PlaybackSourceChangeOutcome.applied,
      );

      expect(player.opened, hasLength(1));
      final media = player.opened.single;
      expect(media.start, const Duration(minutes: 91, seconds: 40), reason: 'mpv opens with start=<pos>');
      final uri = Uri.parse(media.uri);
      expect(uri.path, '/Videos/pick/master.m3u8');
      expect(uri.queryParameters[plezyStartTicksParam], '${(91 * 60 + 40) * 1000 * 10_000}');
      expect(uri.queryParameters.containsKey('StartTimeTicks'), isFalse);
      expect(uri.queryParameters['ApiKey'], 'secret', reason: 'the rest of the URL is kept');
      expect(
        player.commandLog.where((command) => command.startsWith('seek')),
        isEmpty,
        reason: 'a second seek would restart the server transcode',
      );

      // The resolve was asked for the same position.
      expect(client.requests.last.metadata.viewOffsetMs, (91 * 60 + 40) * 1000);
    });
  });

  testWidgets('an audio switch on a converted stream also names the playhead', (tester) async {
    await runWithScreen(transcodes: true, position: const Duration(minutes: 2), tester, (key, player, client) async {
      expect(await switchSource(tester, key, newAudioStreamId: 2), PlaybackSourceChangeOutcome.applied);
      final uri = Uri.parse(player.opened.last.uri);
      expect(uri.queryParameters[plezyStartTicksParam], '${120_000 * 10_000}');
      expect(player.opened.last.start, const Duration(minutes: 2));
    });
  });

  testWidgets('a converted open at 0:00 carries no PlezyStartTicks', (tester) async {
    await runWithScreen(transcodes: true, position: Duration.zero, tester, (key, player, client) async {
      await switchSource(tester, key, newPreset: TranscodeQualityPreset.p720_2mbps);
      final uri = Uri.parse(player.opened.last.uri);
      expect(uri.queryParameters.containsKey(plezyStartTicksParam), isFalse);
      expect(uri.queryParameters.containsKey('StartTimeTicks'), isFalse);
    });
  });

  testWidgets('a direct play never carries PlezyStartTicks, and keeps the plain network options', (tester) async {
    await runWithScreen(transcodes: false, tester, (key, player, client) async {
      await switchSource(tester, key, newAudioStreamId: 2);
      final media = player.opened.last;
      expect(media.uri, isNot(contains(plezyStartTicksParam)));
      expect(media.start, const Duration(minutes: 91, seconds: 40));
      expect(player.properties['demuxer-lavf-o'], '');
    });
  });

  testWidgets('a converted stream retries HTTP errors on its init file and segments for a few seconds', (tester) async {
    await runWithScreen(transcodes: true, tester, (key, player, client) async {
      await switchSource(tester, key, newPreset: TranscodeQualityPreset.p1080_8mbps);
      final options = player.properties['demuxer-lavf-o'];
      expect(options, transcodeDemuxerLavfOptions);
      expect(options, contains('reconnect=1'));
      expect(options, contains('reconnect_streamed=1'));
      expect(options, contains('reconnect_on_network_error=1'));
      // mpv's %len% quoting keeps the comma inside the value.
      expect(options, contains('reconnect_on_http_error=%7%4xx,5xx'));
      expect(options, contains('reconnect_delay_max=4'));
      expect(player.properties['network-timeout'], '20');
    });
  });

  group('2 s start pre-buffer (Amendment 1)', () {
    testWidgets('a converted start buffers 2 s; once it moves, a stall refills 4 s again', (tester) async {
      await runWithScreen(transcodes: true, makePlayer: (position) => _LiveOpenPlayer(position: position), tester, (
        key,
        fake,
        client,
      ) async {
        final player = fake as _LiveOpenPlayer;
        await switchSource(tester, key, newPreset: TranscodeQualityPreset.p1080_8mbps);
        expect(player.properties['cache-pause-initial'], 'yes');
        expect(player.properties['cache-pause-wait'], '${transcodeStartCachePauseWait.inSeconds}');
        expect(transcodeStartCachePauseWait, const Duration(seconds: 2));

        // The first frame alone does not raise it: mpv shows that frame while
        // still paused for the cache, and reads the wait live.
        player.emitPlaying(true);
        player.movePosition(const Duration(minutes: 91, seconds: 40, milliseconds: 400));
        await tester.pump();
        expect(player.properties['cache-pause-wait'], '2');

        player.movePosition(const Duration(minutes: 91, seconds: 41, milliseconds: 200));
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }
        expect(player.properties['cache-pause-wait'], '${transcodeCachePauseWait.inSeconds}');
      });
    });

    test('the stall refill goes back to 4 s only while the start value is still in place', () async {
      final player = _PropertyPlayer();
      player.properties['cache-pause-wait'] = '2.000000';
      expect(await restoreTranscodeStallRefill(player), isTrue);
      expect(player.properties['cache-pause-wait'], '4');

      // The Watch Together host set its own refill since: left alone.
      player.properties['cache-pause-wait'] = '5';
      expect(await restoreTranscodeStallRefill(player), isFalse);
      expect(player.properties['cache-pause-wait'], '5');
      await player.dispose();
    });

    test('a newer open keeps its own start value', () async {
      final player = _PropertyPlayer();
      player.properties['cache-pause-wait'] = '2';
      expect(await restoreTranscodeStallRefill(player, isCurrent: () => false), isFalse);
      expect(player.properties['cache-pause-wait'], '2');
      await player.dispose();
    });
  });

  group('same-film source switch on Android mpv (Amendment 1)', () {
    testWidgets('the first switch measures at the first frame; the next one of the same film opens without the hold', (
      tester,
    ) async {
      await SettingsService.instance.write(SettingsService.matchContentFrameRate, true);
      await runWithScreen(
        transcodes: true,
        makePlayer: (position) => _LiveOpenPlayer(position: position, mpvCore: true),
        tester,
        (key, fake, client) async {
          final player = fake as _LiveOpenPlayer;
          expect(
            await switchSource(tester, key, newPreset: TranscodeQualityPreset.p1080_8mbps),
            PlaybackSourceChangeOutcome.applied,
          );
          expect(player.playFlags.last, isFalse, reason: 'the first negotiation opens paused behind the hold');
          expect(
            player.propertyReads,
            contains('video-dec-params/w'),
            reason: 'the display is measured once the first frame shows',
          );

          player.propertyReads.clear();
          expect(
            await switchSource(tester, key, newPreset: TranscodeQualityPreset.p720_2mbps),
            PlaybackSourceChangeOutcome.applied,
          );
          expect(
            player.propertyReads,
            isNot(contains('video-dec-params/w')),
            reason: 'the display already runs at this film\'s rate: no measurement window',
          );
        },
      );
    });

    testWidgets('without display matching nothing is held or measured', (tester) async {
      await SettingsService.instance.write(SettingsService.matchContentFrameRate, false);
      await runWithScreen(
        transcodes: true,
        makePlayer: (position) => _LiveOpenPlayer(position: position, mpvCore: true),
        tester,
        (key, fake, client) async {
          final player = fake as _LiveOpenPlayer;
          await switchSource(tester, key, newPreset: TranscodeQualityPreset.p1080_8mbps);
          expect(player.propertyReads, isNot(contains('video-dec-params/w')));
        },
      );
    });
  });
}

Future<GlobalKey<VideoPlayerScreenState>> _pushScreen(
  WidgetTester tester, {
  required AppDatabase db,
  required _OpenPlayer fakePlayer,
  required MediaServerClient client,
  TranscodeQualityPreset preset = TranscodeQualityPreset.original,
  Duration? initialPosition,
}) async {
  final multi = testMultiServer(clients: [client]);
  final offlineWatch = OfflineWatchSyncService(database: db, serverManager: multi.manager);
  final offlineMode = OfflineModeProvider(multi.manager);
  final accountPreferences = AccountPreferencesController();
  final initializationHold = Completer<void>();
  Future<void> holdInitialization() => initializationHold.future;
  PlaybackCoordinator.instance.registerMiniVideo(stop: holdInitialization);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    PlaybackCoordinator.instance.unregisterMiniVideo(holdInitialization);
    initializationHold.complete();
    await tester.pump();
    offlineWatch.dispose();
    offlineMode.dispose();
    accountPreferences.dispose();
    await fakePlayer.dispose();
  });
  final navigator = GlobalKey<NavigatorState>();
  final key = GlobalKey<VideoPlayerScreenState>();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlaybackStateProvider()),
        ChangeNotifierProvider<MultiServerProvider>.value(value: multi.provider),
        ChangeNotifierProvider<OfflineWatchSyncService>.value(value: offlineWatch),
        ChangeNotifierProvider<OfflineModeProvider>.value(value: offlineMode),
        ChangeNotifierProvider<AccountPreferencesController>.value(value: accountPreferences),
        Provider<AppDatabase>.value(value: db),
      ],
      child: MaterialApp(
        navigatorKey: navigator,
        home: const Scaffold(body: Text('Browse')),
      ),
    ),
  );
  unawaited(
    VideoPlayerRoute(
      builder: (_) => VideoPlayerScreen(
        key: key,
        metadata: testMediaItem(id: 'pick', serverId: 'srv-1', backend: MediaBackend.jellyfin),
        selectedQualityPreset: preset,
        selectedAudioStreamId: 1,
        initialPosition: initialPosition,
      ),
    ).push(navigator.currentState!),
  );
  await tester.pump();
  key.currentState!.player = fakePlayer;
  await key.currentState!.debugWirePlayerStreamsForTesting();
  fakePlayer.emitPlaybackRestart();
  await tester.pump();
  return key;
}

/// A PlezyFin server that lists `hls-start-hint` and converts what it is asked.
JellyfinClient _hintServer(List<String> paths) {
  const source = {
    'Id': 'src-1',
    'Container': 'mkv',
    'RunTimeTicks': 84000000000,
    'SupportsDirectPlay': false,
    'SupportsDirectStream': false,
    'SupportsTranscoding': true,
    'MediaStreams': [
      {'Type': 'Video', 'Index': 0, 'Codec': 'hevc', 'Width': 3840, 'Height': 2160},
      {'Type': 'Audio', 'Index': 1, 'Codec': 'aac', 'Language': 'eng', 'Channels': 6},
    ],
  };
  final client = testJellyfinClient(
    handler: (request) async {
      final path = request.url.path;
      paths.add(path);
      if (path == '/System/Info/Public') {
        return jsonResponse({
          'Id': 'srv-1',
          'PlezyFinVersion': '3',
          'PlezyFinFeatures': [transcodeStartHintFeature],
        });
      }
      if (path.endsWith('/PlaybackInfo')) {
        return jsonResponse({
          'PlaySessionId': 'ps-1',
          'MediaSources': [
            {...source, 'TranscodingUrl': '/Videos/pick/master.m3u8?MediaSourceId=src-1&PlaySessionId=ps-1'},
          ],
        });
      }
      if (path.endsWith('/Items/pick')) {
        return jsonResponse({
          'Id': 'pick',
          'Name': 'Pick',
          'Type': 'Movie',
          'RunTimeTicks': 84000000000,
          'MediaSources': [source],
        });
      }
      return jsonResponse(<String, Object?>{});
    },
  );
  addTearDown(client.close);
  return client;
}

class _OpenPlayer extends FakeSyncPlayer {
  _OpenPlayer({required super.position}) : super(playing: true, duration: const Duration(minutes: 140));

  final opened = <Media>[];
  final playFlags = <bool>[];

  @override
  Future<void> stop() async {
    emitPlaying(false);
  }

  @override
  bool get needsDecoderRefreshAfterDisplaySwitch => false;

  @override
  Future<String?> getProperty(String name) async => null;

  @override
  Future<void> updateFrame() async {}

  @override
  Future<void> awaitDisplayModeSwitch({int extraDelayMs = 0}) async {}

  @override
  Future<bool> requestAudioFocus() async => true;

  @override
  Future<void> open(
    Media media, {
    bool play = true,
    bool isLive = false,
    List<SubtitleTrack>? externalSubtitles,
    Duration? timelineDuration,
  }) async {
    opened.add(media);
    playFlags.add(play);
    setPosition(media.start ?? Duration.zero);
    emitPlaying(play);
    emitFileStarted();
    emitPlaybackRestart();
  }

  @override
  Future<void> selectSubtitleTrack(SubtitleTrack track) async {}
}

/// An [_OpenPlayer] whose open outcome sees the load through to a first
/// frame (its load streams stay open, as a live player's do), whose playhead
/// can be moved, and which answers `cache-pause-wait` from what was set.
/// [mpvCore] makes it the Android mpv core, which negotiates the display at
/// the first frame.
class _LiveOpenPlayer extends _OpenPlayer {
  _LiveOpenPlayer({required super.position, this.mpvCore = false});

  final bool mpvCore;
  final propertyReads = <String>[];
  final _positionController = StreamController<Duration>.broadcast();
  final _fileLoadedController = StreamController<void>.broadcast();
  final _fileLoadFailedController = StreamController<void>.broadcast();
  final _primaryMediaReadyController = StreamController<void>.broadcast();

  void movePosition(Duration position) {
    setPosition(position);
    _positionController.add(position);
  }

  @override
  bool get needsDecoderRefreshAfterDisplaySwitch => mpvCore;

  @override
  Future<String?> getProperty(String name) async {
    propertyReads.add(name);
    return switch (name) {
      'cache-pause-wait' => properties[name],
      // A decoded frame is there at once; no frame-step window (no time-pos).
      'video-dec-params/w' => '1920',
      _ => null,
    };
  }

  @override
  PlayerStreams get streams {
    final base = super.streams;
    return PlayerStreams(
      playing: base.playing,
      completed: base.completed,
      buffering: base.buffering,
      position: _positionController.stream,
      duration: base.duration,
      seekable: base.seekable,
      buffer: base.buffer,
      volume: base.volume,
      rate: base.rate,
      tracks: base.tracks,
      track: base.track,
      log: base.log,
      error: base.error,
      audioDevice: base.audioDevice,
      audioDevices: base.audioDevices,
      bufferRanges: base.bufferRanges,
      playbackRestart: base.playbackRestart,
      fileStarted: base.fileStarted,
      fileLoaded: _fileLoadedController.stream,
      fileLoadFailed: _fileLoadFailedController.stream,
      primaryMediaReady: _primaryMediaReadyController.stream,
      backendSwitched: base.backendSwitched,
    );
  }

  @override
  Future<void> dispose({bool preserveDisplayMode = false}) async {
    if (!disposed) {
      await _positionController.close();
      await _fileLoadedController.close();
      await _fileLoadFailedController.close();
      await _primaryMediaReadyController.close();
    }
    await super.dispose(preserveDisplayMode: preserveDisplayMode);
  }
}

/// Reads back what was set, as mpv does.
class _PropertyPlayer extends FakeSyncPlayer {
  @override
  Future<String?> getProperty(String name) async => properties[name];
}

/// Answers every playback request with a converted master playlist (or a
/// direct stream), the way PlezyFin's negotiation does.
class _OpenClient with PlaybackReportRecorder implements MediaServerClient {
  _OpenClient({required this.transcodes});

  final bool transcodes;
  final requests = <PlaybackInitializationOptions>[];

  @override
  ServerId get serverId => ServerId('srv-1');
  @override
  String get serverName => 'Server';
  @override
  MediaBackend get backend => MediaBackend.jellyfin;
  @override
  ServerCapabilities get capabilities => ServerCapabilities.jellyfin;
  @override
  double get watchedThreshold => 0.9;
  @override
  bool get marksWatchedOnPlaybackStopped => true;
  @override
  Map<String, String> get streamHeaders => const {};

  @override
  Future<PlaybackInitializationResult> getPlaybackInitialization(PlaybackInitializationOptions options) async {
    requests.add(options);
    final id = options.metadata.id;
    return PlaybackInitializationResult(
      availableVersions: const [],
      activeAudioStreamId: options.selectedAudioStreamId,
      isTranscoding: transcodes,
      playMethod: transcodes ? 'Transcode' : 'DirectPlay',
      videoUrl: transcodes
          ? 'https://jf.example/Videos/$id/master.m3u8?MediaSourceId=src-1&PlaySessionId=ps-1&ApiKey=secret'
          : 'https://jf.example/Videos/$id/stream?Static=true&MediaSourceId=src-1&ApiKey=secret',
    );
  }

  @override
  Future<void> onPlaybackReport(PlaybackReportCall call) async {}

  @override
  void close() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
