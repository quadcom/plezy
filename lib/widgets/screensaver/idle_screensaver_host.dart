import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../main.dart' show rootNavigatorKey;
import '../../media/ids.dart';
import '../../media/library_query.dart';
import '../../media/media_filter.dart';
import '../../media/media_hub.dart';
import '../../media/media_item.dart';
import '../../media/media_kind.dart';
import '../../providers/discover_provider.dart';
import '../../providers/hidden_libraries_provider.dart';
import '../../providers/libraries_provider.dart';
import '../../providers/multi_server_provider.dart';
import '../../screens/media_detail_screen.dart' show mediaDetailRoute;
import '../../services/device_performance.dart';
import '../../services/idle_screensaver_pool.dart';
import '../../services/jellyfin_client.dart' show JellyfinClient, ScreensaverStillsStatus;
import '../../services/settings_service.dart';
import '../../utils/app_logger.dart';
import '../../utils/platform_detector.dart';
import 'idle_screensaver.dart';
import 'idle_screensaver_controller.dart';
import 'idle_screensaver_inhibit.dart';

/// Tracks the top route of the profile navigator, so the idle screensaver
/// (PLAN_SHA_103) can tell when a dialog, menu or sheet is open.
class IdleScreensaverRouteTracker extends NavigatorObserver {
  Route<dynamic>? top;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => top = route;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (identical(top, route)) top = previousRoute;
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (identical(top, route)) top = previousRoute;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (identical(top, oldRoute)) top = newRoute;
  }
}

/// How long each film stays on the idle screensaver.
const Duration idleScreensaverFilmTime = Duration(seconds: 30);

/// The idle screensaver's wiring (PLAN_SHA_103), mounted once over the profile
/// navigator: notices input anywhere (keys and pointers, without taking them),
/// decides when it may show, gathers the films once per showing, loads one
/// film at a time and opens a film's page on OK.
class IdleScreensaverHost extends StatefulWidget {
  const IdleScreensaverHost({super.key, required this.navigatorKey, required this.routes});

  final GlobalKey<NavigatorState> navigatorKey;
  final IdleScreensaverRouteTracker routes;

  /// True once the screensaver has faded in and covers the screen; the page
  /// under it sleeps meanwhile (ScreensaverCover in the profile navigator).
  static final ValueNotifier<bool> covering = ValueNotifier<bool>(false);

  /// How long the screensaver's fade-in takes before it fully covers the page.
  static const Duration coverAfter = Duration(milliseconds: 1200);

  @override
  State<IdleScreensaverHost> createState() => _IdleScreensaverHostState();
}

class _IdleScreensaverHostState extends State<IdleScreensaverHost> with WidgetsBindingObserver {
  late final IdleScreensaverController _controller;

  /// Random unwatched films, fetched once and kept for the app session (renewed
  /// after [_randomMaxAge]).
  List<MediaItem>? _randomUnwatched;
  DateTime? _randomFetchedAt;
  static const _randomMaxAge = Duration(hours: 6);

  /// Per showing.
  IdleScreensaverCursor? _cursor;
  final Map<String, IdleScreensaverFilm> _loaded = {};
  IdleScreensaverFilm? _film;
  Timer? _filmTimer;
  Timer? _coverTimer;
  int _session = 0;

  @override
  void initState() {
    super.initState();
    _controller = IdleScreensaverController(delay: _delay, blocked: _blocked, blackAfter: _blackAfter);
    _controller.addListener(_onShowingChanged);
    _controller.black.addListener(_onBlackChanged);
    HardwareKeyboard.instance.addHandler(_onKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    IdleScreensaverInhibitor.holders.addListener(_onInhibitorsChanged);
    WidgetsBinding.instance.addObserver(this);
    _controller.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    IdleScreensaverInhibitor.holders.removeListener(_onInhibitorsChanged);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _coverTimer?.cancel();
    IdleScreensaverHost.covering.value = false;
    _endSession();
    _controller.removeListener(_onShowingChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _controller.noteActivity();
  }

  // --- when ---

  Duration? _delay() {
    final settings = SettingsService.instanceOrNull;
    if (settings == null) return null;
    return settings
        .read(SettingsService.idleScreensaverDelay)
        .resolve(bigScreen: PlatformDetector.isTV() || PlatformDetector.isDesktopOS());
  }

  Duration? _blackAfter() => SettingsService.instanceOrNull?.read(SettingsService.idleScreensaverBlackAfter).resolve();

  /// Never over the player, calibration or the Old School guide (they hold the
  /// inhibitor), with no server (plan 101's card stays), over a dialog, menu or
  /// sheet, while typing, or while the app is hidden.
  bool _blocked() {
    if (!mounted) return true;
    if (IdleScreensaverInhibitor.isInhibited) return true;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle == AppLifecycleState.hidden ||
        lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.detached) {
      return true;
    }
    final servers = context.read<MultiServerProvider?>();
    if (servers == null || !servers.hasConnectedServers) return true;
    if (widget.routes.top is PopupRoute) return true;
    if (rootNavigatorKey.currentState?.canPop() ?? false) return true;
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext != null && focusContext.findAncestorStateOfType<EditableTextState>() != null) return true;
    return false;
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) _controller.noteActivity();
    return false;
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerSignalEvent || event is PointerPanZoomStartEvent) {
      _controller.noteActivity();
    } else if (event is PointerHoverEvent || event is PointerMoveEvent) {
      if (event.delta.distance > 0.5) _controller.noteActivity();
    }
  }

  void _onInhibitorsChanged() {
    // Leaving the player or calibration starts a fresh wait.
    _controller.noteActivity();
  }

  // --- what ---

  void _onShowingChanged() {
    _coverTimer?.cancel();
    if (_controller.value) {
      _coverTimer = Timer(IdleScreensaverHost.coverAfter, () {
        if (mounted && _controller.value) IdleScreensaverHost.covering.value = true;
      });
      unawaited(_beginSession());
    } else {
      IdleScreensaverHost.covering.value = false;
      _endSession();
    }
    if (mounted) setState(() {});
  }

  void _onBlackChanged() {
    if (_controller.black.value) {
      // Black: stop cycling, fetch nothing more.
      _filmTimer?.cancel();
      _filmTimer = null;
    }
    if (mounted) setState(() {});
  }

  Future<void> _beginSession() async {
    final session = ++_session;
    final discover = context.read<DiscoverProvider?>();
    final hidden = context.read<HiddenLibrariesProvider?>()?.hiddenLibraryKeys ?? const <String>{};
    final recent = <MediaItem>[
      for (final hub in discover?.hubs ?? const <MediaHub>[])
        if ((hub.identifier ?? hub.id).endsWith('.recent')) ...hub.items,
    ];
    final random = await _loadRandomUnwatched(hidden);
    if (!mounted || session != _session || !_controller.value) return;
    final pool = buildIdleScreensaverPool(
      continueWatching: discover?.resumeItems ?? const [],
      recentlyAdded: recent,
      randomUnwatched: random,
      hiddenLibraryKeys: hidden,
    );
    appLogger.d('Idle screensaver: ${pool.length} films');
    _cursor = IdleScreensaverCursor(pool);
    await _showNext(session);
  }

  void _endSession() {
    _session++;
    _filmTimer?.cancel();
    _filmTimer = null;
    _cursor = null;
    _film = null;
    for (final film in _loaded.values) {
      film.frames?.dispose();
    }
    _loaded.clear();
  }

  Future<void> _showNext(int session) async {
    final item = _cursor?.next();
    if (item == null) return;
    final film = await _loadFilm(item);
    if (!mounted || session != _session || !_controller.value || _controller.black.value) return;
    setState(() => _film = film);
    _filmTimer?.cancel();
    if ((_cursor?.length ?? 0) > 1) {
      _filmTimer = Timer(idleScreensaverFilmTime, () => unawaited(_showNext(session)));
    }
  }

  /// One film's details and frames: one item request and, when drawn, one
  /// trick-play sheet from the first quarter. Kept for the showing, so a pool
  /// that wraps round costs nothing more.
  Future<IdleScreensaverFilm> _loadFilm(MediaItem item) async {
    final cached = _loaded[item.globalKey];
    if (cached != null) return cached;
    var shown = item;
    var film = IdleScreensaverFilm(item: item);
    final serverId = item.serverId;
    final client = serverId == null
        ? null
        : context.read<MultiServerProvider?>()?.getClientForServer(ServerId(serverId));
    if (client != null) {
      try {
        final full = await client.fetchItem(item.id).timeout(const Duration(seconds: 10));
        if (full != null) shown = full;
        if (!DevicePerformance.isReduced) {
          final source = await client.fetchCachedMediaSourceInfo(item.id);
          final frames = source == null
              ? null
              : await client.createScrubPreviewSource(
                  item: shown,
                  mediaSource: source,
                  targetWidth: 480,
                  prefetchAdjacent: false,
                );
          film = IdleScreensaverFilm(item: shown, frames: frames);
        } else {
          film = IdleScreensaverFilm(item: shown);
        }
        // PlezyFin's sharp stills (PLAN_SHA_106 step 2): one small list
        // request per film, only when the server makes them.
        if (client is JellyfinClient) {
          final stills = await client.fetchScreensaverStills(shown.id);
          if (stills != null && stills.status == ScreensaverStillsStatus.ready && stills.stills.isNotEmpty) {
            final id = shown.id;
            film = IdleScreensaverFilm(
              item: film.item,
              frames: film.frames,
              stills: stills.stills,
              stillPath: (still) => client.screensaverStillPath(id, still),
            );
          }
        }
      } catch (e, st) {
        appLogger.d('Idle screensaver: no details for a film', error: e, stackTrace: st);
        film = IdleScreensaverFilm(item: shown);
      }
    }
    _loaded[item.globalKey] = film;
    return film;
  }

  Future<List<MediaItem>> _loadRandomUnwatched(Set<String> hidden) async {
    final fetchedAt = _randomFetchedAt;
    final cached = _randomUnwatched;
    if (cached != null && fetchedAt != null && DateTime.now().difference(fetchedAt) < _randomMaxAge) return cached;
    final libraries = context.read<LibrariesProvider?>()?.libraries ?? const [];
    final servers = context.read<MultiServerProvider?>();
    final movieLibraries = [
      for (final library in libraries)
        if (library.kind == MediaKind.movie &&
            !library.isIptv &&
            !library.hidden &&
            !hidden.contains(library.globalKey))
          library,
    ].take(3);
    final out = <MediaItem>[];
    for (final library in movieLibraries) {
      final serverId = library.serverId;
      final client = serverId == null ? null : servers?.getClientForServer(ServerId(serverId));
      if (client == null) continue;
      try {
        final page = await client
            .fetchLibraryPagedContent(
              library.id,
              libraryKind: MediaKind.movie,
              query: const LibraryQuery(
                kind: MediaKind.movie,
                limit: 20,
                sort: LibrarySort(field: 'random'),
                filters: [
                  LibraryFilter(field: MediaFilterField.unwatched, values: ['1']),
                ],
              ),
            )
            .timeout(const Duration(seconds: 15));
        out.addAll(page.items);
      } catch (e, st) {
        appLogger.d('Idle screensaver: random films unavailable', error: e, stackTrace: st);
      }
    }
    _randomUnwatched = out;
    _randomFetchedAt = DateTime.now();
    return out;
  }

  void _open(MediaItem item) {
    _controller.dismiss();
    final navigator = widget.navigatorKey.currentState;
    if (navigator == null) return;
    unawaited(navigator.push(mediaDetailRoute(metadata: item)));
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value) return const SizedBox.shrink();
    return Stack(
      children: [
        IdleScreensaver(film: _film, black: _controller.black.value, onDismiss: _controller.dismiss, onOpen: _open),
      ],
    );
  }
}
