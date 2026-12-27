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
import 'package:plezy/services/offline_watch_sync_service.dart';
import 'package:plezy/services/playback_coordinator.dart';
import 'package:plezy/services/playback_initialization_types.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/services/transcode_start_position.dart';
import 'package:plezy/utils/video_player_navigation.dart';
import 'package:plezy/widgets/video_controls/video_controls.dart';
import 'package:provider/provider.dart';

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
    // The fake client isn't a JellyfinClient; act as a server that takes the hint.
    debugTranscodeStartHintOverride = (_) async => true;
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
  }) async {
    final fakePlayer = _OpenPlayer(position: position);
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
      expect(player.properties['cache-pause-wait'], '${transcodeCachePauseWait.inSeconds}');
      expect(player.properties['network-timeout'], '20');
    });
  });
}

Future<GlobalKey<VideoPlayerScreenState>> _pushScreen(
  WidgetTester tester, {
  required AppDatabase db,
  required _OpenPlayer fakePlayer,
  required _OpenClient client,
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
        selectedQualityPreset: TranscodeQualityPreset.original,
        selectedAudioStreamId: 1,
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

class _OpenPlayer extends FakeSyncPlayer {
  _OpenPlayer({required super.position}) : super(playing: true, duration: const Duration(minutes: 140));

  final opened = <Media>[];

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
    setPosition(media.start ?? Duration.zero);
    emitPlaying(play);
    emitFileStarted();
    emitPlaybackRestart();
  }

  @override
  Future<void> selectSubtitleTrack(SubtitleTrack track) async {}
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
