import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../focus/focusable_button.dart';
import '../../focus/input_mode_tracker.dart';
import '../../focus/locked_hub_controller.dart';
import '../../focus/page_back_scope.dart';
import '../../i18n/strings.g.dart';
import '../../media/episode_collection.dart';
import '../../media/ids.dart';
import '../../media/library_query.dart';
import '../../media/media_hub.dart';
import '../../media/media_item.dart';
import '../../media/media_item_types.dart';
import '../../media/media_server_client.dart';
import '../../media/media_trailer.dart';
import '../../services/jellyfin_client.dart';
import '../../services/device_performance.dart';
import '../../services/library_events/remote_user_data_events.dart';
import '../../services/settings_service.dart';
import '../../utils/app_logger.dart';
import '../../utils/formatters.dart';
import '../../utils/platform_detector.dart';
import '../../utils/provider_extensions.dart';
import '../../utils/video_player_navigation.dart';
import '../video_player_screen.dart';
import '../../widgets/app_bar_back_button.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/cycling_media_backdrop.dart';
import '../../widgets/hub_section.dart';
import '../../widgets/media_context_menu.dart';
import '../../widgets/media_rail/rail_parts.dart';
import '../../widgets/optimized_media_image.dart';
import '../media_detail/big_screen_layout.dart';
import '../media_detail_screen.dart';

/// Whether seasons open on [SeasonDetailScreen] (the fork's default) rather
/// than as tabs on the show screen.
bool seasonPagesEnabled() => SettingsService.instanceOrNull?.read(SettingsService.seasonPages) ?? true;

/// A season's own name ("Season 2", "Specials"), falling back to its number.
/// Not [MediaItem.displayTitle], which names the show for a season.
String seasonLabel(MediaItem season) {
  final title = season.title?.trim();
  if (title != null && title.isNotEmpty) return title;
  final index = season.index;
  return index != null ? t.common.seasonNumber(number: index) : season.displayTitle;
}

/// One season of a show laid out like the Master Class course screen: the
/// season's header, its episodes in a rail, and the selected episode's
/// description below. Fork-only; Adrian, 2026-10-09
/// (local/plans/season-rail-layout.md).
///
/// The background cycles through the show's fan art. When the show has only
/// one backdrop, the episode stills join the cycle.
/// Episodes play through the normal player, so the next one follows the
/// Auto-Play Next Episode and Play Next Countdown settings.
class SeasonDetailScreen extends StatefulWidget {
  const SeasonDetailScreen({
    super.key,
    required this.metadata,
    this.initialSeasonId,
    this.initialSeasonIndex,
    this.initialEpisodeId,
    this.wholeShow = false,
    this.openedFromShowPage = false,
  });

  /// The season, or its show (possibly a stand-in built from an episode).
  final MediaItem metadata;

  /// Which season of the show [metadata] to open. With neither, the season of
  /// the show's next episode.
  final String? initialSeasonId;
  final int? initialSeasonIndex;

  /// Episode to select first, e.g. when opened from that episode.
  final String? initialEpisodeId;

  /// Every episode of the show in one rail: shows the server says to flatten
  /// (a show laid out as one row of episodes).
  final bool wholeShow;

  /// The show's own page is the route below, so "Go to show" goes back to it
  /// instead of opening a second copy.
  final bool openedFromShowPage;

  @override
  State<SeasonDetailScreen> createState() => _SeasonDetailScreenState();
}

class _SeasonDetailScreenState extends State<SeasonDetailScreen> {
  static const _pageSize = 200;
  static const _artInterval = Duration(seconds: 9);
  static const _artFade = Duration(milliseconds: 2500);

  /// How many pages to look through for [SeasonDetailScreen.initialEpisodeId].
  static const _maxInitialPages = 10;

  MediaItem? _show;
  MediaItem? _season;
  List<MediaItem> _episodes = const [];
  int _total = 0;
  MediaItem? _onDeck;
  MediaItem? _trailer;

  /// [_trailer] is the show's, played because the season has none of its own.
  bool _trailerIsShows = false;

  /// The Trailers & Extras row under the episodes.
  List<MediaItem> _extras = const [];
  final _extrasKey = GlobalKey<HubSectionState>();
  final _hubFocusMemory = HubFocusMemory();
  bool _loading = true;
  bool _failed = false;
  bool _loadingMore = false;
  int _selected = 0;
  bool _firstLoad = true;

  final _primaryFocus = FocusNode(debugLabel: 'Season:Primary');
  final _moreMenuKey = GlobalKey<MediaContextMenuState>();
  final _railController = ScrollController();
  final List<FocusNode> _episodeFocus = [];

  MediaServerClient? get _client => context.tryGetMediaClientForServer(serverIdOrNull(widget.metadata.serverId));

  /// What the header describes: the season, or the show when it is one rail.
  MediaItem get _subject => _season ?? _show ?? widget.metadata;

  bool get _hasMore => _episodes.length < _total;

  @override
  void initState() {
    super.initState();
    _railController.addListener(_onRailScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_load());
    });
    _remoteUserDataSubscription = RemoteUserDataEvents.instance.changes.listen(_onRemoteUserData);
  }

  StreamSubscription<RemoteUserDataChange>? _remoteUserDataSubscription;
  Timer? _remoteReloadTimer;

  /// Another device changed this user's watch state
  /// (local/plans/watched-on-other-tv.md). Episode cards take the change as a
  /// watch patch on their own; the season's counts and which episode Play
  /// resumes cannot be patched, so the page reloads once when the server names
  /// this season (it sends the season with every episode change), or after a
  /// socket reconnect. Not while this device is playing: returning from the
  /// player reloads anyway.
  void _onRemoteUserData(RemoteUserDataChange change) {
    if (!mounted || _loading || widget.metadata.serverId != change.serverId.value) return;
    final seasonId = _season?.id;
    final named = seasonId != null && change.entries.any((e) => e.isContainer && e.itemId == seasonId);
    if (!named && !change.resync) return;
    if (VideoPlayerScreenState.activeGlobalKey != null) return;
    _remoteReloadTimer?.cancel();
    _remoteReloadTimer = Timer(const Duration(seconds: 1), () {
      _remoteReloadTimer = null;
      if (mounted && VideoPlayerScreenState.activeGlobalKey == null) unawaited(_load());
    });
  }

  @override
  void dispose() {
    _remoteUserDataSubscription?.cancel();
    _remoteReloadTimer?.cancel();
    _railController.dispose();
    _primaryFocus.dispose();
    for (final node in _episodeFocus) {
      node.dispose();
    }
    super.dispose();
  }

  MediaItem _stamp(MediaItem item) => item.copyWith(
    serverId: item.serverId ?? widget.metadata.serverId,
    serverName: item.serverName ?? widget.metadata.serverName,
    libraryId: item.libraryId ?? widget.metadata.libraryId,
    libraryTitle: item.libraryTitle ?? widget.metadata.libraryTitle,
  );

  Future<List<MediaItem>> _fetchExtras(MediaServerClient client, String itemId) async {
    try {
      return await client.fetchExtras(itemId);
    } catch (e) {
      appLogger.d('Season page: extras for $itemId failed to load', error: e);
      return const [];
    }
  }

  Future<LibraryPage<MediaItem>> _fetchPage(
    MediaServerClient client,
    MediaItem? show,
    MediaItem? season,
    int start,
  ) async {
    final LibraryPage<MediaItem> page;
    if (season != null && show != null) {
      page = await fetchSeasonEpisodePage(
        client,
        show: show,
        season: season,
        start: start,
        size: _pageSize,
        includeUpcoming: true,
      );
    } else if (season != null) {
      page = await client.fetchChildrenPage(season.id, start: start, size: _pageSize);
    } else {
      page = await client.fetchPlayableDescendantsPage(show?.id ?? widget.metadata.id, start: start, size: _pageSize);
    }
    return LibraryPage<MediaItem>(
      items: [
        for (final episode in page.items)
          _stamp(
            episode.copyWith(
              parentId: episode.parentId ?? season?.id,
              parentIndex: episode.parentIndex ?? season?.index,
              grandparentId: episode.grandparentId ?? show?.id,
              grandparentTitle: episode.grandparentTitle ?? show?.title,
            ),
          ),
      ],
      totalCount: page.totalCount,
      offset: page.offset,
    );
  }

  Future<void> _load() async {
    final client = _client;
    if (client == null) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    try {
      MediaItem? season;
      String? showId;
      if (widget.metadata.isSeason) {
        season = _stamp((await client.fetchItemWithOnDeck(widget.metadata.id)).item ?? widget.metadata);
        showId = season.parentId ?? widget.metadata.parentId;
      } else {
        showId = widget.metadata.id;
      }

      MediaItem? show;
      MediaItem? onDeck;
      var extras = const <MediaItem>[];
      if (showId != null) {
        final (result, fetchedExtras) = await (client.fetchItemWithOnDeck(showId), _fetchExtras(client, showId)).wait;
        show = _stamp(
          result.item ?? (widget.metadata.isSeason ? widget.metadata.copyWith(id: showId) : widget.metadata),
        );
        onDeck = result.onDeckEpisode == null ? null : _stamp(result.onDeckEpisode!);
        extras = fetchedExtras;
      }

      if (season == null && !widget.wholeShow && show != null) {
        final seasons = [for (final s in await fetchShowSeasons(client, show.id)) _stamp(s)];
        if (seasons.isNotEmpty) {
          season =
              seasons[preferredSeasonIndex(
                seasons,
                initialSeasonId: _season?.id ?? widget.initialSeasonId,
                initialSeasonIndex: widget.initialSeasonIndex,
                onDeckEpisode: onDeck,
              )];
        }
      }

      // The season's own trailer comes from its extras (PLAN_PMB_56); fetched
      // alongside the episodes.
      final seasonExtrasFuture = season == null ? null : _fetchExtras(client, season.id);
      // Plan 90: a PlezyFin server chooses the trailer (PFN_147); null = it does not, keep ours.
      final trailerTarget = season ?? show;
      final serverTrailerFuture = client is JellyfinClient && trailerTarget != null
          ? client.plezyFinTrailer(trailerTarget.id)
          : Future<ServerTrailerPick?>.value();

      // On a reload, fetch as many episodes as were showing, so the
      // selection stays put in a long season.
      final want = _firstLoad ? 0 : _episodes.length;
      final wantedId = _firstLoad ? widget.initialEpisodeId : null;
      var page = await _fetchPage(client, show, season, 0);
      final episodes = [...page.items];
      var total = page.totalCount;
      var pages = 1;
      while (episodes.length < total &&
          page.items.isNotEmpty &&
          (episodes.length < want ||
              (wantedId != null && pages < _maxInitialPages && !episodes.any((e) => e.id == wantedId)))) {
        page = await _fetchPage(client, show, season, episodes.length);
        episodes.addAll(page.items);
        total = page.totalCount;
        pages++;
      }
      final seasonExtras = await seasonExtrasFuture;
      final serverTrailer = await serverTrailerFuture;
      if (!mounted) return;

      // A season page plays its own trailer, else the show trailer named
      // for it, else the show's trailer (Adrian, 2026-11-07); never one named
      // for another season. The whole-show page keeps the show's.
      final serverPicked = serverTrailer?.trailer;
      final picked = serverTrailer != null
          ? (serverPicked == null
                ? null
                : (trailer: serverPicked, isShowTrailer: season != null && serverTrailer.isShowTrailer))
          : show == null
          ? null
          : (seasonExtras == null
                ? switch (pickShowTrailer(show, extras)) {
                    final trailer? => (trailer: trailer, isShowTrailer: false),
                    null => null,
                  }
                : pickSeasonPageTrailer(seasonNumber: season?.index, seasonExtras: seasonExtras, showExtras: extras));
      final trailer = picked?.trailer.copyWith(serverId: show?.serverId, serverName: show?.serverName);
      final rowExtras = show == null
          ? const <MediaItem>[]
          : [
              for (final extra in seasonPageExtras(
                seasonNumber: seasonExtras == null ? null : season?.index,
                seasonExtras: seasonExtras ?? const [],
                showExtras: extras,
              ))
                extra.copyWith(serverId: show.serverId, serverName: show.serverName),
            ];
      setState(() {
        _show = show;
        _season = season;
        _episodes = episodes;
        _total = total < episodes.length ? episodes.length : total;
        _onDeck = onDeck;
        _trailer = trailer;
        _trailerIsShows = picked?.isShowTrailer ?? false;
        _extras = rowExtras;
        _selected = _firstLoad
            ? _initialSelection(episodes, onDeck)
            : _selected.clamp(0, episodes.isEmpty ? 0 : episodes.length - 1);
        _loading = false;
        _failed = false;
        _syncEpisodeFocus(episodes.length);
      });
      if (_firstLoad) {
        _firstLoad = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          // The episode to resume starts in view, so it is drawn and
          // reachable with Down (Adrian, 2026-11-08).
          _scrollRailTo(_selected);
          _primaryFocus.requestFocus();
        });
      }
    } catch (e, st) {
      appLogger.w('Season page for ${widget.metadata.id} failed to load', error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = _episodes.isEmpty;
      });
    }
  }

  Future<void> _loadMore() async {
    final client = _client;
    if (client == null || _loadingMore || !_hasMore) return;
    _loadingMore = true;
    try {
      final page = await _fetchPage(client, _show, _season, _episodes.length);
      if (!mounted) return;
      setState(() {
        _episodes = [..._episodes, ...page.items];
        _total = page.items.isEmpty ? _episodes.length : page.totalCount;
        _syncEpisodeFocus(_episodes.length);
      });
    } catch (e) {
      appLogger.d('Season page: more episodes failed to load', error: e);
    } finally {
      _loadingMore = false;
    }
  }

  void _onRailScroll() {
    if (_railController.position.extentAfter < 800) unawaited(_loadMore());
  }

  int _initialSelection(List<MediaItem> episodes, MediaItem? onDeck) {
    if (episodes.isEmpty) return 0;
    final wanted = widget.initialEpisodeId;
    if (wanted != null) {
      final i = episodes.indexWhere((e) => e.id == wanted);
      if (i >= 0) return i;
    }
    return _resumeIndex(episodes, onDeck) ?? 0;
  }

  /// The episode to resume: the server's next episode when it is in this
  /// rail, else the first one not yet watched. Null when all are watched.
  /// Upcoming episodes are never a target.
  static int? _resumeIndex(List<MediaItem> episodes, MediaItem? onDeck) {
    if (onDeck != null) {
      final i = episodes.indexWhere((e) => e.id == onDeck.id && !e.isUpcoming);
      if (i >= 0) return i;
    }
    final i = episodes.indexWhere((e) => !e.isWatched && !e.isUpcoming);
    return i >= 0 ? i : null;
  }

  /// The first episode that can be played, for Play and Start over.
  static int? _firstPlayableIndex(List<MediaItem> episodes) {
    final i = episodes.indexWhere((e) => !e.isUpcoming);
    return i >= 0 ? i : null;
  }

  /// Upcoming episodes loaded into the rail. The server's total counts them,
  /// the header's episode count and progress don't.
  int get _upcomingCount => _episodes.where((e) => e.isUpcoming).length;

  int get _airedTotal => (_total - _upcomingCount).clamp(0, _total);

  void _syncEpisodeFocus(int count) {
    while (_episodeFocus.length < count) {
      _episodeFocus.add(FocusNode(debugLabel: 'Season:Episode${_episodeFocus.length + 1}'));
    }
    while (_episodeFocus.length > count) {
      _episodeFocus.removeLast().dispose();
    }
  }

  void _select(int i) {
    if (_selected != i) setState(() => _selected = i);
    if (i >= _episodes.length - 5) unawaited(_loadMore());
  }

  Future<void> _play(MediaItem episode) async {
    await navigateToVideoPlayerWithRefresh(
      context,
      metadata: episode,
      onRefresh: () => unawaited(_load()),
      isLaunchCurrent: () => mounted,
    );
  }

  void _playExtra(MediaItem extra) =>
      unawaited(navigateToVideoPlayer(context, metadata: extra, isLaunchCurrent: () => mounted));

  void _focusExtras() => _extrasKey.currentState?.requestFocusFromMemory();

  void _openMoreMenu() => _moreMenuKey.currentState?.showContextMenu(context);

  /// One card plus the gap, set by [_buildRail].
  double _railItemExtent = 0;

  /// Scrolls the episode row so episode [i] is in view, one card in from the
  /// left where there is room.
  void _scrollRailTo(int i) {
    if (!_railController.hasClients || _railItemExtent <= 0) return;
    final position = _railController.position;
    final offset = ((i - 1) * _railItemExtent).clamp(0.0, position.maxScrollExtent);
    _railController.jumpTo(offset);
  }

  /// Down from the buttons: the selected episode. The row is built lazily,
  /// so a card far along it (the one to resume, say Episode 10) has no
  /// widget yet and focusing it did nothing (Greatroom TV, 2026-11-08).
  /// Scroll it into view first, then focus it once it is built.
  void _focusSelectedEpisode([int attempt = 0]) {
    final i = _selected;
    if (i >= _episodeFocus.length) return;
    final node = _episodeFocus[i];
    if (node.context != null) {
      node.requestFocus();
      return;
    }
    if (attempt >= 3) return;
    _scrollRailTo(i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _selected == i) _focusSelectedEpisode(attempt + 1);
    });
  }

  bool get _started => _episodes.any((e) => e.isWatched || (e.viewOffsetMs ?? 0) > 0);

  /// Badges read "S2 · E3" when one rail holds several seasons.
  bool get _mixedSeasons => _season == null && _episodes.map((e) => e.parentIndex).toSet().length > 1;

  int _numberOf(MediaItem episode, int i) => episode.index ?? i + 1;

  String _badgeFor(MediaItem episode, int i) {
    final number = _numberOf(episode, i);
    final season = episode.parentIndex;
    return _mixedSeasons && season != null ? 'S$season · E$number' : '$number';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final client = _client;
    final hideSpoilers = SettingsService.instanceOrNull?.read(SettingsService.hideSpoilers) ?? false;
    // The remote's Back leaves the page; the on-screen arrow is hidden on TVs
    // (local/plans/episode-detail-back.md).
    return PageBackScope(
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final show = _show ?? widget.metadata;
            final fanArt = show.heroBackdropPaths;
            final stills = [
              // An upcoming episode's image is never the page background.
              for (final episode in _episodes)
                if (!episode.isUpcoming &&
                    episode.thumbPath?.isNotEmpty == true &&
                    !(hideSpoilers && episode.shouldHideSpoiler))
                  episode.thumbPath!,
            ];
            final images = fanArt.length > 1 ? fanArt : [...fanArt, ...stills];
            return Stack(
              children: [
                Positioned.fill(
                  child: CyclingMediaBackdrop(
                    mediaKey: '${show.globalKey}:${images.length}',
                    imagePaths: images,
                    fallbackImagePaths: [?_subject.thumbPath, ?show.thumbPath],
                    client: client,
                    width: size.width,
                    height: size.height,
                    fallbackColor: theme.colorScheme.surface,
                    rotationInterval: _artInterval,
                    fadeDuration: _artFade,
                    // Big screens: the art glides slowly sideways, like the item
                    // page's (off on low-end devices).
                    drift: _driftsArt(context) ? 0.04 : 0,
                  ),
                ),
                Positioned.fill(child: RailScrim(color: theme.colorScheme.surface)),
                SafeArea(child: _buildBody(context, client, size, hideSpoilers)),
                if (!PlatformDetector.isTV())
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: AppBarBackButton(onPressed: () => Navigator.pop(context)),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _driftsArt(BuildContext context) =>
      !DevicePerformance.isLowEndHardware &&
      DetailBigScreenLayout.resolve(
            size: MediaQuery.sizeOf(context),
            isPhone: PlatformDetector.isPhone(context),
            isTv: PlatformDetector.isTV(),
          ) !=
          null;

  Widget _buildBody(BuildContext context, MediaServerClient? client, Size size, bool hideSpoilers) {
    final theme = Theme.of(context);
    if (_loading && _episodes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed) {
      return Center(child: Text(t.seasonPage.loadFailed, style: theme.textTheme.titleMedium));
    }
    // Tablets and up: the page keeps its layout but grows with the window, like
    // the item page (local/plans/movie-page-big-screens.md, stage 2). It is laid
    // out at 1/zoom of the window and drawn zoom times bigger.
    final big = DetailBigScreenLayout.resolve(
      size: MediaQuery.sizeOf(context),
      isPhone: PlatformDetector.isPhone(context),
      isTv: PlatformDetector.isTV(),
    );
    final zoom = big?.seasonZoom ?? 1.0;
    final wide = size.width >= 700;
    // Big screens: the sides line up with the item page's title edge (96 on
    // Adrian's PC, local/plans/detail-left-edge.md); 48 / 20 elsewhere.
    final side = big?.titleLeft ?? (wide ? 48.0 : 20.0);
    final pad = EdgeInsets.fromLTRB(side, wide ? 40 : 56, side, 32);
    final inner = Size((size.width - pad.horizontal) / zoom + pad.horizontal, size.height / zoom);
    final ownSummary = _subject.summary;
    final summary = ownSummary != null && ownSummary.isNotEmpty ? ownSummary : _show?.summary;
    return SingleChildScrollView(
      padding: pad,
      child: DetailZoom(
        scale: zoom,
        alignment: Alignment.topLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, client, inner, wide),
            if (summary != null && summary.isNotEmpty) ...[
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Text(
                  summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              t.libraries.groupings.episodes,
              style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 10),
            _buildRail(context, client, inner, wide, hideSpoilers),
            if (_episodes.isNotEmpty) ...[const SizedBox(height: 16), _buildNotes(context, hideSpoilers)],
            if (_extras.isNotEmpty) ...[
              const SizedBox(height: 24),
              HubSection(
                key: _extrasKey,
                hub: MediaHub(
                  id: 'season_extras',
                  title: t.discover.extras,
                  type: 'clip',
                  items: _extras,
                  size: _extras.length,
                ),
                focusMemory: _hubFocusMemory,
                icon: Symbols.theaters_rounded,
                inset: true,
                onItemTap: _playExtra,
                onVerticalNavigation: (isUp) {
                  if (isUp) _focusSelectedEpisode();
                  return true;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, MediaServerClient? client, Size size, bool wide) {
    final theme = Theme.of(context);
    final subject = _subject;
    final showTitle = _show?.title;
    final overline = _season != null && showTitle != null && showTitle.isNotEmpty ? showTitle : null;
    final title = _season != null ? seasonLabel(_season!) : (_show?.title ?? subject.displayTitle);
    final posterWidth = wide ? (size.width * 0.13).clamp(84.0, 200.0) : (size.width * 0.36).clamp(110.0, 170.0);
    final totalMs = _hasMore ? 0 : _episodes.fold<int>(0, (sum, e) => sum + (e.durationMs ?? 0));
    final year = subject.year ?? _show?.year;
    final rating = _show?.contentRating;
    final meta = [
      if (year != null) '$year',
      if (rating != null && rating.isNotEmpty) rating,
      // A season of upcoming episodes only says so instead of "0 episodes".
      if (_airedTotal == 0 && _upcomingCount > 0) t.seasonPage.upcoming else t.seasonPage.episodeCount(n: _airedTotal),
      if (totalMs > 0) formatDurationTextual(totalMs),
    ].join('  ·  ');
    final watched = _hasMore
        ? (subject.viewedLeafCount ?? _episodes.where((e) => e.isWatched).length)
        : _episodes.where((e) => e.isWatched).length;

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (overline != null)
          Text(
            overline.toUpperCase(),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          title,
          style: (wide ? theme.textTheme.displaySmall : theme.textTheme.headlineMedium)?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          meta,
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
        if (_airedTotal > 0) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (watched / _airedTotal).clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.seasonPage.episodesWatched(watched: watched, total: _airedTotal),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
          ),
        ],
        if (wide) ...[const SizedBox(height: 14), _buildButtons(context)],
      ],
    );

    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: posterWidth,
          child: AspectRatio(
            aspectRatio: 2 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: OptimizedMediaImage.poster(
                client: client,
                imagePath: subject.thumbPath ?? subject.grandparentThumbPath ?? _show?.thumbPath,
              ),
            ),
          ),
        ),
        SizedBox(width: wide ? 32 : 16),
        Expanded(child: info),
      ],
    );
    if (wide) return row;
    // On a phone the buttons get the full width below, so the poster can grow.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [row, const SizedBox(height: 16), _buildButtons(context)],
    );
  }

  Widget _buildButtons(BuildContext context) {
    final trailer = _trailer;
    final menuItem = _season ?? _show;
    final resume = _resumeIndex(_episodes, _onDeck);
    final started = _started;
    final targetIndex = resume ?? _firstPlayableIndex(_episodes);
    final target = targetIndex == null ? null : _episodes[targetIndex];
    final label = started && resume != null && target != null
        ? t.seasonPage.resumeEpisode(number: _numberOf(target, resume), title: target.title ?? '')
        : t.common.play;
    void playPrimary() => unawaited(_play(target!));
    void startOver() => unawaited(_play(_episodes[_firstPlayableIndex(_episodes)!].copyWith(viewOffsetMs: 0)));
    void playTrailer() => unawaited(navigateToVideoPlayer(context, metadata: trailer!, isLaunchCurrent: () => mounted));
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (target != null)
          FocusableButton(
            focusNode: _primaryFocus,
            useBackgroundFocus: true,
            onPressed: playPrimary,
            onNavigateDown: _focusSelectedEpisode,
            child: FilledButton.icon(
              onPressed: playPrimary,
              icon: const AppIcon(Symbols.play_arrow_rounded, fill: 1),
              label: Text(label, overflow: TextOverflow.ellipsis),
            ),
          ),
        if (started)
          _HeaderButton(
            onPressed: startOver,
            onNavigateDown: _focusSelectedEpisode,
            icon: Symbols.replay_rounded,
            label: t.seasonPage.startOver,
          ),
        if (trailer != null)
          _HeaderButton(
            focusNode: target == null ? _primaryFocus : null,
            onPressed: playTrailer,
            onNavigateDown: _focusSelectedEpisode,
            icon: Symbols.theaters_rounded,
            label: _trailerIsShows ? t.seasonPage.showTrailer : t.seasonPage.watchTrailer,
          ),
        if (_showsGoToShow)
          _HeaderButton(
            focusNode: target == null && trailer == null ? _primaryFocus : null,
            onPressed: _goToShow,
            onNavigateDown: _focusSelectedEpisode,
            icon: Symbols.tv_rounded,
            label: t.seasonPage.goToShow,
          ),
        if (menuItem != null)
          MediaContextMenu(
            key: _moreMenuKey,
            item: menuItem,
            onRefresh: (_) => unawaited(_load()),
            onListRefresh: () => unawaited(_load()),
            child: FocusableButton(
              focusNode: target == null && trailer == null && !_showsGoToShow ? _primaryFocus : null,
              useBackgroundFocus: true,
              onPressed: _openMoreMenu,
              onNavigateDown: _focusSelectedEpisode,
              child: IconButton.filledTonal(onPressed: _openMoreMenu, icon: const AppIcon(Symbols.more_vert_rounded)),
            ),
          ),
      ],
    );
  }

  /// "Go to show" needs a show page above this one: not for a show laid out
  /// as one rail (local/plans/season-page-show-link.md). One-season shows have
  /// their own show page too (local/plans/one-season-show-page.md).
  bool get _showsGoToShow => _show != null && !widget.wholeShow;

  /// The show's own page, with its seasons row: back to it when it is the
  /// page below, else opened fresh.
  void _goToShow() {
    final show = _show;
    if (show == null) return;
    if (widget.openedFromShowPage) {
      Navigator.of(context).pop();
      return;
    }
    unawaited(Navigator.of(context).push(mediaDetailRoute(metadata: show)));
  }

  Widget _buildRail(BuildContext context, MediaServerClient? client, Size size, bool wide, bool hideSpoilers) {
    final cardWidth = (size.width * (wide ? 0.2 : 0.55)).clamp(150.0, 320.0);
    _railItemExtent = cardWidth + 16;
    final stillHeight = cardWidth * 9 / 16;
    return SizedBox(
      height: stillHeight + 60,
      child: ListView.separated(
        controller: _railController,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _episodes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, i) {
          final episode = _episodes[i];
          return RailItemCard(
            item: episode,
            badge: _badgeFor(episode, i),
            semanticLabel: t.seasonPage.episodeHeading(number: _numberOf(episode, i), title: episode.title ?? ''),
            blurStill: hideSpoilers && episode.shouldHideSpoiler,
            onRefresh: (_) => unawaited(_load()),
            onListRefresh: () => unawaited(_load()),
            client: client,
            width: cardWidth,
            selected: i == _selected,
            focusNode: i < _episodeFocus.length ? _episodeFocus[i] : null,
            onFocused: () {
              // Remote and keyboard focus picks the episode. A tap focuses
              // too, but that is left to onSelect so it isn't two taps.
              if (InputModeTracker.currentMode != InputMode.keyboard) return;
              _select(i);
            },
            onNavigateUp: () => _primaryFocus.requestFocus(),
            onNavigateDown: _extras.isEmpty ? null : _focusExtras,
            onSelect: () {
              // An upcoming episode has nothing to play: OK or a tap only
              // picks it, so its notes show.
              if (episode.isUpcoming) {
                _select(i);
                return;
              }
              // Remote and keyboard: focus already picked the episode, so OK
              // plays it. Touch and mouse: the first tap picks it (its
              // description shows below), a second tap plays it.
              if (InputModeTracker.currentMode == InputMode.keyboard || _selected == i) {
                _select(i);
                unawaited(_play(episode));
              } else {
                _select(i);
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildNotes(BuildContext context, bool hideSpoilers) {
    final episode = _episodes[_selected];
    final heading = t.seasonPage.episodeHeading(number: _numberOf(episode, _selected), title: episode.title ?? '');
    final aired = episode.originallyAvailableAt;
    final parts = [
      _mixedSeasons && episode.parentIndex != null ? '${_badgeFor(episode, _selected)}  ·  $heading' : heading,
      if (episode.durationMs != null) formatDurationTextual(episode.durationMs!),
      if (aired != null && aired.isNotEmpty) formatFullDate(aired),
    ];
    final hidden = hideSpoilers && episode.shouldHideSpoiler;
    if (episode.isUpcoming) {
      final airDate = episode.airDate;
      final summary = episode.summary;
      return RailNotesPanel(
        heading: parts.first,
        accent: airDate == null ? null : t.seasonPage.airsOn(date: formatAirDateLong(airDate)),
        body: hidden
            ? t.seasonPage.spoilerHidden
            : (summary != null && summary.isNotEmpty ? summary : t.seasonPage.noDetailsYet),
      );
    }
    return RailNotesPanel(heading: parts.join('  ·  '), body: hidden ? t.seasonPage.spoilerHidden : episode.summary);
  }
}

/// A secondary header button (Start over, Watch trailer). Outlined when idle;
/// on remote or keyboard focus it turns solid, like Resume, so it stands out
/// as one shape. The outline plus the focus wrapper's faint fill read as a
/// double ring and were too faint to see on the TV (Adrian, 2026-11-08).
class _HeaderButton extends StatefulWidget {
  const _HeaderButton({
    required this.onPressed,
    required this.onNavigateDown,
    required this.icon,
    required this.label,
    this.focusNode,
  });

  final VoidCallback onPressed;
  final VoidCallback onNavigateDown;
  final IconData icon;
  final String label;
  final FocusNode? focusNode;

  @override
  State<_HeaderButton> createState() => _HeaderButtonState();
}

class _HeaderButtonState extends State<_HeaderButton> {
  FocusNode? _ownNode;

  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'Season:${widget.label}'));

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final node = _node;
    return FocusableButton(
      focusNode: node,
      useBackgroundFocus: true,
      onPressed: widget.onPressed,
      onNavigateDown: widget.onNavigateDown,
      child: ListenableBuilder(
        listenable: node,
        builder: (context, _) {
          final focused = node.hasFocus && InputModeTracker.isKeyboardMode(context);
          // Shrink-wrapped, so the button's own shape is the whole hit box and
          // the wrapper draws no second ring around it.
          const style = ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap);
          final icon = AppIcon(widget.icon, fill: 1);
          final label = Text(widget.label);
          return focused
              ? FilledButton.icon(style: style, onPressed: widget.onPressed, icon: icon, label: label)
              : OutlinedButton.icon(style: style, onPressed: widget.onPressed, icon: icon, label: label);
        },
      ),
    );
  }
}
