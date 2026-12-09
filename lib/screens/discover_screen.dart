import 'dart:async';
import '../media/banner_slide.dart';
import '../media/home_layout.dart';
import '../media/library_layout.dart';
import '../media/ids.dart';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:plezy/widgets/app_icon.dart';
import '../widgets/server_activities_button.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import '../focus/focusable_action_bar.dart';
import '../focus/hub_vertical_navigation.dart';
import '../focus/locked_hub_controller.dart';
import '../focus/input_mode_tracker.dart';
import '../focus/key_event_utils.dart';

import '../media/media_item.dart';
import '../media/media_item_types.dart';
import '../media/media_server_client.dart';
import '../media/media_hub.dart';
import '../utils/media_image_helper.dart';
import '../utils/content_utils.dart';
import '../services/device_performance.dart';
import '../utils/obfuscation_utils.dart';
import '../widgets/cycling_media_backdrop.dart';
import '../widgets/optimized_media_image.dart' show ClearLogoImage, OptimizedMediaImage, blurArtwork;
import '../widgets/toolbar_scrim.dart';
import '../widgets/system_clock.dart';
import '../providers/discover_provider.dart';
import '../providers/multi_server_provider.dart';
import '../providers/watch_state_store.dart';
import '../widgets/hub_section.dart';
import '../widgets/app_menu.dart';
import '../widgets/clickable_cursor.dart';
import '../widgets/loading_indicator_box.dart';
import '../widgets/profile_switching_overlay.dart';
import 'profile/profile_switch_screen.dart';
import 'profile/profile_teardown.dart';
import '../profiles/active_profile_provider.dart';
import '../profiles/profile.dart';
import '../profiles/profile_activation.dart';
import '../profiles/profile_avatar.dart';
import '../services/settings_service.dart';
import '../widgets/settings_builder.dart';
import '../widgets/fitting_title_text.dart';
import '../widgets/tv_browse_rail.dart';
import '../widgets/tv_spotlight_scaffold.dart';
import '../mixins/refreshable.dart';
import '../mixins/tab_visibility_aware.dart';
import '../i18n/strings.g.dart';
import '../utils/app_logger.dart';
import '../utils/dialogs.dart';
import '../utils/formatters.dart';
import '../utils/hub_icons.dart';
import '../utils/media_navigation_helper.dart';
import '../utils/provider_extensions.dart';
import '../utils/snackbar_helper.dart';
import '../services/jellyfin_client.dart';
import '../utils/video_player_navigation.dart';
import '../utils/layout_constants.dart';
import '../utils/platform_detector.dart';
import '../utils/tone_mapped_logo_image.dart';
import '../theme/mono_tokens.dart';
import 'libraries/content_state_builder.dart';
import 'libraries/state_messages.dart';
import 'main_screen.dart';
import 'old_school/old_school_screen.dart';
import '../navigation/settings_shortcut.dart';
import '../watch_together/watch_together.dart';
import '../providers/companion_remote_provider.dart';
import '../widgets/companion_remote/remote_session_dialog.dart';
import 'companion_remote/mobile_remote_screen.dart';

/// Room between the side menu and the home page rows, on top of the row's own
/// inset: 16 px on PC, tablet and phone; TVs keep their own wider inset
/// (Adrian, 2026-11-15: "16 pixels"; local/plans/home-row-padding.md).
double discoverRowExtraInset({required bool isTv}) => isTv ? 0 : 16;

/// Banner art motion (local/plans/discover-banner-motion.md): each slide's art
/// makes one random gentle move (pan, diagonal or zoom) at a steady speed for
/// the slide's whole life, about 8 s on screen plus its fades. Every device but
/// low-end ones, and not in blurred test builds.
const Duration discoverBannerMoveDuration = Duration(seconds: 9);

@visibleForTesting
bool discoverBannerMovesFor({required bool lowEnd, required bool blurred}) => !lowEnd && !blurred;

/// On screens wide enough for the banner's side poster, the art fills the left
/// 80% and fades out on its right edge so the poster doesn't cover it (Adrian,
/// 2026-11-15: "fill the left ... take it up to 80%").
const double discoverBannerArtShare = 0.8;

/// Where the right-edge fade starts, as a share of the art's own width.
const double discoverBannerFadeFrom = 0.62;

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with Refreshable, ManualRefreshable, FullRefreshable, TabVisibilityAware, FocusableTab, WidgetsBindingObserver {
  static const Duration _heroAutoScrollDuration = Duration(seconds: 8);

  /// The smallest banner meta line ("Movie • 2026") and synopsis on a phone
  /// or tablet (Adrian, 2026-10-16: too small to read).
  static const double _phoneBannerMetaSize = 14;
  static const double _phoneBannerSynopsisSize = 16;

  /// The banner's text (title, meta line, synopsis, coming-soon heading) on
  /// every device is a quarter larger than it was drawn; logos, poster and
  /// button keep their size (Adrian, 2026-11-06).
  static const double _bannerTextScale = 1.25;
  static const Duration _indicatorUpdateInterval = Duration(milliseconds: 200);

  /// Data + refresh policy live in [DiscoverProvider]; this state keeps only
  /// UI concerns (hero carousel, focus, spotlight). The proxy getters keep
  /// the build code reading naturally.
  late final DiscoverProvider _discover;
  int _seenLoadGeneration = 0;

  List<MediaItem> get _onDeck => _discover.onDeck;
  List<MediaHub> get _hubs => _discover.hubs;
  bool get _hasMoreContinueWatching => _discover.hasMoreContinueWatching;
  bool get _isLoading => _discover.isLoading;
  bool get _areHubsLoading => _discover.areHubsLoading;
  String? get _errorMessage => _discover.errorMessage == null ? null : t.errors.unableToLoad(context: t.discover.title);

  bool _switchingProfile = false;
  final PageController _heroController = PageController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<int> _heroIndex = ValueNotifier<int>(0);
  Timer? _autoScrollTimer;
  Timer? _indicatorTimer;
  final ValueNotifier<double> _indicatorProgress = ValueNotifier(0.0);
  bool _isAutoScrollPaused = false;
  bool _heroFocusPausedAutoScroll = false;
  final TvSpotlightController _spotlight = TvSpotlightController();
  bool _isTabVisible = true;

  bool _initialLoadComplete = false;
  bool _pendingTvBrowseRailFocus = false;

  /// Primary focus when the rail claim was armed; see [_railClaimAbandoned].
  FocusNode? _railClaimFocusOrigin;

  GlobalKey<HubSectionState>? _continueWatchingHubKey;
  GlobalKey<HubSectionState>? _nextUpHubKey;
  final Map<String, GlobalKey<HubSectionState>> _hubKeysByIdentity = {};
  List<GlobalKey<HubSectionState>> _orderedHubKeys = const [];
  final _tvBrowseRailKey = GlobalKey<TvBrowseRailState>();
  final _hubFocusMemory = HubFocusMemory();

  late FocusNode _heroFocusNode;
  final _actionBarKey = GlobalKey<FocusableActionBarState>();
  final _serverActivitiesButtonKey = GlobalKey<ServerActivitiesButtonState>();
  final _userMenuKey = GlobalKey<AppMenuButtonState<String>>();

  /// Backend-neutral hero client lookup. Returns the actual
  /// [MediaServerClient] for the item's server (Plex or Jellyfin) so
  /// [MediaImageHelper] uses the right transcoder for sized URLs.
  MediaServerClient? _getMediaClientForItem(MediaItem? item) {
    final serverId = item?.serverId;
    if (serverId == null) {
      return context.tryGetMediaClientForServer(null);
    }
    return context.tryGetMediaClientForServer(ServerId(serverId));
  }

  String _hubIdentity(MediaHub hub) => '${hub.serverId ?? ''}:${hub.identifier ?? hub.id}';

  /// Rebuild the per-hub focus keys, keyed by hub *identity* rather than
  /// list position so a row's focus memory follows it when the provider
  /// re-sorts hubs (library-order change). Existing keys are reused to avoid
  /// mass deep unmounts (ARM32 stack overflow during finalizeTree);
  /// duplicate identities get positional suffixes so two rows can never
  /// share a GlobalKey.
  void _updateHubKeys() {
    final occurrences = <String, int>{};
    final liveIdentities = <String>{};
    final ordered = <GlobalKey<HubSectionState>>[];
    for (final hub in _hubs) {
      var identity = _hubIdentity(hub);
      final occurrence = occurrences.update(identity, (n) => n + 1, ifAbsent: () => 0);
      if (occurrence > 0) identity = '$identity#$occurrence';
      liveIdentities.add(identity);
      ordered.add(_hubKeysByIdentity.putIfAbsent(identity, GlobalKey<HubSectionState>.new));
    }
    _hubKeysByIdentity.removeWhere((identity, _) => !liveIdentities.contains(identity));
    _orderedHubKeys = ordered;
    _continueWatchingHubKey ??= GlobalKey<HubSectionState>();
    _nextUpHubKey ??= GlobalKey<HubSectionState>();
  }

  List<GlobalKey<HubSectionState>> get _allHubKeys => [for (final row in _homeRows) row.key];

  /// The banner's switch: the PlezyFin account's home sections when there is
  /// one, else this device's Show hero setting (PlezyFin, 2026-10-09).
  bool get _heroOn => _discover.homeFromAccount
      ? _discover.home.isOn(HomeLayout.hero)
      : context.settingsRead(SettingsService.showHeroSection);

  bool get _isHeroSectionVisible => _heroSlides.isNotEmpty && _heroOn;

  List<BannerSlide> _onDeckSlides = const [];
  List<MediaItem>? _onDeckSlidesSource;

  /// The banner's slides: with a PlezyFin account the new arrivals and
  /// upcoming items (PLAN_SHA_16), else the Continue Watching and Next Up
  /// items, as the banner always showed them.
  List<BannerSlide> get _heroSlides {
    final banner = _discover.bannerSlides;
    if (banner != null) return banner;
    if (!identical(_onDeckSlidesSource, _onDeck)) {
      _onDeckSlidesSource = _onDeck;
      _onDeckSlides = [for (final item in _onDeck) BannerSlide(item, BannerKind.onDeck)];
    }
    return _onDeckSlides;
  }

  static const _continueWatchingHubId = 'continue_watching';
  static const _nextUpHubId = 'nextup';

  // Memoized on provider list identity (the provider always replaces _onDeck/
  // _hubs with fresh instances on change, never mutates in place) so unrelated
  // rebuilds hand TvBrowseRail the same hubs list and its didUpdateWidget
  // fast path — and the cached rail widget below — kick in.
  List<({MediaHub hub, GlobalKey<HubSectionState> key})> _homeRowsCache = const [];
  Object? _homeRowsCacheKey;

  /// The home rows in the order the home sections give: Continue Watching,
  /// Next Up and the library rows, each left out when switched off or empty.
  /// The banner is not a row; it stays at the top (Adrian, 2026-10-09).
  List<({MediaHub hub, GlobalKey<HubSectionState> key})> get _homeRows {
    final home = _discover.home;
    final resumeStyle = _discover.sectionCardStyle(HomeLayout.resume);
    final nextUpStyle = _discover.sectionCardStyle(HomeLayout.nextUp);
    final key = (
      _onDeck,
      _hubs,
      _orderedHubKeys,
      _hasMoreContinueWatching,
      home,
      resumeStyle,
      nextUpStyle,
      _discover.layoutRevision,
      t.discover.continueWatching,
    );
    if (key == _homeRowsCacheKey) return _homeRowsCache;
    final rows = <({MediaHub hub, GlobalKey<HubSectionState> key})>[];
    void addResume() {
      final items = _discover.resumeItems;
      if (items.isEmpty) return;
      rows.add((
        hub: _onDeckHub(_continueWatchingHubId, t.discover.continueWatching, items, resumeStyle),
        key: _continueWatchingHubKey!,
      ));
    }

    void addNextUp() {
      final items = _discover.nextUpItems;
      if (items.isEmpty) return;
      rows.add((hub: _onDeckHub(_nextUpHubId, t.discover.nextUp, items, nextUpStyle), key: _nextUpHubKey!));
    }

    // With a PlezyFin account, Continue Watching and Next Up are entries in
    // the library layout: their place among the libraries is their place
    // here, and a folded or switched-off one has no row (Adrian, 2026-10-09).
    final accountOrder = _discover.accountHomeOrder;
    if (accountOrder != null) {
      final keyByHub = {
        for (var i = 0; i < _hubs.length && i < _orderedHubKeys.length; i++) _hubs[i]: _orderedHubKeys[i],
      };
      for (final item in accountOrder) {
        switch (item) {
          case LayoutEntry.continueWatching:
            addResume();
          case LayoutEntry.nextUp:
            addNextUp();
          case MediaHub():
            final hubKey = keyByHub[item];
            if (hubKey != null) rows.add((hub: item, key: hubKey));
        }
      }
      _homeRowsCache = rows;
      _homeRowsCacheKey = key;
      return rows;
    }
    for (final section in home.sections) {
      if (!home.isOn(section)) continue;
      switch (section) {
        case HomeLayout.resume:
          addResume();
        case HomeLayout.nextUp:
          addNextUp();
        case HomeLayout.libraries:
          for (var i = 0; i < _hubs.length && i < _orderedHubKeys.length; i++) {
            rows.add((hub: _hubs[i], key: _orderedHubKeys[i]));
          }
      }
    }
    _homeRowsCache = rows;
    _homeRowsCacheKey = key;
    return rows;
  }

  List<MediaHub>? _tvBrowseHubsCache;
  Object? _tvBrowseHubsCacheRows;

  List<MediaHub> get _tvBrowseHubs {
    final rows = _homeRows;
    if (_tvBrowseHubsCache != null && identical(rows, _tvBrowseHubsCacheRows)) return _tvBrowseHubsCache!;
    _tvBrowseHubsCacheRows = rows;
    return _tvBrowseHubsCache = [
      for (final row in rows)
        if (row.hub.items.isNotEmpty) row.hub,
    ];
  }

  /// A synthesized Continue Watching or Next Up row, built from the on-deck
  /// items, on both the mobile list and the TV rail.
  MediaHub _onDeckHub(String id, String title, List<MediaItem> items, HomeCardStyle? cardStyle) => MediaHub(
    id: id,
    title: title,
    type: 'mixed',
    identifier: id == _continueWatchingHubId ? '_continue_watching_' : 'home.nextup',
    size: items.length + (_hasMoreContinueWatching ? 1 : 0),
    more: _hasMoreContinueWatching,
    items: items,
    cardStyle: cardStyle,
  );

  /// Every item of the Continue Watching or Next Up row, for its "see all".
  Future<List<MediaItem>> _loadAllOnDeck(String hubId) async {
    final all = DiscoverProvider.splitOnDeck(await _discover.loadAllContinueWatching());
    return hubId == _nextUpHubId ? all.nextUp : all.resume;
  }

  bool _isOnDeckHub(MediaHub hub) => hub.id == _continueWatchingHubId || hub.id == _nextUpHubId;

  void _setSpotlightItem(MediaItem item) => _spotlight.select(item);

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
  }

  void _focusTopActions() {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final actionBar = _actionBarKey.currentState;
    if (actionBar != null) {
      actionBar.requestFocusOnFirst();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      _actionBarKey.currentState?.requestFocusOnFirst();
    });
  }

  void _focusTopBoundary() {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    if (PlatformDetector.isTV()) {
      _focusTopActions();
    } else if (_isHeroSectionVisible) {
      _heroFocusNode.requestFocus();
    } else {
      _focusTopActions();
    }
    _scrollToTop();
  }

  void _focusContentFromAppBar() {
    if (PlatformDetector.isTV()) {
      _focusTvBrowseRailWhenReady(immediate: true);
      return;
    }

    if (_isHeroSectionVisible) {
      _heroFocusNode.requestFocus();
      return;
    }

    final keys = _allHubKeys;
    if (keys.isNotEmpty) {
      keys.first.currentState?.requestFocusFromMemory();
    }
  }

  void _focusTvBrowseRailWhenReady({bool immediate = false}) {
    if (!PlatformDetector.isTV()) return;
    if (!_isTabVisible || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      _pendingTvBrowseRailFocus = false;
      return;
    }

    _pendingTvBrowseRailFocus = true;
    _railClaimFocusOrigin = FocusManager.instance.primaryFocus;
    if (immediate && _tvBrowseHubs.isNotEmpty) {
      final rail = _tvBrowseRailKey.currentState;
      if (rail != null) {
        _pendingTvBrowseRailFocus = false;
        rail.requestFocus();
        return;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_isTabVisible || !(ModalRoute.of(context)?.isCurrent ?? false)) {
        _pendingTvBrowseRailFocus = false;
        return;
      }
      if (_tvBrowseHubs.isEmpty) return;
      final rail = _tvBrowseRailKey.currentState;
      if (rail == null) return;
      _pendingTvBrowseRailFocus = false;
      rail.requestFocus();
    });
  }

  /// A rail-focus request stays armed while the rail has no hubs to focus
  /// (empty first load), so hubs landing later still receive it. It must not
  /// outlive the user's own navigation: hubs arriving minutes later would
  /// yank the remote off a sidebar item the user has since moved to.
  ///
  /// Where focus *sits* cannot tell those apart — MainScreen hands a tab over
  /// while focus is still on the sidebar item that selected it, and that
  /// request is as live as one made from a bare scope. What distinguishes a
  /// stale claim is that focus *moved* after the request was armed and now
  /// rests on a control off this screen. A bare scope — MainScreen's content
  /// scope before any child has focus — is "nowhere yet", not a destination.
  bool get _railClaimAbandoned {
    final node = FocusManager.instance.primaryFocus;
    if (identical(node, _railClaimFocusOrigin)) return false;
    final focusContext = node?.context;
    if (node == null || node is FocusScopeNode || focusContext == null) return false;
    return !identical(focusContext.findAncestorStateOfType<_DiscoverScreenState>(), this);
  }

  void _applyPendingTvBrowseRailFocus() {
    if (!_pendingTvBrowseRailFocus) return;
    if (_railClaimAbandoned) {
      _pendingTvBrowseRailFocus = false;
      return;
    }
    _focusTvBrowseRailWhenReady();
  }

  /// Handle vertical navigation between hubs
  /// Returns true if the navigation was handled
  bool _handleVerticalNavigation(int hubIndex, bool isUp) {
    final keys = _allHubKeys;
    return navigateVerticalHubRows(
      hubCount: keys.length,
      hubIndex: hubIndex,
      isUp: isUp,
      onTopBoundary: _focusTopBoundary,
      requestFocus: (targetIndex) {
        keys[targetIndex].currentState?.requestFocusFromMemory();
      },
    );
  }

  void _navigateToSidebar() {
    MainScreenFocusScope.focusSidebarOf(context);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _heroFocusNode = FocusNode(debugLabel: 'hero_section');
    _heroFocusNode.addListener(_onHeroFocusChanged);
    _discover = context.read<DiscoverProvider>();
    _seenLoadGeneration = _discover.loadGeneration;
    _discover.addListener(_onDiscoverChanged);
    _updateHubKeys();
    unawaited(_discover.load());
    _startAutoScroll();
  }

  /// Mirror provider changes into this state's UI concerns: rebuild, apply
  /// pending TV-rail focus, and keep the hero carousel index in sync — a
  /// fresh [DiscoverProvider.load] resets it, a background Continue Watching
  /// refresh only clamps it.
  /// Everything the build reads from the provider (list identities — the
  /// provider replaces lists on change — plus the scalar flags). Notifies
  /// that leave this unchanged (e.g. a watch-state-driven Continue Watching
  /// refresh that found nothing new) skip the setState so the whole screen —
  /// TV rail included — is not rebuilt for nothing.
  Object get _renderSignature => (
    _onDeck,
    _discover.bannerSlides,
    _hubs,
    _hasMoreContinueWatching,
    _isLoading,
    _areHubsLoading,
    _discover.errorMessage,
    _discover.home,
    _discover.homeFromAccount,
    _discover.sectionCardStyle(HomeLayout.resume),
    _discover.sectionCardStyle(HomeLayout.nextUp),
    _discover.layoutRevision,
  );

  Object? _seenRenderSignature;

  void _onDiscoverChanged() {
    if (!mounted) return;
    final generation = _discover.loadGeneration;
    final isNewLoad = generation != _seenLoadGeneration;
    _seenLoadGeneration = generation;
    final heroOutOfBounds = _heroIndex.value >= _heroSlides.length;
    final signature = _renderSignature;
    final renderChanged = isNewLoad || heroOutOfBounds || signature != _seenRenderSignature;
    _seenRenderSignature = signature;

    if (renderChanged) {
      setState(() {
        if (isNewLoad || heroOutOfBounds) _heroIndex.value = 0;
        _updateHubKeys();
      });
    }
    _applyPendingTvBrowseRailFocus();

    if ((isNewLoad || heroOutOfBounds) && _heroController.hasClients && _heroSlides.isNotEmpty) {
      _heroController.jumpToPage(0);
    }
    // Focus hero when fresh content lands, but only if no modal route is on top
    if (isNewLoad &&
        !PlatformDetector.isTV() &&
        _heroSlides.isNotEmpty &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      _heroFocusNode.requestFocus();
    }

    // On initial load, focus content so the user doesn't start on the toolbar
    if (!_initialLoadComplete) {
      if (PlatformDetector.isTV() && (_onDeck.isNotEmpty || _hubs.isNotEmpty)) {
        _initialLoadComplete = true;
        _focusTvBrowseRailWhenReady();
      } else if (!PlatformDetector.isTV() && _heroSlides.isNotEmpty) {
        _initialLoadComplete = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
          if (_heroFocusNode.canRequestFocus) {
            _heroFocusNode.requestFocus();
          }
        });
      }
    }
  }

  void _onHeroFocusChanged() {
    if (!PlatformDetector.isTV()) return;

    if (_heroFocusNode.hasFocus) {
      _heroFocusPausedAutoScroll = true;
      _autoScrollTimer?.cancel();
      _stopIndicatorProgress();
      return;
    }

    if (_heroFocusPausedAutoScroll) {
      _heroFocusPausedAutoScroll = false;
      if (_isTabVisible && !_isAutoScrollPaused) _startAutoScroll();
    }
  }

  /// Handle key events for the hero section.
  KeyEventResult _handleHeroKeyEvent(FocusNode node, KeyEvent event) {
    final backResult = handleBackKeyAction(event, _navigateToSidebar);
    if (backResult != KeyEventResult.ignored) return backResult;

    return dpadKeyHandler(
      onDown: () {
        final keys = _allHubKeys;
        if (keys.isNotEmpty) keys.first.currentState?.requestFocusFromMemory();
      },
      onUp: _focusTopActions,
      onLeft: () {
        if (_heroIndex.value > 0) {
          _heroController.previousPage(duration: tokens(context).slow, curve: Curves.easeInOut);
        } else {
          _navigateToSidebar();
        }
      },
      onRight: () {
        if (_heroIndex.value < _heroSlides.length - 1) {
          _heroController.nextPage(duration: tokens(context).slow, curve: Curves.easeInOut);
        }
      },
      onSelect: () {
        final heroIndex = _heroIndex.value;
        final slides = _heroSlides;
        if (heroIndex < slides.length) _activateSlide(slides[heroIndex]);
      },
    )(node, event);
  }

  @override
  void dispose() {
    _discover.removeListener(_onDiscoverChanged);
    WidgetsBinding.instance.removeObserver(this);
    _autoScrollTimer?.cancel();
    _indicatorTimer?.cancel();
    _spotlight.dispose();
    _indicatorProgress.dispose();
    _heroIndex.dispose();
    _heroController.dispose();
    _scrollController.dispose();
    _heroFocusNode.removeListener(_onHeroFocusChanged);
    _heroFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Restart auto-scroll only if discover tab is visible
      if (_isTabVisible && !_isAutoScrollPaused) _startAutoScroll();
      // Stale hubs refetch on every resume — cheap timestamp check, and a
      // desktop window-focus gain after hours away should refresh too (#1646).
      final startedFullPass = _discover.refreshIfStale();
      // Refresh continue watching on mobile only
      // (on desktop, "resumed" fires on every window focus gain)
      if (!startedFullPass && (Platform.isIOS || Platform.isAndroid)) {
        unawaited(_discover.refreshContinueWatching());
      }
    } else if (state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      // Stop animations to prevent scroll state corruption while backgrounded
      _autoScrollTimer?.cancel();
      _stopIndicatorProgress();
    }
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    if (PlatformDetector.isTV()) return;
    if (_isAutoScrollPaused) return;

    _startIndicatorProgress();
    _autoScrollTimer = Timer.periodic(_heroAutoScrollDuration, (timer) {
      final count = _heroSlides.length;
      if (count == 0 || !_heroController.hasClients || _isAutoScrollPaused) {
        return;
      }

      // Validate current index is within bounds before calculating next page
      if (_heroIndex.value >= count) _heroIndex.value = 0;

      final nextPage = (_heroIndex.value + 1) % count;
      _heroController.animateToPage(nextPage, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      // Wait for page transition to complete before resetting progress
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && !_isAutoScrollPaused) {
          _startIndicatorProgress();
        }
      });
    });
  }

  void _startIndicatorProgress() {
    if (!mounted) return;
    _indicatorTimer?.cancel();
    _indicatorProgress.value = 0.0;
    final totalSteps = _heroAutoScrollDuration.inMilliseconds ~/ _indicatorUpdateInterval.inMilliseconds;
    int step = 0;
    _indicatorTimer = Timer.periodic(_indicatorUpdateInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      step++;
      _indicatorProgress.value = (step / totalSteps).clamp(0.0, 1.0);
      if (step >= totalSteps) {
        timer.cancel();
      }
    });
  }

  void _stopIndicatorProgress() {
    _indicatorTimer?.cancel();
  }

  void _resetAutoScrollTimer() {
    _autoScrollTimer?.cancel();
    _startAutoScroll();
  }

  void _pauseAutoScroll() {
    setState(() {
      _isAutoScrollPaused = true;
    });
    _autoScrollTimer?.cancel();
    _stopIndicatorProgress();
  }

  void _resumeAutoScroll() {
    setState(() {
      _isAutoScrollPaused = false;
    });
    _startAutoScroll();
  }

  @override
  void onTabHidden() {
    _isTabVisible = false;
    _pendingTvBrowseRailFocus = false;
    _autoScrollTimer?.cancel();
    _stopIndicatorProgress();
  }

  @override
  void onTabShown() {
    _isTabVisible = true;
    _discover.refreshIfStale();
    if (!_isAutoScrollPaused) {
      _startAutoScroll();
    }
  }

  @override
  void focusActiveTabIfReady() {
    if (PlatformDetector.isTV()) {
      _focusTvBrowseRailWhenReady();
      return;
    }
    _focusTopBoundary();
  }

  // Helper method to calculate visible dot range (max 5 dots)
  ({int start, int end}) _getVisibleDotRange() {
    final totalDots = _heroSlides.length;
    if (totalDots <= 5) {
      return (start: 0, end: totalDots - 1);
    }

    // Center the active dot when possible
    final center = _heroIndex.value;
    final int start = (center - 2).clamp(0, totalDots - 5);
    final int end = start + 4; // 5 dots total (0-4 inclusive)

    return (start: start, end: end);
  }

  // Helper method to determine dot size based on position
  double _getDotSize(int dotIndex, int start, int end) {
    final totalDots = _heroSlides.length;

    // If we have 5 or fewer dots, all are full size (8px)
    if (totalDots <= 5) {
      return 8.0;
    }

    // First and last visible dots are smaller if there are more items beyond them
    final isFirstVisible = dotIndex == start && start > 0;
    final isLastVisible = dotIndex == end && end < totalDots - 1;

    if (isFirstVisible || isLastVisible) {
      return 5.0; // Smaller edge dots
    }

    return 8.0; // Normal size
  }

  @override
  void manualRefresh() => unawaited(_refreshFromToolbar());

  Future<void> _refreshFromToolbar() async {
    final outcome = await _discover.refreshNow();
    if (!mounted) return;
    switch (outcome) {
      case DiscoverRefreshOutcome.failed:
        showErrorSnackBar(context, t.errors.unableToLoad(context: t.discover.title));
      case DiscoverRefreshOutcome.degraded:
        appLogger.w('Discover refresh completed with partial server failures');
      case DiscoverRefreshOutcome.cancelled:
      case DiscoverRefreshOutcome.refreshed:
        break;
    }
  }

  // Public method to refresh content (for normal navigation)
  @override
  void refresh() {
    // A stale-resume refresh must also refetch the home hubs; otherwise new
    // server-side media never appears until a restart (#1646). When fresh,
    // only Continue Watching refetches — one on-deck call, zero hub calls.
    if (_discover.refreshIfStale()) return;
    unawaited(_discover.refreshContinueWatching());
  }

  // Public method to fully reload all content (for profile switches)
  @override
  void fullRefresh() {
    unawaited(_discover.load());
  }

  @override
  void primeRefresh() {
    // `initState` already fired `load()`. On cold start that pass is still
    // running when the online-entry hook primes the tab, and asking again only
    // queues an identical trailing pass — the whole home fan-out twice (#1784).
    // When nothing is in flight (reconnect-from-offline, or a first pass that
    // gave up because no server was online yet) a real refresh is still owed.
    if (_discover.isLoadInFlight) return;
    fullRefresh();
  }

  /// Whether the loaded hubs span more than one connected server.
  bool _hubsSpanMultipleServers() {
    final serverIds = _hubs.where((hub) => hub.serverId != null).map((hub) => hub.serverId).toSet();
    return serverIds.length > 1;
  }

  Future<void> _handleLogout() async {
    final confirm = await showConfirmDialog(
      context,
      title: t.common.logout,
      message: t.messages.logoutConfirm,
      confirmText: t.common.logout,
      isDestructive: true,
    );

    if (confirm && mounted) {
      await logoutAllProfiles(context);
    }
  }

  void _handleSwitchProfile(BuildContext context) {
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute(builder: (context) => const ProfileSwitchScreen()));
  }

  void _handleOpenSettings(BuildContext context) {
    final mainScope = MainScreenFocusScope.of(context, listen: false);
    if (mainScope != null) {
      mainScope.openSettings?.call();
      return;
    }

    Navigator.push(context, buildSettingsRoute());
  }

  /// Build the [FocusableAction] wrapping the user menu.
  /// Pulls live state from [ActiveProfileProvider]; the menu reuses
  /// [_userMenuItems] for the menu contents so d-pad and tap paths
  /// stay in sync.
  FocusableAction _buildUserMenuAction(BuildContext context) {
    final activeProvider = context.watch<ActiveProfileProvider>();
    final active = activeProvider.active;
    final profiles = activeProvider.profiles;

    return FocusableAction(
      onPressed: _switchingProfile ? null : () => _userMenuKey.currentState?.showButtonMenu(focusFirstItem: true),
      child: AppMenuButton<String>(
        key: _userMenuKey,
        enabled: !_switchingProfile,
        icon: active != null
            ? ProfileAvatar(profile: active, size: 32, avatarUrl: activeProvider.avatarUrlFor(active.id))
            : const AppIcon(Symbols.account_circle_rounded, fill: 1, size: 32, color: Colors.white),
        tooltip: t.profiles.sectionTitle,
        adaptiveSheet: true,
        anchorAlignment: AppMenuAnchorAlignment.end,
        onSelected: (value) => unawaited(_handleUserMenuAction(context, value)),
        entriesBuilder: (context) =>
            _userMenuItems(context, activeProfile: active, profiles: profiles, activeProvider: activeProvider),
      ),
    );
  }

  List<AppMenuEntry<String>> _userMenuItems(
    BuildContext context, {
    required Profile? activeProfile,
    required List<Profile> profiles,
    required ActiveProfileProvider activeProvider,
  }) {
    final theme = Theme.of(context);
    final switchable = profiles.where((p) => p.id != activeProfile?.id).toList();

    return [
      for (final p in switchable)
        AppMenuItem<String>(
          value: 'profile:${p.id}',
          leading: ProfileAvatar(profile: p, size: 24, avatarUrl: activeProvider.avatarUrlFor(p.id)),
          label: p.displayName,
          trailing: p.isPinProtected
              ? AppIcon(Symbols.lock_rounded, fill: 1, size: 14, color: theme.colorScheme.onSurfaceVariant)
              : null,
        ),
      if (switchable.isNotEmpty) const AppMenuDivider(),
      AppMenuItem<String>(value: 'manage_profiles', icon: Symbols.group_rounded, label: t.profiles.sectionTitle),
      AppMenuItem<String>(value: 'settings', icon: Symbols.settings_rounded, label: t.common.settings),
      AppMenuItem<String>(value: 'logout', icon: Symbols.logout_rounded, label: t.common.logout),
    ];
  }

  Future<void> _handleUserMenuAction(BuildContext context, String value) async {
    if (_switchingProfile) return;
    if (value == 'logout') {
      unawaited(_handleLogout());
      return;
    }
    if (value == 'manage_profiles') {
      _handleSwitchProfile(context);
      return;
    }
    if (value == 'settings') {
      _handleOpenSettings(context);
      return;
    }
    if (value.startsWith('profile:')) {
      final id = value.substring('profile:'.length);
      final active = context.read<ActiveProfileProvider>();
      final target = active.profiles.where((p) => p.id == id).firstOrNull;
      if (target == null) return;
      await _switchProfileFromMenu(target);
    }
  }

  Future<void> _switchProfileFromMenu(Profile profile) async {
    if (_switchingProfile) return;
    setState(() => _switchingProfile = true);
    try {
      await switchProfileFromUi(context, profile);
    } finally {
      if (mounted) {
        setState(() => _switchingProfile = false);
      }
    }
  }

  Widget _buildOverlaidAppBar() {
    final colorScheme = Theme.of(context).colorScheme;
    final foregroundColor = colorScheme.onSurface;
    return ToolbarScrim(
      child: Row(
        children: [
          // No "Discover" title on TVs, phones or tablets (Adrian, 2026-10-16:
          // take it out on mobile); the PC keeps it.
          if (!PlatformDetector.isTV() && !PlatformDetector.isMobile(context))
            Text(
              t.discover.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: foregroundColor, fontWeight: .bold),
            ),
          const Spacer(),
          // TV only: a fullscreen leanback app hides the system clock, while a
          // phone status bar and a desktop menu bar already show one.
          if (PlatformDetector.isTV()) ...[
            SystemClock(
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: foregroundColor, fontWeight: .w500),
            ),
            const SizedBox(width: 12),
          ],
          Consumer2<WatchTogetherProvider, CompanionRemoteProvider>(
            builder: (context, watchTogether, companionRemote, _) {
              final isDesktop = PlatformDetector.shouldActAsRemoteHost(context);
              void openWatchTogether() =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const WatchTogetherScreen()));
              void openCompanionRemote() {
                if (isDesktop) {
                  RemoteSessionDialog.show(context);
                } else {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const MobileRemoteScreen()));
                }
              }

              return FocusableActionBar(
                key: _actionBarKey,
                onNavigateLeft: _navigateToSidebar,
                onNavigateDown: _focusContentFromAppBar,
                actions: [
                  // Old School (PLAN_SHA_21): phones and tablets have no side
                  // rail, so its way in is here, beside Refresh (Adrian,
                  // 2026-10-10).
                  if (PlatformDetector.isMobile(context) && oldSchoolAvailable(context))
                    FocusableAction(
                      icon: Symbols.tv_rounded,
                      iconColor: foregroundColor,
                      tooltip: t.oldSchool.title,
                      onPressed: () => unawaited(openOldSchool(context)),
                    ),
                  FocusableAction(icon: Symbols.refresh_rounded, iconColor: foregroundColor, onPressed: manualRefresh),
                  // Watch Together
                  FocusableAction(
                    onPressed: openWatchTogether,
                    child: Stack(
                      children: [
                        IconButton(
                          icon: AppIcon(
                            Symbols.group_rounded,
                            fill: watchTogether.isInSession ? 1 : 0,
                            color: watchTogether.isInSession ? colorScheme.primary : foregroundColor,
                          ),
                          onPressed: openWatchTogether,
                          tooltip: t.watchTogether.title,
                        ),
                        if (watchTogether.isInSession && watchTogether.participantCount > 1)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: const BorderRadius.all(Radius.circular(8)),
                              ),
                              child: Text(
                                '${watchTogether.participantCount}',
                                style: TextStyle(color: colorScheme.onPrimary, fontSize: 10, fontWeight: .bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Companion Remote
                  FocusableAction(
                    onPressed: openCompanionRemote,
                    child: Stack(
                      children: [
                        IconButton(
                          icon: AppIcon(
                            Symbols.phone_android_rounded,
                            fill: companionRemote.isConnected ? 1 : 0,
                            color: companionRemote.isConnected ? colorScheme.primary : foregroundColor,
                          ),
                          onPressed: openCompanionRemote,
                          tooltip: t.companionRemote.title,
                        ),
                        if (companionRemote.isConnected)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.fromBorderSide(BorderSide(color: foregroundColor, width: 1)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Server Tasks — Plex-only (`/activities` API has no
                  // Jellyfin equivalent), hide the button entirely on
                  // Jellyfin-only profiles so the chrome doesn't show
                  // a permanently empty popover.
                  if (PlatformDetector.isDesktop(context) &&
                      context.select<MultiServerProvider, bool>((p) => p.hasOnlinePlexServers))
                    FocusableAction(
                      onPressed: () => _serverActivitiesButtonKey.currentState?.togglePanel(),
                      child: ServerActivitiesButton(key: _serverActivitiesButtonKey),
                    ),
                  // User menu — profiles + sign out
                  _buildUserMenuAction(context),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SettingsBuilder(
      prefs: const [
        SettingsService.showHeroSection,
        SettingsService.hideSpoilers,
        SettingsService.libraryDensity,
        SettingsService.episodePosterMode,
      ],
      builder: (context) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final showHeroSection = _heroOn;

    if (PlatformDetector.isTV()) {
      return _buildTvContent(context);
    }

    final hubsSpanMultipleServers = _hubsSpanMultipleServers();

    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final theme = Theme.of(context);
    final rows = _homeRows;
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Hero Section (Continue Watching) - at top of screen
              Builder(
                builder: (context) {
                  if (_heroSlides.isNotEmpty && showHeroSection) {
                    return _buildHeroSection();
                  }
                  // Add top padding when hero is not shown
                  return SliverToBoxAdapter(
                    child: SizedBox(height: kToolbarHeight + MediaQuery.paddingOf(context).top + 16),
                  );
                },
              ),
              if (_isLoading) LoadingIndicatorBox.sliver,
              if (_errorMessage != null) SliverErrorState(message: _errorMessage!, onRetry: _discover.load),
              if (!_isLoading && _errorMessage == null) ...[
                for (int i = 0; i < rows.length; i++)
                  SliverToBoxAdapter(
                    child: _isOnDeckHub(rows[i].hub)
                        ? HubSection(
                            key: rows[i].key,
                            hub: rows[i].hub,
                            focusMemory: _hubFocusMemory,
                            icon: hubIconFor(rows[i].hub),
                            onRefresh: _discover.updateItem,
                            onRemoveFromContinueWatching: _discover.refreshContinueWatching,
                            isInContinueWatching: true,
                            loadMoreItems: () => _loadAllOnDeck(rows[i].hub.id),
                            onVerticalNavigation: (isUp) => _handleVerticalNavigation(i, isUp),
                            onNavigateUp: i == 0 ? _focusTopBoundary : null,
                            onNavigateToSidebar: _navigateToSidebar,
                            extraLeadingInset: discoverRowExtraInset(isTv: PlatformDetector.isTV()),
                          )
                        : HubSection(
                            key: rows[i].key,
                            hub: rows[i].hub,
                            focusMemory: _hubFocusMemory,
                            icon: hubIconFor(rows[i].hub),
                            showServerName: hubsSpanMultipleServers,
                            onRefresh: _discover.updateItem,
                            onVerticalNavigation: (isUp) => _handleVerticalNavigation(i, isUp),
                            onNavigateUp: i == 0 ? _focusTopBoundary : null,
                            onNavigateToSidebar: _navigateToSidebar,
                            extraLeadingInset: discoverRowExtraInset(isTv: PlatformDetector.isTV()),
                          ),
                  ),

                // Show loading skeleton for hubs while they're loading
                if (_areHubsLoading && _hubs.isEmpty)
                  for (int i = 0; i < 3; i++)
                    SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Container(
                              width: 200,
                              height: 24,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: const BorderRadius.all(Radius.circular(4)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 200,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: 5,
                                itemBuilder: (context, index) {
                                  return Container(
                                    margin: const EdgeInsets.only(right: 12),
                                    width: 140,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(tokens(context).radiusSm),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                if (rows.isEmpty && !_isHeroSectionVisible && !_areHubsLoading)
                  SliverEmptyState(
                    message: t.discover.noContentAvailable,
                    subtitle: t.discover.addMediaToLibraries,
                    icon: Symbols.movie_rounded,
                  ),

                SliverToBoxAdapter(child: SizedBox(height: 24 + bottomPadding)),
              ],
            ],
          ),
          // Overlaid app bar — excluded from default focus traversal so that
          // initial/tab-switch focus lands on content (hero/hubs), not the toolbar.
          // Toolbar buttons are still reachable via explicit UP from hero section.
          Positioned(top: 0, left: 0, right: 0, child: ExcludeFocusTraversal(child: _buildOverlaidAppBar())),
          if (_switchingProfile) const ProfileSwitchingOverlay(),
        ],
      ),
    );
  }

  // Cached so unrelated _buildTvContent rebuilds (loading flags, spotlight
  // geometry) hand Element.updateChild the identical widget instance and the
  // whole rail subtree is skipped. Rebuilt only when its actual inputs change.
  TvBrowseRail? _tvBrowseRailWidget;
  (List<MediaHub>, bool)? _tvBrowseRailWidgetKey;

  Widget _cachedTvBrowseRail(List<MediaHub> browseHubs, {required bool showServerName}) {
    final key = (browseHubs, showServerName);
    if (_tvBrowseRailWidget != null && key == _tvBrowseRailWidgetKey) return _tvBrowseRailWidget!;
    _tvBrowseRailWidgetKey = key;
    return _tvBrowseRailWidget = TvBrowseRail(
      key: _tvBrowseRailKey,
      hubs: browseHubs,
      // The first of Continue Watching and Next Up on screen.
      initialHubId: browseHubs.where(_isOnDeckHub).firstOrNull?.id ?? _continueWatchingHubId,
      focusMemory: _hubFocusMemory,
      showServerName: showServerName,
      iconForHub: (hub, _) => hubIconFor(hub),
      onFocusedItemChanged: _setSpotlightItem,
      onRefresh: _discover.updateItem,
      onRemoveFromContinueWatching: _discover.refreshContinueWatching,
      isContinueWatchingHub: (hub) => hub.isContinueWatchingHub || _isOnDeckHub(hub),
      usesContinueWatchingAction: (hub) => hub.usesContinueWatchingAction,
      loadMoreItems: (hub) => _isOnDeckHub(hub) ? _loadAllOnDeck(hub.id) : Future.value(hub.items),
      onNavigateUp: _focusTopActions,
      onNavigateToSidebar: _navigateToSidebar,
      tallPosterScale: TvBrowseRailLayout.compactTallPosterScale,
    );
  }

  Widget _buildTvContent(BuildContext context) {
    final svc = SettingsService.instance;
    final hideSpoilers = svc.read(SettingsService.hideSpoilers);
    final hubsSpanMultipleServers = _hubsSpanMultipleServers();
    final browseHubs = _tvBrowseHubs;

    return TvSpotlightScaffold(
      hubs: browseHubs,
      spotlightListenable: _spotlight,
      resolveSpotlight: () => _spotlight.resolve(browseHubs),
      resolveClient: _getMediaClientForItem,
      hideSpoilers: hideSpoilers,
      foreground: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          if (_isLoading || (_areHubsLoading && browseHubs.isEmpty)) const Center(child: CircularProgressIndicator()),
          if (_errorMessage != null)
            ErrorStateWidget(
              message: _errorMessage!,
              icon: Symbols.error_outline_rounded,
              onRetry: _discover.load,
              actionAutofocus: true,
              actionUseBackgroundFocus: true,
            ),
          if (!_isLoading && _errorMessage == null && browseHubs.isEmpty && !_areHubsLoading)
            EmptyStateWidget(
              message: t.discover.noContentAvailable,
              subtitle: t.discover.addMediaToLibraries,
              icon: Symbols.movie_rounded,
            ),
          if (browseHubs.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _cachedTvBrowseRail(browseHubs, showServerName: hubsSpanMultipleServers),
            ),
          TvToolbarOverlay(child: _buildOverlaidAppBar()),
          if (_switchingProfile) const ProfileSwitchingOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    final statusBarHeight = MediaQuery.paddingOf(context).top;
    final useSideNav = PlatformDetector.shouldUseSideNavigation(context);
    final isTv = PlatformDetector.isTV();
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    // Mobile keeps its fixed hero, except that a landscape phone is shorter
    // than the hero itself; fill the viewport there and let the item compact.
    // On a desktop the banner's poster and text stop growing at 1080p, so a
    // taller window only added empty art; cap it at the poster's 450 plus the
    // top bar, the dots and some room, and let the rows below move up
    // (Adrian, 2026-11-06).
    final heroHeight = isTv
        ? viewportHeight * 0.82
        : useSideNav
        ? (PlatformDetector.isDesktopOS() ? math.min(viewportHeight * 0.75, 660.0) : viewportHeight * 0.75)
        : isLandscape
        ? math.min(500 + statusBarHeight, viewportHeight)
        : 500 + statusBarHeight;
    return SliverToBoxAdapter(
      child: Focus(
        focusNode: _heroFocusNode,
        onKeyEvent: _handleHeroKeyEvent,
        child: SizedBox(
          height: heroHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The art of the slide on screen, fading into its neighbour's
              // in step with the swipe, under pages that carry only the text.
              Positioned.fill(
                child: ClipRect(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_heroController, _heroIndex]),
                    builder: (context, _) {
                      final slides = _heroSlides;
                      if (slides.isEmpty) return const SizedBox.shrink();
                      final position = _heroController.hasClients && _heroController.position.hasContentDimensions
                          ? (_heroController.page ?? _heroIndex.value.toDouble())
                          : _heroIndex.value.toDouble();
                      final page = position.clamp(0.0, (slides.length - 1).toDouble());
                      final lower = page.floor();
                      final upper = page.ceil();
                      final mix = page - lower;
                      Widget layer(int index, double opacity) => KeyedSubtree(
                        key: ValueKey(index),
                        child: Opacity(opacity: opacity, child: _buildSlideBackdrop(slides[index], heroHeight)),
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [layer(lower, 1), if (upper != lower && mix > 0) layer(upper, mix)],
                      );
                    },
                  ),
                ),
              ),
              PageView.builder(
                controller: _heroController,
                itemCount: _heroSlides.length,
                onPageChanged: (index) {
                  if (index >= 0 && index < _heroSlides.length) {
                    _heroIndex.value = index;
                    _resetAutoScrollTimer();
                  }
                },
                itemBuilder: (context, index) {
                  final slide = _heroSlides[index];
                  return slide.kind == BannerKind.onDeck || PlatformDetector.isTV()
                      ? _buildHeroItem(slide.item, heroHeight)
                      : _buildBannerSlide(slide, heroHeight);
                },
              ),
              // Page indicators with animated progress and pause/play button.
              // Hidden on TV only (issue #600: pointer-only control unreachable
              // via d-pad) — never gated on transient input mode, which back-key
              // events, BT keyboards, and gamepads can flip on phones/desktop.
              if (!isTv)
                Positioned(
                  bottom: 16,
                  left: -26,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: .center,
                    children: [
                      // Pause/Play button
                      ClickableCursor(
                        child: GestureDetector(
                          onTap: () {
                            if (_isAutoScrollPaused) {
                              _resumeAutoScroll();
                            } else {
                              _pauseAutoScroll();
                            }
                          },
                          child: AppIcon(
                            _isAutoScrollPaused ? Symbols.play_arrow_rounded : Symbols.pause_rounded,
                            fill: 1,
                            color: Theme.of(context).colorScheme.onSurface,
                            size: 18,
                            semanticLabel: _isAutoScrollPaused
                                ? t.accessibility.autoScrollPlay
                                : t.accessibility.autoScrollPause,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ValueListenableBuilder<int>(
                        valueListenable: _heroIndex,
                        builder: (context, heroIndex, _) {
                          final range = _getVisibleDotRange();
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(range.end - range.start + 1, (i) {
                              final index = range.start + i;
                              final isActive = heroIndex == index;
                              final dotSize = _getDotSize(index, range.start, range.end);

                              return isActive
                                  ? ValueListenableBuilder<double>(
                                      valueListenable: _indicatorProgress,
                                      builder: (context, progress, child) {
                                        final maxWidth = dotSize * 3;
                                        final fillWidth = dotSize + ((maxWidth - dotSize) * progress);
                                        final onSurface = Theme.of(context).colorScheme.onSurface;
                                        return Container(
                                          margin: const EdgeInsets.symmetric(horizontal: 4),
                                          width: maxWidth,
                                          height: dotSize,
                                          decoration: BoxDecoration(
                                            color: onSurface.withValues(alpha: 0.4),
                                            borderRadius: BorderRadius.circular(dotSize / 2),
                                          ),
                                          child: Align(
                                            alignment: .centerLeft,
                                            child: Container(
                                              width: fillWidth,
                                              height: dotSize,
                                              decoration: BoxDecoration(
                                                color: onSurface,
                                                borderRadius: BorderRadius.circular(dotSize / 2),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : AnimatedContainer(
                                      duration: tokens(context).slow,
                                      curve: Curves.easeInOut,
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      width: dotSize,
                                      height: dotSize,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                                        borderRadius: BorderRadius.circular(dotSize / 2),
                                      ),
                                    );
                            }),
                          );
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroItem(MediaItem heroItem, double heroHeight) {
    final heroClient = _getMediaClientForItem(heroItem);
    final isEpisode = heroItem.isEpisode;
    final showName = heroItem.grandparentTitle ?? heroItem.displayTitle;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isLargeScreen = ScreenBreakpoints.isWideTabletOrLarger(screenWidth);
    final isTv = PlatformDetector.isTV();
    final alignLeft = isTv || isLargeScreen;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // A landscape phone hands the hero the whole ~400dp viewport; the usual
    // logo and bottom offset would push the content up into the top bar.
    final compact = !isTv && heroHeight < 450;
    final heroLogoWidth = isTv ? TvLayoutConstants.heroLogoWidth : 400.0;
    final heroLogoHeight = isTv
        ? TvLayoutConstants.heroLogoHeight
        : compact
        ? 80.0
        : 120.0;
    final heroTitleStyle = theme.textTheme.displaySmall?.copyWith(
      color: colorScheme.onSurface,
      fontWeight: .bold,
      fontSize: (isTv ? 52 : theme.textTheme.displaySmall?.fontSize ?? 36) * _bannerTextScale,
      shadows: [Shadow(color: colorScheme.surface.withValues(alpha: 0.8), blurRadius: 8)],
    );

    final contentTypeLabel = heroItem.isMovie ? t.discover.movie : t.discover.tvShow;

    final hideSpoilers = SettingsService.instance.read(SettingsService.hideSpoilers);
    final shouldHideSpoiler = hideSpoilers && heroItem.shouldHideSpoiler;

    final heroLabel = isEpisode ? "${heroItem.grandparentTitle}, ${heroItem.title}" : heroItem.title;

    return Semantics(
      label: heroLabel,
      button: true,
      hint: t.accessibility.tapToPlay,
      child: ClickableCursor(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            appLogger.d('Activating hero item: ${heroItem.title}');
            navigateToMediaItem(context, heroItem, playDirectly: true);
          },
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              // Content with responsive alignment
              Positioned(
                bottom: isTv
                    ? 88
                    : compact
                    ? 24
                    : isLargeScreen
                    ? 80
                    : 50,
                left: 0,
                right: isTv
                    ? screenWidth * 0.36
                    : isLargeScreen
                    ? 200
                    : 0,
                // Horizontal-only SafeArea: the PageView artwork behind stays
                // full-bleed; the foreground text/buttons clear the landscape
                // notch. Vertical placement is handled by `bottom` above.
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: .symmetric(
                      horizontal: isTv
                          ? TvLayoutConstants.horizontalInset
                          : isLargeScreen
                          ? 40
                          : 24,
                    ),
                    child: Align(
                      alignment: alignLeft ? Alignment.centerLeft : Alignment.center,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isTv ? TvLayoutConstants.heroContentMaxWidth : double.infinity,
                        ),
                        child: Column(
                          crossAxisAlignment: alignLeft ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                          mainAxisSize: .min,
                          children: [
                            // Show logo, falling back to the name/title. The
                            // logo keeps its slot; the title gets a wider one.
                            LayoutBuilder(
                              builder: (context, constraints) => ClearLogoImage(
                                client: heroClient,
                                logoPath: heroItem.clearLogoPath,
                                width: math.min(heroLogoWidth, constraints.maxWidth),
                                height: heroLogoHeight,
                                fallbackWidth: ClearLogoImage.fallbackWidthFor(
                                  logoWidth: heroLogoWidth,
                                  available: constraints.maxWidth,
                                ),
                                alignment: alignLeft ? Alignment.bottomLeft : Alignment.bottomCenter,
                                // The hero scrim washes artwork toward the scaffold
                                // background; light themes recolor light-toned logos.
                                logoToneTarget: logoToneTargetFor(
                                  surface: theme.scaffoldBackgroundColor,
                                  foreground: colorScheme.onSurface,
                                ),
                                fallbackBuilder: (context) => FittingTitleText(
                                  showName,
                                  style: heroTitleStyle,
                                  textAlign: alignLeft ? TextAlign.left : TextAlign.center,
                                  alignment: alignLeft ? Alignment.centerLeft : Alignment.center,
                                ),
                              ),
                            ),

                            // Metadata as dot-separated text with content type
                            if (heroItem.year != null || heroItem.contentRating != null || heroItem.rating != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                [
                                  contentTypeLabel,
                                  if (heroItem.rating != null) '★ ${formatRating(heroItem.rating!)}',
                                  if (heroItem.contentRating != null) formatContentRating(heroItem.contentRating!),
                                  if (heroItem.year != null) heroItem.year.toString(),
                                ].join(' • '),
                                style: TextStyle(
                                  color: colorScheme.onSurface,
                                  fontSize:
                                      (isTv ? 18 : (PlatformDetector.isMobile(context) ? _phoneBannerMetaSize : 14)) *
                                      _bannerTextScale,
                                  fontWeight: .w600,
                                ),
                                textAlign: alignLeft ? TextAlign.left : TextAlign.center,
                              ),
                            ],

                            if (!alignLeft) ...[const SizedBox(height: 20), _buildSmartPlayButton(heroItem)],

                            if (heroItem.summary != null && !shouldHideSpoiler) ...[
                              const SizedBox(height: 12),
                              RichText(
                                maxLines: isTv ? 3 : 2,
                                overflow: .ellipsis,
                                textAlign: alignLeft ? TextAlign.left : TextAlign.center,
                                text: TextSpan(
                                  style: TextStyle(
                                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                                    fontSize:
                                        (isTv
                                            ? 18
                                            : (PlatformDetector.isMobile(context) ? _phoneBannerSynopsisSize : 14)) *
                                        _bannerTextScale,
                                    height: isTv ? 1.45 : 1.4,
                                  ),
                                  children: [
                                    if (isEpisode && heroItem.parentIndex != null && heroItem.index != null)
                                      TextSpan(
                                        text: 'S${heroItem.parentIndex}, E${heroItem.index}: ',
                                        style: TextStyle(fontWeight: .bold, color: colorScheme.onSurface),
                                      ),
                                    TextSpan(
                                      text: heroItem.summary?.isNotEmpty == true
                                          ? heroItem.summary!
                                          : t.messages.noDescriptionAvailable,
                                    ),
                                  ],
                                ),
                              ),
                            ] else if (shouldHideSpoiler &&
                                isEpisode &&
                                heroItem.parentIndex != null &&
                                heroItem.index != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                'S${heroItem.parentIndex}, E${heroItem.index}: ${heroItem.title}',
                                maxLines: 2,
                                overflow: .ellipsis,
                                textAlign: alignLeft ? TextAlign.left : TextAlign.center,
                                style: TextStyle(
                                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                                  fontSize:
                                      (isTv
                                          ? 18
                                          : (PlatformDetector.isMobile(context) ? _phoneBannerSynopsisSize : 14)) *
                                      _bannerTextScale,
                                  height: isTv ? 1.45 : 1.4,
                                ),
                              ),
                            ],

                            if (alignLeft) ...[SizedBox(height: isTv ? 28 : 20), _buildSmartPlayButton(heroItem)],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Slide [index]'s background: its art with the scrims, drawn behind the
  /// sliding pages so that a swipe fades one into the next while only the
  /// text and poster slide (Adrian, 2026-10-11).
  Widget _buildSlideBackdrop(BannerSlide slide, double heroHeight) =>
      slide.kind == BannerKind.onDeck || PlatformDetector.isTV()
      ? _buildHeroBackdrop(slide.item, heroHeight)
      : _buildBannerBackdrop(slide, heroHeight);

  bool get _bannerMoves => discoverBannerMovesFor(lowEnd: DevicePerformance.isLowEndHardware, blurred: kBlurArtwork);

  /// The art of [_buildHeroItem]: fan art that zooms in as it fades up, with
  /// parallax, and a gradient into the page below.
  Widget _buildHeroBackdrop(MediaItem heroItem, double heroHeight) {
    final heroClient = _getMediaClientForItem(heroItem);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final heroAspectRatio = screenWidth / heroHeight;
    final heroArtPaths = heroItem.heroArtCandidates(containerAspectRatio: heroAspectRatio);
    final isTv = PlatformDetector.isTV();
    final colorScheme = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        // Background Image with fade/zoom animation and parallax
        if (heroArtPaths.isNotEmpty)
          ClipRect(
            child: AnimatedBuilder(
              animation: _scrollController,
              builder: (context, child) {
                final scrollOffset = _scrollController.hasClients ? _scrollController.offset : 0.0;
                return Transform.translate(offset: Offset(0, scrollOffset * 0.3), child: child);
              },
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 1.0 + (0.1 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: Builder(
                  builder: (context) {
                    // heroClient resolves to the actual server's client
                    // (Plex or Jellyfin) so each backend's transcoder
                    // builds sized URLs.
                    return blurArtwork(
                      CyclingMediaBackdrop(
                        mediaKey: heroItem.globalKey,
                        imagePaths: heroItem.heroRotationPaths(containerAspectRatio: heroAspectRatio),
                        fallbackImagePaths: heroArtPaths,
                        client: heroClient,
                        active: _isTabVisible,
                        width: screenWidth,
                        height: heroHeight,
                        fallbackColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        randomMove: _bannerMoves,
                        moveDuration: discoverBannerMoveDuration,
                      ),
                    );
                  },
                ),
              ),
            ),
          )
        else
          ColoredBox(color: colorScheme.surfaceContainerHighest),

        // Gradient Overlay - blends into scaffold background
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: -4, // Extend past stack bounds to ensure coverage
          child: IgnorePointer(
            child: Builder(
              builder: (context) {
                final bgColor = Theme.of(context).scaffoldBackgroundColor;
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      // Reach full bg before the bottom edge so the hero
                      // blends seamlessly into the content below and the
                      // page dots sit on a solid band.
                      colors: [Colors.transparent, bgColor.withValues(alpha: 0.9), bgColor, bgColor],
                      stops: isTv ? const [0.25, 0.78, 0.94, 1.0] : const [0.5, 0.85, 0.94, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// The art of [_buildBannerSlide]: fan art under a 35% black layer, with a
  /// gradient into the page below.
  Widget _buildBannerBackdrop(BannerSlide slide, double heroHeight) {
    final item = slide.item;
    final client = _getMediaClientForItem(item);
    final screenWidth = MediaQuery.sizeOf(context).width;
    // The side poster shows above 700 wide (see _buildBannerSlide): keep the
    // art to the left of it.
    final split = screenWidth > 700;
    final artWidth = split ? screenWidth * discoverBannerArtShare : screenWidth;
    final heroAspectRatio = artWidth / heroHeight;
    final artPaths = item.heroArtCandidates(containerAspectRatio: heroAspectRatio);
    Widget art = ClipRect(
      child: AnimatedBuilder(
        animation: _scrollController,
        builder: (context, child) {
          final scrollOffset = _scrollController.hasClients ? _scrollController.offset : 0.0;
          return Transform.translate(offset: Offset(0, scrollOffset * 0.3), child: child);
        },
        child: blurArtwork(
          CyclingMediaBackdrop(
            mediaKey: item.globalKey,
            imagePaths: item.heroRotationPaths(containerAspectRatio: heroAspectRatio),
            fallbackImagePaths: artPaths,
            client: client,
            active: _isTabVisible,
            width: artWidth,
            height: heroHeight,
            fallbackColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            randomMove: _bannerMoves,
            moveDuration: discoverBannerMoveDuration,
          ),
        ),
      ),
    );
    if (split) {
      art = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          colors: [Colors.white, Colors.white, Color(0x00FFFFFF)],
          stops: [0, discoverBannerFadeFrom, 1],
        ).createShader(rect),
        child: art,
      );
    }
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (artPaths.isNotEmpty)
          Positioned(left: 0, top: 0, bottom: 0, width: artWidth, child: art)
        else
          ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest),
        // "A slight darkening overlay" (Adrian): 35% black over the art.
        const IgnorePointer(child: ColoredBox(color: Color(0x59000000))),
        // Blend into the page below, as the banner always did.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: -4,
          child: IgnorePointer(
            child: Builder(
              builder: (context) {
                final bgColor = Theme.of(context).scaffoldBackgroundColor;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, bgColor.withValues(alpha: 0.85), bgColor],
                      stops: const [0.6, 0.93, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Tapping a banner slide: a PlezyFin slide opens the item's details page,
  /// a new episode its own page, as on the web; only its button plays
  /// (Adrian, 2026-10-10). A Continue Watching slide plays, as it always did.
  void _activateSlide(BannerSlide slide) {
    navigateToMediaItem(context, slide.item, playDirectly: slide.kind == BannerKind.onDeck);
  }

  /// A Coming Soon film's own video is its trailer; a New Shows series'
  /// trailer is its Season 0 special (PLAN_SHA_16).
  Future<void> _playTrailer(BannerSlide slide) async {
    if (slide.kind == BannerKind.comingSoon) {
      await navigateToVideoPlayer(context, metadata: slide.item);
      return;
    }
    final client = _getMediaClientForItem(slide.item);
    MediaItem? trailer;
    if (client is JellyfinClient) {
      try {
        trailer = await client.fetchSeriesTrailer(slide.item.id);
      } catch (e, st) {
        appLogger.w('Banner: could not find the trailer of ${slide.item.title}', error: e, stackTrace: st);
      }
    }
    if (!mounted) return;
    if (trailer == null) {
      showErrorSnackBar(context, t.discover.noTrailer);
      return;
    }
    // A plain Season 0 episode to the player: say it is a trailer so the TV
    // doesn't switch display mode for it.
    await navigateToVideoPlayer(context, metadata: trailer, isTrailer: true);
  }

  /// A banner slide in the PlezyFin look (PLAN_SHA_16 part B, agreed with
  /// Adrian 2026-10-10 on the web mock-up): fan art under a 35% black layer;
  /// on the left a coming-soon heading and date for upcoming items, the logo,
  /// the meta line, the synopsis and the button; the poster to their right.
  /// A phone shows the poster centred with the heading, meta line and button.
  Widget _buildBannerSlide(BannerSlide slide, double heroHeight) {
    final item = slide.item;
    final client = _getMediaClientForItem(item);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final narrow = screenWidth <= 700;
    // The look was set at 1920x1080; smaller windows scale it down.
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final scale = math.min(screenWidth / 1920, viewportHeight / 1080).clamp(0.55, 1.0);
    // Scaled down from 1920x1080, a phone's meta line came out about 8 and
    // its synopsis about 13: too small to read (Adrian, 2026-10-16).
    final phone = PlatformDetector.isMobile(context);
    final metaSize = math.max((narrow ? 14 : 15) * scale, phone ? _phoneBannerMetaSize : 0.0) * _bannerTextScale;
    final synopsisSize = math.max(23 * scale, phone ? _phoneBannerSynopsisSize : 0.0) * _bannerTextScale;
    // The text column widens with its text, so lines break about where they did.
    final textMaxWidth = 900 * scale * _bannerTextScale;
    final topClear = kToolbarHeight + MediaQuery.paddingOf(context).top;
    // A new episode raises only its text, never the poster.
    final textLift = slide.kind == BannerKind.newEpisode ? 60.0 * scale : 0.0;
    // The same poster on every slide, kept clear of the top bar: 2:3, at most
    // 450 tall, the banner height less 190, or 32% of the width (PlezyFin,
    // 2026-10-10). A phone's is 170 wide.
    final posterWidth = narrow
        ? 170.0
        : math.max(0.0, [450.0, heroHeight - 190, screenWidth * 0.32].reduce(math.min)) * 2 / 3;
    final posterPath = item.posterThumb(mode: EpisodePosterMode.seriesPoster);
    final date = slide.releaseDate;
    final upcomingHeading = slide.isUpcoming
        ? <Widget>[
            Text(
              t.discover.bannerComingSoon,
              style: TextStyle(
                color: Colors.white,
                fontSize: (narrow ? 24 : 34) * scale * _bannerTextScale,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
              ),
            ),
            if (date != null)
              Text(
                DateFormat('EEEE d MMMM').format(date),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: (narrow ? 16 : 22) * scale * _bannerTextScale,
                  fontWeight: FontWeight.w700,
                  shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
          ]
        : const <Widget>[];
    final meta = Text(
      [
        switch (slide.kind) {
          BannerKind.newMovie => t.discover.bannerNewMovie,
          BannerKind.newEpisode => t.discover.bannerNewEpisode,
          BannerKind.newShow => t.discover.bannerNewShow,
          _ => t.discover.movie,
        },
        if (item.rating != null) '★ ${formatRating(item.rating!)}',
        if (item.contentRating != null) formatContentRating(item.contentRating!),
        if (item.year != null) item.year.toString(),
      ].join(' • '),
      style: TextStyle(color: Colors.white, fontSize: metaSize, fontWeight: FontWeight.w700),
      textAlign: narrow ? TextAlign.center : TextAlign.left,
    );
    final button = slide.isUpcoming ? _buildTrailerButton(slide) : _buildSmartPlayButton(item);
    final poster = Container(
      width: posterWidth,
      height: posterWidth * 1.5,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 40, offset: Offset(0, 10))],
      ),
      clipBehavior: Clip.antiAlias,
      child: OptimizedMediaImage.poster(
        client: client,
        imagePath: posterPath,
        width: posterWidth,
        height: posterWidth * 1.5,
      ),
    );

    final Widget foreground;
    if (narrow) {
      foreground = Positioned(
        left: 24,
        right: 24,
        bottom: 48,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            poster,
            const SizedBox(height: 16),
            ...upcomingHeading,
            if (slide.isUpcoming) const SizedBox(height: 8),
            meta,
            const SizedBox(height: 14),
            button,
          ],
        ),
      );
    } else {
      final hideSpoilers = SettingsService.instance.read(SettingsService.hideSpoilers);
      final shouldHideSpoiler = hideSpoilers && item.shouldHideSpoiler;
      final episodePrefix = item.isEpisode && item.parentIndex != null && item.index != null
          ? 'S${item.parentIndex}, E${item.index}: '
          : null;
      final summary = shouldHideSpoiler ? (episodePrefix == null ? null : item.title) : item.summary;
      final logoWidth = 480 * scale;
      final logoHeight = 130 * scale;
      final textBlock = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: textMaxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ...upcomingHeading,
            if (slide.isUpcoming) SizedBox(height: 48 * scale),
            LayoutBuilder(
              builder: (context, constraints) => ClearLogoImage(
                client: client,
                logoPath: item.clearLogoPath,
                width: math.min(logoWidth, constraints.maxWidth),
                height: logoHeight,
                fallbackWidth: ClearLogoImage.fallbackWidthFor(logoWidth: logoWidth, available: constraints.maxWidth),
                alignment: Alignment.bottomLeft,
                fallbackBuilder: (context) => FittingTitleText(
                  item.grandparentTitle ?? item.displayTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 52 * scale * _bannerTextScale,
                    fontWeight: FontWeight.w700,
                    shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
                  ),
                  textAlign: TextAlign.left,
                  alignment: Alignment.centerLeft,
                ),
              ),
            ),
            SizedBox(height: 18 * scale),
            meta,
            if (summary != null && summary.isNotEmpty) ...[
              SizedBox(height: 10 * scale),
              RichText(
                maxLines: viewportHeight < 850 ? 3 : 5,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.88), fontSize: synopsisSize, height: 1.5),
                  children: [
                    if (episodePrefix != null)
                      TextSpan(
                        text: episodePrefix,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                    TextSpan(text: summary),
                  ],
                ),
              ),
            ],
            SizedBox(height: 24 * scale),
            button,
          ],
        ),
      );
      // Text and poster as one group, centred in the banner between the top
      // bar and the dots, so a wide or short window stays balanced instead of
      // pinned to a corner (Adrian, 2026-10-10). The group is as tall as the
      // poster, which keeps its place on every slide; the text sits on the
      // poster's bottom line and grows upward.
      foreground = Positioned(
        top: topClear,
        left: 0,
        right: 0,
        bottom: 40,
        child: SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Closer together, as on the web: text 900, gap 3.5% of the
                // width within 32..64 (Adrian, 2026-10-10).
                final gap = (screenWidth * 0.035).clamp(32.0, 64.0);
                final textWidth = math.max(0.0, math.min(textMaxWidth, constraints.maxWidth - gap - posterWidth));
                return Center(
                  child: SizedBox(
                    height: posterWidth * 1.5,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: textWidth,
                          child: OverflowBox(
                            alignment: Alignment.bottomLeft,
                            minHeight: 0,
                            maxHeight: double.infinity,
                            child: Padding(
                              padding: EdgeInsets.only(bottom: textLift),
                              child: textBlock,
                            ),
                          ),
                        ),
                        SizedBox(width: gap),
                        poster,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: item.isEpisode ? '${item.grandparentTitle}, ${item.title}' : item.title,
      button: true,
      hint: t.accessibility.tapToOpenDetails,
      child: ClickableCursor(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _activateSlide(slide),
          child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [foreground]),
        ),
      ),
    );
  }

  /// The white "Play trailer" pill of an upcoming slide, with a film icon.
  Widget _buildTrailerButton(BannerSlide slide) {
    return InkWell(
      onTap: () => unawaited(_playTrailer(slide)),
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(24))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIcon(Symbols.movie_rounded, fill: 1, size: 20, color: Colors.black),
            const SizedBox(width: 8),
            Text(
              t.discover.playTrailer,
              style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmartPlayButton(MediaItem rawHeroItem) {
    return Builder(
      builder: (context) {
        // The on-deck snapshot refetches shortly after a watch event; the store
        // patch bridges the gap so "minutes left" never lags.
        final heroItem = context.withFreshWatchState(rawHeroItem);
        final hasProgress = heroItem.hasActiveProgress;
        final isTv = PlatformDetector.isTV();

        final minutesLeft = hasProgress ? ((heroItem.durationMs! - heroItem.viewOffsetMs!) / 60_000).round() : 0;

        final progress = hasProgress ? heroItem.viewOffsetMs! / heroItem.durationMs! : 0.0;

        return ListenableBuilder(
          listenable: _heroFocusNode,
          builder: (context, _) {
            final showFocus = isTv && _heroFocusNode.hasFocus && InputModeTracker.isKeyboardMode(context);
            final colorScheme = Theme.of(context).colorScheme;
            final backgroundColor = showFocus ? colorScheme.primary : Colors.white;
            final foregroundColor = showFocus ? colorScheme.onPrimary : Colors.black;
            return InkWell(
              onTap: () {
                appLogger.d('Playing: ${heroItem.title}');
                navigateToVideoPlayer(context, metadata: heroItem);
              },
              borderRadius: BorderRadius.all(Radius.circular(isTv ? 32 : 24)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOutCubic,
                padding: .symmetric(horizontal: isTv ? 34 : 24, vertical: isTv ? 16 : 12),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.all(Radius.circular(isTv ? 32 : 24)),
                  boxShadow: showFocus
                      ? [BoxShadow(color: colorScheme.primary.withValues(alpha: 0.35), blurRadius: 28, spreadRadius: 4)]
                      : null,
                ),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    AppIcon(Symbols.play_arrow_rounded, fill: 1, size: isTv ? 28 : 20, color: foregroundColor),
                    SizedBox(width: isTv ? 12 : 8),
                    if (hasProgress) ...[
                      // Progress bar
                      Container(
                        width: isTv ? 56 : 40,
                        height: isTv ? 8 : 6,
                        decoration: BoxDecoration(
                          color: foregroundColor.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.all(Radius.circular(isTv ? 4 : 3)),
                        ),
                        child: FractionallySizedBox(
                          alignment: .centerLeft,
                          widthFactor: progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: foregroundColor,
                              borderRadius: BorderRadius.all(Radius.circular(isTv ? 3 : 2)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: isTv ? 12 : 8),
                      Text(
                        t.discover.minutesLeft(minutes: minutesLeft),
                        style: TextStyle(
                          color: foregroundColor,
                          fontSize: isTv ? 18 : 14,
                          fontWeight: isTv ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ] else
                      Text(
                        t.common.play,
                        style: TextStyle(
                          color: foregroundColor,
                          fontSize: isTv ? 18 : 14,
                          fontWeight: isTv ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
