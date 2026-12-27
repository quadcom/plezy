import 'dart:async';
import '../dev/agent_bridges.dart';
import '../media/ids.dart';
import '../media/media_kind.dart';
import '../services/deep_links/deep_link.dart';
import '../services/deep_links/deep_link_service.dart';
import '../utils/external_ids.dart';
import '../utils/media_navigation_helper.dart';
import '../media/media_server_client.dart';
import '../navigation/main_screen_scope.dart';
import '../navigation/page_refresh_shortcut.dart';
import 'dart:io' show Platform, exit;

export '../navigation/main_screen_scope.dart'
    show MainScreenFocusScope, MainScreenScopeAspect, SideNavigationBleedBuilder;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, KeyRepeatEvent, KeyUpEvent, LogicalKeyboardKey;
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import '../i18n/strings.g.dart';
import '../services/app_exit_service.dart';
import '../services/update_service.dart';
import '../utils/app_logger.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/app_icon.dart';
import '../utils/platform_detector.dart';
import '../utils/snackbar_helper.dart';
import '../utils/update_dialog.dart';
import '../utils/video_player_navigation.dart';
import '../mixins/mounted_set_state_mixin.dart';
import '../mixins/refreshable.dart';
import '../widgets/overlay_sheet.dart';
import '../mixins/tab_visibility_aware.dart';
import '../navigation/navigation_tabs.dart';
import '../navigation/profile_navigation_scope.dart';
import '../navigation/settings_shortcut.dart';
import '../profiles/active_profile_binder.dart';
import '../connection/connection.dart';
import '../connection/connection_registry.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/connectivity_probe.dart';
import '../services/calibration/calibration_remote.dart';
import '../services/projector/projector_link.dart';
import '../services/picture_tuning/picture_tuning_remote.dart';
import '../services/server_retry.dart';
import '../widgets/offline_server_card.dart';
import '../profiles/active_profile_provider.dart';
import '../profiles/profile_selection_policy.dart';
import '../providers/catalog_sources_provider.dart';
import '../providers/account_preferences_controller.dart';
import '../providers/download_provider.dart';
import '../providers/multi_server_provider.dart';
import 'iptv/iptv_screen.dart';
import '../providers/hidden_libraries_provider.dart';
import '../providers/libraries_provider.dart';
import '../providers/playback_state_provider.dart';
import '../providers/seerr_account_provider.dart';
import '../widgets/settings_builder.dart';
import '../widgets/tv_virtual_keyboard.dart';
import '../services/api_cache.dart';
import '../services/multi_server_manager.dart';
import '../services/offline_watch_sync_service.dart';
import '../services/settings_service.dart';
import '../providers/offline_mode_provider.dart';
import '../services/companion_remote/companion_remote_host_controller.dart';
import '../models/companion_remote/remote_command.dart';
import '../services/companion_remote/companion_remote_receiver.dart';
import '../services/receiver/receiver_volume_service.dart';
import '../services/voice/remote_voice_service.dart';
import '../services/voice/voice_text_target.dart';
import '../services/voice_search_service.dart';
import '../widgets/voice_listening_dialog.dart';
import '../services/companion_remote/remote_pairing.dart';
import '../widgets/companion_remote/remote_pairing_dialog.dart';
import '../services/fullscreen_state_manager.dart';
import '../providers/companion_remote_provider.dart';
import '../utils/desktop_window_padding.dart';
import '../utils/downloads_enabled.dart';
import '../widgets/navigation_label_fit.dart';
import '../widgets/mobile_navigation_rail.dart';
import '../widgets/side_navigation_rail.dart';
import '../focus/dpad_navigator.dart';
import '../focus/key_event_utils.dart';
import 'discover_screen.dart';
import 'explore_screen.dart';
import 'libraries/library_quick_picker_sheet.dart';
import 'libraries/libraries_screen.dart';
import 'livetv/live_tv_screen.dart';
import 'search_screen.dart';
import 'downloads/downloads_screen.dart';
import 'settings/settings_screen.dart';
import 'profile/profile_switch_screen.dart';
import 'video_player_screen.dart';
import 'profile/profile_teardown.dart';
import '../services/system_shelf_service.dart';
import '../watch_together/watch_together.dart';

/// Provides access to the main screen's focus control.
// MainScreenFocusScope and SideNavigationBleedBuilder live in
// navigation/main_screen_scope.dart (re-exported above) so widgets like the
// browse rail can import the scope without an import cycle through this file.

@visibleForTesting
bool shouldHandleDesktopRootEscape({
  required bool isDesktop,
  required bool isPhysicalKeyboardEvent,
  required LogicalKeyboardKey logicalKey,
  required bool isCurrentRoute,
  required bool isHomeTab,
}) {
  return isDesktop && isPhysicalKeyboardEvent && logicalKey == LogicalKeyboardKey.escape && isCurrentRoute && isHomeTab;
}

/// Whether a lifecycle resume should raise the "ask for a profile on open"
/// picker.
///
/// Mobile-only: on desktop `resumed` fires on every window focus gain
/// (alt-tab, click), which is far too frequent — the startup prompt is
/// sufficient there. Never during active video playback: waking the device
/// mid-stream must resume the stream, not stack the root-navigator picker
/// over the live player route, whose focus self-heal fights the picker for
/// the remote (#2034) — the playback session already belongs to the profile
/// that started it. Likewise never during a live companion-remote session:
/// a phone driving another device backgrounds and sleeps constantly, and
/// the picker + PIN would bury a session that already belongs to the
/// profile that started it (#2087).
@visibleForTesting
bool shouldShowProfileSelectionOnResume({
  required bool resumedFromBackground,
  required bool isOffline,
  required bool alreadyShowingProfileSelection,
  required bool isMobilePlatform,
  required bool hasActiveVideoPlayback,
  required bool hasActiveCompanionRemoteSession,
}) {
  return resumedFromBackground &&
      !isOffline &&
      !alreadyShowingProfileSelection &&
      isMobilePlatform &&
      !hasActiveVideoPlayback &&
      !hasActiveCompanionRemoteSession;
}

/// Latches whether the app has genuinely left the foreground since the last
/// `resumed`, and consumes that fact on the next resume so the "ask for a
/// profile on open" rule can re-apply exactly once per backgrounding.
///
/// System overlays (Fire TV Alexa, notification shade, Control Center) only
/// produce `inactive -> resumed` — the app never left the foreground — so
/// they must not prompt (#1990). iOS returns from the background as
/// `hidden -> inactive -> resumed`, so inspecting only the immediately
/// previous state would miss a real return; latching the deepest state seen
/// handles both. The startup flow owns the cold open, so a first `resumed`
/// with no prior backgrounding does not prompt.
@visibleForTesting
class ProfileSelectionResumeGate {
  bool _wasBackgrounded = false;

  /// Whether a genuine backgrounding has been observed since the last resume.
  bool get wasBackgrounded => _wasBackgrounded;

  /// Feeds one lifecycle transition through the gate. Returns true exactly
  /// once per backgrounding: on the first `resumed` after the sequence
  /// reached `hidden`/`paused`/`detached`. Consuming resets the latch.
  bool consumePromptOn(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        final shouldPrompt = _wasBackgrounded;
        _wasBackgrounded = false;
        return shouldPrompt;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _wasBackgrounded = true;
        return false;
      case AppLifecycleState.inactive:
        return false;
    }
  }
}

/// Latches when the app leaves the foreground and, on the next `resumed`,
/// reports whether it stayed backgrounded long enough that on-screen content
/// should be refetched (#2043).
///
/// TV launchers resume the resident process rather than cold-starting it, so
/// "opening the app" hours later otherwise shows the in-memory grids from the
/// previous session. The [staleAfter] threshold keeps short interruptions
/// (app switch, notification shade, desktop alt-tab reaching `hidden`) from
/// refetching and resetting scroll/focus state, and `inactive`-only overlays
/// never latch at all — same shape as [ProfileSelectionResumeGate].
@visibleForTesting
class ContentRefreshResumeGate {
  ContentRefreshResumeGate({this.staleAfter = const Duration(minutes: 5), DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// Minimum time spent backgrounded before a resume triggers a refresh.
  final Duration staleAfter;
  final DateTime Function() _now;

  DateTime? _backgroundedAt;

  /// Feeds one lifecycle transition through the gate. Returns true exactly
  /// once per backgrounding: on the first `resumed` after the sequence
  /// reached `hidden`/`paused`/`detached` at least [staleAfter] ago. Keeps
  /// the *earliest* backgrounded timestamp, so `hidden -> paused` churn while
  /// backgrounded doesn't restart the clock.
  bool consumeRefreshOn(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        final backgroundedAt = _backgroundedAt;
        _backgroundedAt = null;
        return backgroundedAt != null && _now().difference(backgroundedAt) >= staleAfter;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _backgroundedAt ??= _now();
        return false;
      case AppLifecycleState.inactive:
        return false;
    }
  }
}

@visibleForTesting
({double left, double width}) mainScreenSideNavigationContentLayout({
  required double viewportWidth,
  required double currentSideNavigationWidth,
  required double reservedSideNavigationWidth,
}) {
  return (
    left: currentSideNavigationWidth,
    width: (viewportWidth - reservedSideNavigationWidth).clamp(0.0, double.infinity).toDouble(),
  );
}

@visibleForTesting
bool shouldRetryActiveProfileBindAfterReconnect({
  required bool hasActiveProfile,
  required bool hasVisibleConnectedServers,
  required bool hasManagerOnlineServers,
  required bool hasKnownOfflineServers,
}) {
  return hasActiveProfile && !hasVisibleConnectedServers && (hasManagerOnlineServers || !hasKnownOfflineServers);
}

@visibleForTesting
bool shouldRenderMainScreenOffline({
  required bool providerOffline,
  required bool startupOfflineUntilConnected,
  required bool hasVisibleConnectedServers,
}) {
  return providerOffline || (startupOfflineUntilConnected && !hasVisibleConnectedServers);
}

@visibleForTesting
List<NavigationTab> mainScreenBottomNavigationTabs({
  required List<NavigationTab> visibleTabs,
  required bool isMobile,
  required bool isOffline,
  required NavigationTabId currentTab,
}) {
  if (!isMobile) return visibleTabs;
  return visibleTabs.where((tab) {
    if (tab.id != NavigationTabId.settings) return true;
    return isOffline || currentTab == NavigationTabId.settings;
  }).toList();
}

@visibleForTesting
enum ProfileInvalidationAction { none, invalidateNow }

@visibleForTesting
ProfileInvalidationAction profileInvalidationAction({
  required String? previousProfileId,
  required String? currentProfileId,
  required bool wasBindingPreviously,
  required bool isBindingNow,
}) {
  // An active-id change remounts the whole session subtree
  // ([ProfileSessionScreen] keys on the id), recreating this screen and
  // every session-scoped provider — nothing to invalidate from here. The
  // app-global pieces (ApiCache volatile rows) are cleared at that remount
  // seam, where the unmount can't outrun the work.
  if (currentProfileId != previousProfileId) {
    return ProfileInvalidationAction.none;
  }
  if (wasBindingPreviously && !isBindingNow) {
    return ProfileInvalidationAction.invalidateNow;
  }
  return ProfileInvalidationAction.none;
}

/// The initial-profile prompt flow behind [_MainScreenState]'s post-frame
/// prompt and its late-profiles re-arm, extracted so the mid-await re-entry
/// race is testable without the full MainScreen tree.
///
/// [claimPrompt] must synchronously claim the "picker is up" guard and return
/// false when it is already claimed. The claim is taken before the first
/// await: the provider notifies mid-initialize (e.g. a fresh sign-in's slow
/// home-user fetch), and the listener's re-entrant call would otherwise stack
/// a second requireSelection picker on the root navigator. [releasePrompt]
/// clears the claim on every exit; on the push path that re-clear is
/// idempotent with [pushProfileSelection]'s own post-pop clear.
@visibleForTesting
Future<void> runInitialProfilePrompt({
  required ActiveProfileProvider activeProfile,
  required bool Function() claimPrompt,
  required void Function() releasePrompt,
  required bool Function() isMounted,
  required bool isOfflineMode,
  required Future<bool> Function() hasConnections,
  required Future<void> Function() settleSession,
  required Future<void> Function() pushProfileSelection,
  Future<SettingsService> Function() settings = SettingsService.getInstance,
}) async {
  if (!claimPrompt()) return;
  try {
    // The provider's initialize() is fire-and-forget from MultiProvider —
    // wait for it to settle so `active` and `profiles` reflect storage
    // before we decide whether to prompt.
    await activeProfile.initialize();
    if (!isMounted()) return;

    final settingsService = await settings();
    if (!isMounted()) return;

    // Connections but ZERO resolvable profiles (e.g. the home-user fetch
    // failed at sign-in): a session with nothing to select and no picker is
    // a dead end. Mirror the boot guard — prune orphans and route to auth
    // when nothing selectable remains.
    if (activeProfile.active == null && activeProfile.profiles.isEmpty) {
      // Offline, "unresolvable" may just be an unreachable server — don't
      // kick the user to auth over it.
      if (!isOfflineMode && await hasConnections() && isMounted()) {
        appLogger.w('MainScreen: connections exist but no profiles resolved — settling session');
        await settleSession();
      }
      return;
    }

    // Always prompt when there's no active profile but profiles exist
    // (several profiles and none picked yet): otherwise the binder
    // has no profile to bind, and the user lands on an empty screen with
    // no way back to the picker.
    final hasNoActive = activeProfile.active == null && activeProfile.profiles.isNotEmpty;

    if (!hasNoActive && !activeProfile.requiresSelectionOnOpen(settingsService)) return;

    await pushProfileSelection();
  } finally {
    releasePrompt();
  }
}

class MainScreen extends StatefulWidget {
  final bool isOfflineMode;

  /// When `true`, the previous screen (typically [SetupScreen]) already
  /// resolved the launch profile prompt — skip the postFrame prompt that
  /// would otherwise re-fire it.
  final bool initialPromptHandled;

  const MainScreen({super.key, this.isOfflineMode = false, this.initialPromptHandled = false});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with RouteAware, WindowListener, WidgetsBindingObserver, MountedSetStateMixin
    implements MainScreenAgentControl {
  NavigationTabId _currentTab = NavigationTabId.discover;
  String? _selectedLibraryGlobalKey;
  Future<void>? _windowCloseFuture;

  /// Whether the app is in offline mode (no server connection)
  bool _isOffline = false;

  /// Computed index — searches the same _getVisibleTabs() that _buildScreens iterates,
  /// so _screens[_currentIndex] is always the widget for _currentTab.
  int get _currentIndex {
    final tabs = _getVisibleTabs(_isOffline);
    final idx = tabs.indexWhere((t) => t.id == _currentTab);
    return (idx >= 0 ? idx : 0).clamp(0, _screens.length - 1);
  }

  /// Last selected online tab (restored when coming back online after an offline fallback)
  NavigationTabId? _lastOnlineTabId;

  /// A preferred startup section (e.g. Live TV) that wasn't visible yet at cold
  /// start because servers bind asynchronously. Applied once it becomes
  /// available (see [_handleLiveTvChanged]); cleared on any explicit selection.
  NavigationTabId? _pendingStartupTab;

  /// Whether we auto-switched to Downloads because the previous tab was unavailable offline
  bool _autoSwitchedToDownloads = false;

  OfflineModeProvider? _offlineModeProvider;
  MultiServerProvider? _multiServerProvider;
  CatalogSourcesProvider? _catalogSourcesProvider;
  ValueListenable<bool>? _showExploreTabListenable;
  ValueListenable<bool>? _enableDownloadsListenable;
  RouteObserver<PageRoute<dynamic>>? _profileRouteObserver;
  bool _lastHasLiveTv = false;
  bool _lastHasExplore = false;
  bool _lastHasDownloads = true;

  /// Whether a reconnection attempt is in progress
  bool _isReconnecting = false;

  /// Background reconnects while offline (PLAN_SHA_101): a timer with
  /// back-off plus network change, window focus and app resume.
  late final ServerRetryController _serverRetry = ServerRetryController(attempt: _reconnectAttempt);
  StreamSubscription<List<ConnectivityResult>>? _retryConnectivitySub;

  /// Offline with Downloads hidden shows the "Can't reach" card; this is set
  /// once the user asks for Settings instead.
  bool _offlineSettingsChosen = false;

  /// The active profile's server name, for "Can't reach the name".
  String? _offlineServerName;
  final FocusNode _offlineTryNowFocus = FocusNode(debugLabel: 'offline_try_now');

  /// Startup routed here explicitly offline. Keep the offline shell until a
  /// visible server actually connects; provider warmup can be optimistic when
  /// failed servers have no live client yet.
  bool _offlineUntilConnected = false;

  /// Prevents double-pushing the profile selection screen
  bool _isShowingProfileSelection = false;

  /// Latches a genuine backgrounding so "ask for a profile on open" fires
  /// exactly once on the next resume, while transient focus losses
  /// (`inactive`, e.g. the Fire TV Alexa overlay) never prompt.
  final _profileSelectionResumeGate = ProfileSelectionResumeGate();

  /// Latches a genuine backgrounding and, on resume, reports whether the app
  /// was gone long enough that the content tabs should refetch (#2043).
  final _contentRefreshResumeGate = ContentRefreshResumeGate();

  late List<Widget> _screens;

  /// Tabs selected at least once in the current MainScreen lifetime. Unvisited
  /// slots stay as zero-size placeholders; selected tabs remain in the
  /// IndexedStack so their scroll, focus, and screen state are retained.
  final Set<NavigationTabId> _mountedTabs = {};

  /// One [GlobalKey] per tab, so a tab's live [State] can be reached from
  /// anywhere in this class via [_onScreen]. Deliberately untyped: every
  /// consumer discards the concrete `State<X>` type and pattern-matches on a
  /// capability mixin (Refreshable, FocusableTab, …) instead.
  final Map<NavigationTabId, GlobalKey> _screenKeys = {for (final id in NavigationTabId.values) id: GlobalKey()};
  final GlobalKey<SideNavigationRailState> _sideNavKey = GlobalKey();

  // Focus management for sidebar/content switching
  final FocusScopeNode _sidebarFocusScope = FocusScopeNode(debugLabel: 'Sidebar');
  final FocusScopeNode _contentFocusScope = FocusScopeNode(debugLabel: 'Content');
  bool _isSidebarFocused = false;
  // Hover/touch rail expansion is an M3E modal overlay: the rail draws over
  // the content, so this only drives the scrim behind it — never the
  // content offset. Docked expansion (always-open, D-pad focus) displaces
  // content instead and reports no floating panel.
  bool _isSidebarFloatingPanel = false;
  bool _isOverlaySheetOpen = false;

  /// The binder is now owned by a top-level [Provider] (see main.dart) so
  /// the splash can await its first settle before navigating here. We just
  /// observe its [ActiveProfileProvider.isBinding] state for the once-only
  /// priming below.
  ActiveProfileProvider? _activeProfileForListener;
  String? _lastSeenProfileId;
  // Tracks ActiveProfileProvider.isBinding from the previous notification
  // so we can detect a binding-just-settled transition for the *same*
  // active profile id (e.g. after a borrow/remove rebind). Without this
  // we only invalidate on id change and the libraries sidebar keeps
  // stale entries until the user switches profiles.
  bool _wasBindingPrev = false;
  bool _hadProfiles = false;

  /// Subscription to MultiServerManager status changes. Held for the
  /// MainScreen lifetime (cancelled in dispose) so queued downloads resume
  /// whenever a server comes online — first connect after launch or a later
  /// reconnect (legacy main.dart used to do the launch half from SetupScreen
  /// before navigating).
  StreamSubscription<Map<String, bool>>? _serverStatusSub;

  /// Online-server snapshot covered by the last queued-download resume. A
  /// server missing from the latest snapshot drops out of the set, so a
  /// disconnect/reconnect surfaces it as newly online again and triggers a
  /// fresh resume for rows the queue drain skipped while it was away.
  final Set<String> _resumeCoveredServerIds = {};

  /// Listener that fires when [ActiveProfileBinder] settles (every
  /// connection bound). Drives the once-per-launch priming of
  /// LibrariesProvider + watch sync + tab fullRefresh — wiring this off
  /// the first online-server emission instead would prime before every
  /// connection is added, leaving some libraries out of the navbar.
  VoidCallback? _bindingSettleListener;
  bool _startupServicesPrimed = false;
  Timer? _startupSettleTimeout;

  /// Hard ceiling on how long we wait for [ActiveProfileBinder] to settle
  /// before priming the UI anyway. The binder always calls
  /// `markBindingFinished` in its `finally`, but this is a defence in depth:
  /// if a transient bug or hung HTTP path keeps `isBinding` true, the user
  /// would otherwise see an empty Discover screen forever. After the
  /// fallback fires the screens render their normal "no servers" state and
  /// the user can pull-to-refresh / open settings.
  static const _startupSettleFallback = Duration(seconds: 15);
  static const _backExitWindow = Duration(seconds: 3);
  DateTime? _lastBackPressAt;

  @override
  void initState() {
    super.initState();
    // Developer actions switch sections through this (nav.screen, PLAN_SHA_113).
    MainScreenAgentBridge.current = this;
    _isOffline = widget.isOfflineMode;
    _offlineUntilConnected = widget.isOfflineMode;

    WidgetsBinding.instance.addObserver(this);
    _contentFocusScope.addListener(_syncSidebarFocusWithContent);

    if (PlatformDetector.isDesktopOS()) {
      windowManager.addListener(this);
      windowManager.setPreventClose(true);
    }

    // Google TV remote voice search on Windows (PLAN_SHA_94).
    if (Platform.isWindows) {
      unawaited(RemoteVoiceService.instance.start());
      _remoteVoiceSub = RemoteVoiceService.instance.events.listen(_onRemoteVoice);
      // The remote's volume buttons -> the receiver, when set (PLAN_SHA_100).
      unawaited(ReceiverVolumeService.instance.start());
    }

    // Synchronize _lastHasLiveTv with provider before building screens
    // so _buildScreens and _hasLiveTv getter agree from the start.
    try {
      _lastHasLiveTv = context.read<MultiServerProvider>().hasLiveTv;
    } catch (_) {
      _lastHasLiveTv = false;
    }
    try {
      _lastHasExplore = context.read<CatalogSourcesProvider>().hasAnySource && _showExploreTabSetting;
    } catch (_) {
      _lastHasExplore = false;
    }
    // Re-evaluate Explore tab visibility when the appearance toggle flips
    // mid-session; the catalog-sources listener covers source changes.
    _showExploreTabListenable = SettingsService.instanceOrNull?.listenable(SettingsService.showExploreTab);
    _showExploreTabListenable?.addListener(_handleCatalogSourcesChanged);
    // Same for the downloads master switch in General settings.
    _lastHasDownloads = downloadsEnabled();
    _enableDownloadsListenable = SettingsService.instanceOrNull?.listenable(SettingsService.enableDownloads);
    _enableDownloadsListenable?.addListener(_handleDownloadsSettingChanged);
    _currentTab = _defaultTabForMode(_isOffline);
    _lastOnlineTabId = _isOffline ? null : NavigationTabId.discover;
    // The offline default (Downloads, or Settings when Downloads is hidden)
    // was picked for the user: coming back online lands on the home tab.
    _autoSwitchedToDownloads =
        _isOffline && (_currentTab == NavigationTabId.downloads || _currentTab == NavigationTabId.settings);
    // If the preferred startup section isn't visible yet (e.g. Live TV before
    // servers finish binding), remember it and switch once it becomes available.
    final preferredStartup = SettingsService.instanceOrNull?.read(SettingsService.startupSection);
    _pendingStartupTab = (!_isOffline && preferredStartup != null && preferredStartup != _currentTab)
        ? preferredStartup
        : null;
    _mountedTabs.add(_currentTab);
    _screens = _buildScreens(_isOffline);

    // Retry the server on its own while offline (PLAN_SHA_101).
    _retryConnectivitySub = ConnectivityProbe.changes.listen((results) {
      if (_isOffline && !results.contains(ConnectivityResult.none)) {
        unawaited(_serverRetry.tryNow(why: 'network change'));
      }
    });
    if (_isOffline) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncServerRetry();
      });
    }

    // Warm the TV keyboard's text-layout caches off the first real open
    // (measured ~315ms first-open frame on low-end boxes, mostly cold font
    // shaping). Delayed past the startup burst; no-op off TV.
    if (PlatformDetector.isTV()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) warmUpTvVirtualKeyboardText(context);
        });
      });
    }

    // Set up Watch Together callbacks immediately (must be synchronous to catch early messages)
    if (!_isOffline) _setupOnlineHandlers();

    // Wire profile binder + tracker bootstrap (skip in offline mode)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final activeProfile = context.read<ActiveProfileProvider>();
      _activeProfileForListener = activeProfile;
      _lastSeenProfileId = activeProfile.activeId;
      // Prime the late-profiles edge alongside _lastSeenProfileId so the
      // "!_hadProfiles && hasProfilesNow" check in _onActiveProfileChanged
      // fires only on a genuine empty -> non-empty transition, not on the
      // first notification of a session that started with profiles.
      _hadProfiles = activeProfile.profiles.isNotEmpty;
      activeProfile.addListener(_onActiveProfileChanged);
      final manager = context.read<MultiServerProvider>().serverManager;
      // Read the binder so the Provider's `lazy: false` create has fired
      // for sure; start only in online mode so explicit startup offline does
      // not immediately kick off the same connection attempts it skipped.
      final binder = context.read<ActiveProfileBinder>();
      if (!_isOffline) binder.start();
      _runStartupOnFirstOnlineServer(manager);

      if (!_isOffline) {
        // The active user's playback preferences; profile identity is managed
        // by ActiveProfileProvider + ActiveProfileBinder.
        await context.read<AccountPreferencesController>().ensureActiveLoaded();
        if (!mounted) return;

        // Ensure first login (or any unset profile state) requires explicit selection.
        await _promptForInitialProfileSelection();
        if (!mounted) return;

        // Auto-start companion remote server once the active profile is known.
        if (_companionRemoteSetup) {
          unawaited(_autoStartCompanionRemoteServer());
        }
      }

      // Focus content initially (replaces autofocus which caused focus stealing issues)
      // Skip if profile selection is on top — it manages its own focus.
      if (!_isSidebarFocused && !_isShowingProfileSelection) {
        _contentFocusScope.requestFocus();
      }

      // Check for updates on startup
      unawaited(_checkForUpdatesOnStartup());
    });
  }

  /// Run startup tasks that depend on having at least one online server:
  /// initialize and load the libraries provider, kick off the initial
  /// watch-state sync, and resume any queued downloads. The legacy
  /// [SetupScreen] path used to do all this before navigating to
  /// MainScreen; with the binder taking over for the connect, we hook
  /// into [ActiveProfileProvider.isBinding] (for the once-only priming,
  /// which must wait for *all* connections to land so the navbar shows
  /// libraries from every server) and
  /// [MultiServerManager.statusStream] (for download resume, which
  /// re-fires whenever a server comes online that the last resume didn't
  /// cover, so rows skipped while their server was offline get drained).
  /// The priming fires at most once per MainScreen lifetime.
  void _runStartupOnFirstOnlineServer(MultiServerManager manager) {
    if (_isOffline) return;

    final activeProfile = context.read<ActiveProfileProvider>();

    void primeServicesOnBindingSettle({bool fromTimeout = false}) {
      if (_startupServicesPrimed || !mounted) return;
      // Wait for the binder to finish — `_rebind` only flips `isBinding`
      // false after `_bindJoinRows` (where the connections get added)
      // completes. Priming on the first server status emit instead would
      // load libraries before every connection is registered.
      //
      // The `fromTimeout` escape hatch lets the [_startupSettleTimeout]
      // bypass this gate if the binder has somehow not flipped the flag
      // within [_startupSettleFallback]. Logs a warning so the silent
      // path is still surfaced in diagnostics.
      if (activeProfile.isBinding && !fromTimeout) return;
      if (fromTimeout) {
        appLogger.w(
          'ActiveProfileBinder still binding after ${_startupSettleFallback.inSeconds}s '
          '— priming UI anyway so the user is not stuck on an empty screen.',
        );
      }
      // Set the guard before the await so re-entrant listener fires can't
      // race a second prime.
      _startupServicesPrimed = true;
      _startupSettleTimeout?.cancel();
      _startupSettleTimeout = null;

      unawaited(_primeOnlineServices(manager));
    }

    void tryDownloadResume() {
      // Wait for any online client before firing the resume — the download
      // pipeline is backend-neutral (resumeQueuedDownloads accepts a
      // MediaServerClient and per-item resolution picks up the right
      // server).
      final onlineClients = manager.onlineClients;
      _resumeQueuedDownloadsForServers(onlineClients.keys.toSet(), onlineClients.values.firstOrNull);
    }

    // Listen for binding-settle so the once-only priming runs after every
    // connection is wired up.
    _bindingSettleListener = () => primeServicesOnBindingSettle();
    activeProfile.addListener(_bindingSettleListener!);

    // Defence in depth: bypass the binder gate after a hard ceiling so a
    // hung bind path can't strand the user on an empty screen.
    _startupSettleTimeout?.cancel();
    _startupSettleTimeout = Timer(_startupSettleFallback, () {
      primeServicesOnBindingSettle(fromTimeout: true);
    });

    // Fast paths: binder may have already settled / first server may
    // already be online (binder finished before this microtask).
    primeServicesOnBindingSettle();
    tryDownloadResume();

    // Held for the MainScreen lifetime (cancelled in dispose): every status
    // change re-checks the resume so a server that connects late — or drops
    // and reconnects — re-drives the queue for rows skipped while offline.
    _serverStatusSub = manager.statusStream.listen((_) => tryDownloadResume());
  }

  /// Shared online-entry hook for cold startup and reconnect-from-offline.
  /// It mirrors `_invalidateAllScreens`: libraries load before tab refreshes
  /// so screens don't initialize against an empty provider and remain blank.
  Future<void> _primeOnlineServices(MultiServerManager manager) async {
    if (manager.onlineServerIds.isNotEmpty) {
      if (!mounted) return;
      final mp = context.read<MultiServerProvider>();
      if (mp.hasConnectedServers) {
        final lp = context.read<LibrariesProvider>();
        lp.initialize(mp.aggregationService);
        await lp.loadLibraries();
        if (!mounted) return;
        context.read<OfflineWatchSyncService>().onServersConnected();
        unawaited(context.read<DownloadProvider>().refreshMetadataFromCache());
        _resumeQueuedDownloadsForServers(
          mp.onlineServerIds.toSet(),
          mp.onlineServerIds.map((id) => mp.getClientForServer(ServerId(id))).nonNulls.firstOrNull,
        );
      }
    }

    if (!mounted) return;
    _primeContentTabs();
  }

  /// Resume queued downloads for servers the last resume didn't cover,
  /// shared by the startup status-stream path and [_primeOnlineServices] —
  /// each caller resolves its own view of online server ids plus a candidate
  /// client (unfiltered manager view vs the visibility-filtered provider)
  /// and hands them here. Replacing (not accumulating) the covered snapshot
  /// means a disconnected server drops out and its reconnect counts as newly
  /// online again. No-op while nothing new is online or no client resolves;
  /// per-item client resolution inside the drain picks the right server.
  void _resumeQueuedDownloadsForServers(Set<String> onlineServerIds, MediaServerClient? onlineClient) {
    final newlyOnline = onlineServerIds.difference(_resumeCoveredServerIds);
    if (!mounted || newlyOnline.isEmpty || onlineClient == null) {
      // Drop servers that went offline so their reconnect counts as newly
      // online, but never mark servers covered that no resume actually saw —
      // a null client here would otherwise swallow their trigger for good.
      _resumeCoveredServerIds.retainAll(onlineServerIds);
      return;
    }
    _resumeCoveredServerIds
      ..clear()
      ..addAll(onlineServerIds);
    final downloadProvider = context.read<DownloadProvider>();
    unawaited(
      downloadProvider.ensureInitialized().then((_) {
        if (!mounted) return;
        downloadProvider.resumeQueuedDownloads(onlineClient);
      }),
    );
  }

  void _onActiveProfileChanged() {
    final activeProfile = _activeProfileForListener;
    if (activeProfile == null) return;
    final id = activeProfile.activeId;
    final isBindingNow = activeProfile.isBinding;
    final action = profileInvalidationAction(
      previousProfileId: _lastSeenProfileId,
      currentProfileId: id,
      wasBindingPreviously: _wasBindingPrev,
      isBindingNow: isBindingNow,
    );
    _lastSeenProfileId = id;
    _wasBindingPrev = isBindingNow;

    // Re-arm the initial-profile prompt when profiles arrive late (e.g. a
    // slow home-user fetch landing after the empty first snapshot) while
    // nothing is active — otherwise the one-shot post-frame prompt has
    // already passed and the user is stuck in a session with no picker.
    final hasProfilesNow = activeProfile.profiles.isNotEmpty;
    if (!_hadProfiles && hasProfilesNow && id == null && !_isShowingProfileSelection) {
      unawaited(_promptForInitialProfileSelection());
    }
    _hadProfiles = hasProfilesNow;

    // Same active id, but a rebind cycle for that profile just settled
    // (true → false transition). Fires after borrow / connection-removal
    // flows trigger ActiveProfileBinder.rebindIfActive, so the libraries
    // sidebar reflects the new server set without an app restart.
    if (action == ProfileInvalidationAction.invalidateNow) {
      unawaited(_invalidateAllScreens());
    }
  }

  Future<void> _promptForInitialProfileSelection() async {
    if (!mounted || _isShowingProfileSelection) return;
    if (widget.initialPromptHandled) return;

    final activeProfile = context.read<ActiveProfileProvider>();
    final connections = context.read<ConnectionRegistry>();
    await runInitialProfilePrompt(
      activeProfile: activeProfile,
      claimPrompt: () {
        if (_isShowingProfileSelection) return false;
        _isShowingProfileSelection = true;
        return true;
      },
      releasePrompt: () => _isShowingProfileSelection = false,
      isMounted: () => mounted,
      isOfflineMode: widget.isOfflineMode,
      hasConnections: () async => (await connections.list()).isNotEmpty,
      settleSession: () => settleSessionAfterRemoval(SessionTeardownScope.of(context)),
      pushProfileSelection: _pushProfileSelection,
    );
  }

  /// Push the picker in "must choose" mode, suppressing the tvOS menu-button
  /// passthrough for as long as it is up.
  Future<void> _pushProfileSelection() async {
    _isShowingProfileSelection = true;
    await Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute(builder: (context) => const ProfileSwitchScreen(requireSelection: true)));
    if (!mounted) return;
    _isShowingProfileSelection = false;
  }

  Future<void> _checkForUpdatesOnStartup() async {
    if (!mounted) return;

    final settingsService = await SettingsService.getInstance();
    if (!settingsService.read(SettingsService.autoCheckUpdatesOnStartup)) return;

    // Native updater (Sparkle/WinSparkle) handles everything — skip Flutter dialog
    if (UpdateService.useNativeUpdater) {
      await UpdateService.checkForUpdatesNative(inBackground: true);
      return;
    }

    try {
      final updateInfo = await UpdateService.checkForUpdatesOnStartup();

      if (updateInfo != null && updateInfo['hasUpdate'] == true && mounted) {
        await _showUpdateDialog(updateInfo);
      }
    } catch (e) {
      appLogger.e('Error checking for updates', error: e);
    }
  }

  Future<void> _showUpdateDialog(Map<String, dynamic> updateInfo) => showUpdateAvailableDialog(
    context,
    updateInfo,
    title: t.update.available,
    dismissLabel: t.common.later,
    showSkipVersion: true,
  );

  /// Set up the Watch Together navigation callback for guests
  /// Watch Together, launcher shelf and `plezy://` handlers. Run once: at
  /// start when online, or when a start-up offline shell first connects
  /// (PLAN_SHA_101).
  bool _onlineHandlersSetUp = false;

  void _setupOnlineHandlers() {
    if (_onlineHandlersSetUp) return;
    _onlineHandlersSetUp = true;
    _setupWatchTogetherCallback();
    _setupSystemShelfDeepLink();
    _setupDesktopDeepLinks();
  }

  void _setupWatchTogetherCallback() {
    try {
      final watchTogether = context.read<WatchTogetherProvider>();
      watchTogether.onMediaSwitched = (ratingKey, serverId, mediaTitle) {
        appLogger.d('WatchTogether: Media switch received - navigating to $mediaTitle');
        return _navigateToWatchTogetherMedia(ratingKey, serverId);
      };
      watchTogether.onHostExitedPlayer = () {
        appLogger.d('WatchTogether: Host exited player - exiting player for guest');
        // Watch Together playback lives in the profile navigator; root-level
        // dialogs/profile picker must not be affected.
        if (!mounted) return;
        final navigator = Navigator.of(context);
        bool isVideoPlayerOnTop = false;
        navigator.popUntil((route) {
          if (route.isCurrent) {
            isVideoPlayerOnTop = route.settings.name == kVideoPlayerRouteName;
          }
          return true;
        });
        if (isVideoPlayerOnTop && navigator.canPop()) {
          navigator.pop();
        }
      };
    } catch (e) {
      appLogger.w('Could not set up Watch Together callback', error: e);
    }
  }

  /// Set up launcher shelf deep link handling for Android TV taps.
  void _setupSystemShelfDeepLink() {
    if (!Platform.isAndroid) return;

    final systemShelf = SystemShelfService();

    // Listen for deep links when app is already running (warm start)
    systemShelf.onShelfItemTap = (contentId) {
      appLogger.d('System shelf tap: $contentId');
      _handleShelfContentId(contentId);
    };
    _systemShelfTapCallback = systemShelf.onShelfItemTap;

    // Check for pending deep link from cold start
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final contentId = await systemShelf.getInitialDeepLink();
      if (contentId != null && mounted) {
        appLogger.d('System shelf initial deep link: $contentId');
        unawaited(_handleShelfContentId(contentId));
      }
    });
  }

  /// Handle a launcher shelf content ID by fetching metadata and starting playback.
  Future<void> _handleShelfContentId(String contentId) async {
    if (!mounted) return;

    // A full plezy:// link (PLAN_SHA_98 pick #22) rides the same channel.
    if (contentId.startsWith('plezy:')) return _handleDeepLink(contentId);

    final parsed = SystemShelfService.parseContentId(contentId);
    if (parsed == null) {
      appLogger.w('System shelf: invalid content ID: $contentId');
      return;
    }

    final (serverId, ratingKey) = parsed;
    await _playRequestedItem(serverId, ratingKey, source: 'System shelf');
  }

  StreamSubscription<String>? _deepLinkSub;

  /// `plezy://` links on Windows: the one Plezy was started with, and any
  /// opened while it runs (PLAN_SHA_98 pick #22).
  void _setupDesktopDeepLinks() {
    if (!Platform.isWindows) return;
    final service = DeepLinkService.instance;
    _deepLinkSub = service.links.listen((link) => unawaited(_handleDeepLink(link)));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final link = await service.takeInitialLink();
      if (link != null && mounted) unawaited(_handleDeepLink(link));
    });
  }

  /// Acts on a `plezy://` link: play an item, or find a title by its
  /// TMDB/TVDB/IMDb id (a movie plays, a show opens its page).
  Future<void> _handleDeepLink(String raw) async {
    if (!mounted) return;
    final link = DeepLink.parse(raw);
    appLogger.d('Deep link: ${link.runtimeType}');
    switch (link) {
      case null:
        appLogger.w('Deep link not understood');
      case OpenDeepLink():
        return;
      case PlayItemDeepLink(:final serverId, :final itemId):
        if (serverId != null) {
          await _playRequestedItem(ServerId(serverId), itemId, source: 'Deep link');
          return;
        }
        final serverIds = context.read<MultiServerProvider>().onlineServerIds;
        for (final id in serverIds) {
          if (!mounted) return;
          if (await _playRequestedItem(ServerId(id), itemId, source: 'Deep link') == null) return;
        }
      case PlayCatalogDeepLink():
        await _openCatalogDeepLink(link);
    }
  }

  Future<void> _openCatalogDeepLink(PlayCatalogDeepLink link) async {
    final multiServer = context.read<MultiServerProvider>();
    final kind = link.kind == CatalogLinkKind.movie ? MediaKind.movie : MediaKind.show;
    try {
      final result = await multiServer.aggregationService.findByExternalIdsAcrossServers(
        ExternalIds(imdb: link.imdb, tmdb: link.tmdb, tvdb: link.tvdb),
        kind: kind,
        serverIds: multiServer.onlineServerIds.toSet(),
      );
      if (!mounted) return;
      final item = result.items.firstOrNull;
      if (item == null) {
        appLogger.w('Deep link: no ${kind.name} with those ids on this account');
        return;
      }
      if (kind == MediaKind.movie) {
        unawaited(navigateToVideoPlayer(context, metadata: item));
      } else {
        unawaited(navigateToMediaItem(context, item));
      }
    } catch (e) {
      appLogger.e('Deep link: lookup failed', error: e);
    }
  }

  /// Resolves an item by server and rating key and opens the player on it.
  /// Shared by the launcher shelf deep link and the companion remote's
  /// playMedia command, which ask for the same thing by different routes.
  ///
  /// Returns null once the player is opening, else why not: `unknown_server`,
  /// `not_found` or `error` (the companion remote's playMediaResult reasons).
  Future<String?> _playRequestedItem(ServerId serverId, String ratingKey, {required String source}) async {
    if (!mounted) return 'error';

    try {
      final multiServer = context.read<MultiServerProvider>();
      final client = multiServer.getClientForServer(serverId);

      if (client == null) {
        appLogger.w('$source: server $serverId not available');
        return 'unknown_server';
      }

      final metadata = await client.fetchItem(ratingKey);

      if (metadata == null) return 'not_found';
      if (!mounted) return 'error';

      unawaited(navigateToVideoPlayer(context, metadata: metadata));
      return null;
    } catch (e) {
      appLogger.e('$source: failed to navigate to media', error: e);
      return 'error';
    }
  }

  /// Navigate to media when host switches content in Watch Together session.
  /// Returns whether navigation was initiated; failures are re-dispatched on
  /// the host's next state heartbeat.
  Future<bool> _navigateToWatchTogetherMedia(String ratingKey, ServerId serverId) async {
    if (!mounted) return false; // Check before any context usage

    try {
      return await navigateToWatchTogetherPlayback(context, ratingKey: ratingKey, serverId: serverId);
    } catch (e) {
      appLogger.e('WatchTogether: Failed to navigate to media', error: e);
      return false;
    }
  }

  bool _companionRemoteSetup = false;
  StreamSubscription<RemoteVoiceEvent>? _remoteVoiceSub;
  bool _remoteVoiceCardOpen = false;
  ValueListenable<PendingRemotePairing?>? _pairingListenable;
  void Function(Map<String, dynamic> state)? _pictureTuningSend;
  void Function(Map<String, dynamic> state)? _calibrationSend;
  void Function(Map<String, dynamic> request)? _projectorSend;

  /// A remote (Home Assistant) asked to pair: show its code, over the player
  /// if one is open.
  void _onPairingRequested() {
    final pending = _pairingListenable;
    final pairing = pending?.value;
    if (pending == null || pairing == null || !mounted) return;
    final companionRemote = context.read<CompanionRemoteProvider>();
    unawaited(
      RemotePairingDialog.show(context, pairing: pairing, pending: pending, onCancel: companionRemote.cancelPairing),
    );
  }

  ValueChanged<String>? _systemShelfTapCallback;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Listen for offline/online transitions to refresh navigation & screens.
    // If the provider already observed a failed bind before this listener
    // attached, mirror that missed state after build.
    final provider = context.read<OfflineModeProvider?>();
    if (provider != null && provider != _offlineModeProvider) {
      _offlineModeProvider?.removeListener(_handleOfflineStatusChanged);
      _offlineModeProvider = provider;
      _offlineModeProvider!.addListener(_handleOfflineStatusChanged);
      if (!widget.isOfflineMode && !_isOffline && provider.isOffline) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _handleOfflineStatusChanged();
        });
      }
    }

    // Listen for Live TV / DVR availability changes
    final multiServer = context.read<MultiServerProvider>();
    if (multiServer != _multiServerProvider) {
      _multiServerProvider?.removeListener(_handleLiveTvChanged);
      _multiServerProvider = multiServer;
      _multiServerProvider!.addListener(_handleLiveTvChanged);
    }

    // Listen for catalog sources (Explore tab) appearing/disappearing when a
    // provider like Trakt is connected or disconnected mid-session.
    final catalogSources = context.read<CatalogSourcesProvider>();
    if (catalogSources != _catalogSourcesProvider) {
      _catalogSourcesProvider?.removeListener(_handleCatalogSourcesChanged);
      _catalogSourcesProvider = catalogSources;
      _catalogSourcesProvider!.addListener(_handleCatalogSourcesChanged);
    }

    // Wire up Companion Remote command routing (host devices only, once)
    if (!_companionRemoteSetup && PlatformDetector.shouldActAsRemoteHost(context)) {
      _companionRemoteSetup = true;
      _setupCompanionRemote();
    }

    final scopedRouteObserver = ProfileNavigationScope.of(context).routeObserver;
    if (scopedRouteObserver != _profileRouteObserver) {
      _profileRouteObserver?.unsubscribe(this);
      _profileRouteObserver = scopedRouteObserver;
      final route = ModalRoute.of(context);
      if (route is PageRoute<dynamic>) {
        scopedRouteObserver.subscribe(this, route);
      }
    }
  }

  void _setupCompanionRemote() {
    final companionRemote = context.read<CompanionRemoteProvider>();
    companionRemote.onCommandReceived = (command) {
      if (mounted) {
        CompanionRemoteReceiver.instance.handleCommand(command, context);
      }
    };

    _pairingListenable = companionRemote.pendingPairing..addListener(_onPairingRequested);
    unawaited(companionRemote.loadPairedRemotes());

    final receiver = CompanionRemoteReceiver.instance;
    receiver.navigationOwner = this;
    receiver.onTabNext = () {
      final tabs = _getVisibleTabs(_isOffline);
      final idx = tabs.indexWhere((t) => t.id == _currentTab);
      if (idx >= 0) _selectTab(tabs[(idx + 1) % tabs.length].id);
    };
    receiver.onTabPrevious = () {
      final tabs = _getVisibleTabs(_isOffline);
      final idx = tabs.indexWhere((t) => t.id == _currentTab);
      if (idx >= 0) _selectTab(tabs[(idx - 1 + tabs.length) % tabs.length].id);
    };
    receiver.onTabDiscover = () => _selectTab(NavigationTabId.discover);
    receiver.onTabLibraries = () => _selectTab(NavigationTabId.libraries);
    receiver.onTabSearch = () => _selectTab(NavigationTabId.search);
    receiver.onTabDownloads = () => _selectTab(NavigationTabId.downloads);
    receiver.onTabSettings = () => _selectTab(NavigationTabId.settings);
    receiver.onHome = _goHome;
    void sendPlayMediaResult(Map<String, dynamic> result) =>
        companionRemote.sendCommand(RemoteCommandType.playMediaResult, data: result);
    receiver.onPlayMediaResult = sendPlayMediaResult;
    receiver.onPlayMedia = (serverId, ratingKey) async {
      final reason = await _playRequestedItem(ServerId(serverId), ratingKey, source: 'Companion remote');
      sendPlayMediaResult({'serverId': serverId, 'ratingKey': ratingKey, 'ok': reason == null, 'reason': ?reason});
    };
    receiver.onSearchAction = _openSearch;
    // Picture tuning from a remote (PLAN_SHA_104): answers and pushes go to
    // the connected remote only, so a panel edit with nobody connected logs
    // nothing.
    final pictureTuningSend = _pictureTuningSend = (Map<String, dynamic> state) {
      if (companionRemote.isConnected) companionRemote.sendCommand(RemoteCommandType.pictureTuningState, data: state);
    };
    PictureTuningRemote.instance.send = pictureTuningSend;
    // Calibration talk with Home Assistant (auto-calibration.md Amendment 9).
    final calibrationSend = _calibrationSend = (Map<String, dynamic> state) =>
        companionRemote.sendCommand(RemoteCommandType.calibrationState, data: state);
    CalibrationRemote.instance.attach(
      send: calibrationSend,
      connected: () => companionRemote.isConnected,
      changes: companionRemote,
    );
    // The projector's picture mode from Home Assistant (PLAN_SHA_105).
    final projectorSend = _projectorSend = (Map<String, dynamic> request) =>
        companionRemote.sendCommand(RemoteCommandType.projectorSet, data: request);
    ProjectorLink.instance.attach(
      send: projectorSend,
      connected: () => companionRemote.isConnected,
      changes: companionRemote,
    );
  }

  void _goHome() {
    final tabs = _getVisibleTabs(_isOffline);
    if (tabs.isEmpty) return;
    _selectTab(tabs.first.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sideNavKey.currentState?.focusHomeItem();
    });
  }

  /// Opens Search; with a query, runs it. Used by the companion remote and by
  /// Google TV remote voice search.
  void _openSearch(String? query) {
    final trimmed = query?.trim() ?? '';
    final hasQuery = trimmed.isNotEmpty;
    // With a query, don't focus the input (which would auto-open the TV
    // keyboard); submitSearchQuery runs the search and focuses results.
    _selectTab(NavigationTabId.search, focusSearchInput: !hasQuery);
    if (hasQuery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onScreen<SearchInputFocusable>(NavigationTabId.search, (screen) => screen.submitSearchQuery(trimmed));
      });
    }
  }

  /// Holding the Google TV remote's mic (Windows, PLAN_SHA_94): show Plezy's
  /// listening card, then search for the words. Only from the main screen - a
  /// press during playback or on a pushed page is ignored (Adrian, 2026-12-21).
  Future<void> _onRemoteVoice(RemoteVoiceEvent event) async {
    if (event is RemoteButtonPressed) return _onRemoteButton(event.usage);
    if (event is! RemoteVoiceStarted || !mounted || _remoteVoiceCardOpen || _remoteAway) return;
    // A filter text box on screen takes the words instead (PLAN_SHA_114).
    final target = VoiceTextTargets.current;
    if (target != null) return _remoteVoiceIntoTarget(target);
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent || _isOffline) {
      appLogger.d('Remote voice: ignored (player or another screen is on top, or offline)');
      return;
    }
    _remoteVoiceCardOpen = true;
    try {
      final voice = RemoteVoiceService.instance;
      final result = await showVoiceListeningDialog(
        context,
        prompt: t.search.voicePrompt,
        listen: voice.nextResult,
        events: voice.cardEvents(),
        cancel: () async {},
      );
      if (!mounted) return;
      final text = result.text;
      if (result.outcome == VoiceSearchOutcome.heard && text != null) {
        _openSearch(text);
      } else if (result.outcome == VoiceSearchOutcome.failed) {
        showAppSnackBar(context, t.search.voiceNoMatch);
      }
    } finally {
      _remoteVoiceCardOpen = false;
    }
  }

  /// The remote's mic while a filter text box is showing: the same listening
  /// card, then the words go into that box rather than to Search.
  Future<void> _remoteVoiceIntoTarget(VoiceTextTarget target) async {
    _remoteVoiceCardOpen = true;
    try {
      final voice = RemoteVoiceService.instance;
      final result = await showVoiceListeningDialog(
        context,
        prompt: target.prompt ?? t.search.voicePrompt,
        listen: voice.nextResult,
        events: voice.cardEvents(),
        cancel: () async {},
      );
      if (!mounted) return;
      final text = result.text?.trim();
      if (result.outcome == VoiceSearchOutcome.heard && text != null && text.isNotEmpty) {
        if (target.isActive()) target.onHeard(text);
      } else if (result.outcome == VoiceSearchOutcome.failed) {
        showAppSnackBar(context, t.search.voiceNoMatch);
      }
    } finally {
      _remoteVoiceCardOpen = false;
    }
  }

  /// The TV remote's buttons Windows has no key for (PLAN_SHA_94b). YouTube
  /// hands the theater to the SHIELD and Netflix brings it back (Adrian,
  /// 2026-12-21), each through a URL - Home Assistant webhooks - set in
  /// settings. While the SHIELD has the screen, Plezy ignores the d-pad and
  /// voice so nothing moves unseen.
  Future<void> _onRemoteButton(int usage) async {
    if (!mounted) return;
    switch (usage) {
      case RemoteButtonPressed.youtube:
        if (await _callRemoteButtonUrl(SettingsService.remoteYoutubeButtonUrl, 'YouTube')) {
          _setRemoteAway(true);
        }
      case RemoteButtonPressed.netflix:
        await _callRemoteButtonUrl(SettingsService.remoteNetflixButtonUrl, 'Netflix');
        _setRemoteAway(false);
      case RemoteButtonPressed.power:
        // Works while "away" too, so the theater can be switched off from the
        // SHIELD side; Home Assistant toggles the room (one POST per press).
        await _callRemoteButtonUrl(SettingsService.remotePowerButtonUrl, 'Power');
      case RemoteButtonPressed.home:
        if (_remoteAway) return;
        if (ModalRoute.of(context)?.isCurrent != true) {
          Navigator.of(context).popUntil((route) => route.isFirst || identical(route, ModalRoute.of(context)));
        }
        _goHome();
      case RemoteButtonPressed.search:
        if (_remoteAway || _isOffline || ModalRoute.of(context)?.isCurrent != true) return;
        _openSearch(null);
      default:
        appLogger.d('Remote button 0x${usage.toRadixString(16)}: no action');
    }
  }

  bool _remoteAway = false;

  void _setRemoteAway(bool away) {
    if (_remoteAway == away) return;
    _remoteAway = away;
    appLogger.i('Remote buttons: ${away ? 'another source has the screen; d-pad paused' : 'back on Plezy'}');
    unawaited(RemoteVoiceService.instance.setAway(away));
    ReceiverVolumeService.instance.away = away;
  }

  /// POSTs to the URL set for a remote button; true when it answered 2xx.
  Future<bool> _callRemoteButtonUrl(StringPref pref, String label) async {
    final settings = await SettingsService.getInstance();
    final raw = settings.read(pref).trim();
    if (raw.isEmpty) {
      appLogger.d('Remote button $label: no URL set');
      return false;
    }
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme) {
      appLogger.w('Remote button $label: the URL setting is not a URL');
      return false;
    }
    try {
      final response = await http.post(uri).timeout(const Duration(seconds: 5));
      final ok = response.statusCode >= 200 && response.statusCode < 300;
      appLogger.i('Remote button $label: ${uri.host} answered ${response.statusCode}');
      return ok;
    } on Exception catch (e) {
      appLogger.w('Remote button $label: call failed', error: e);
      return false;
    }
  }

  Future<void> _autoStartCompanionRemoteServer() async {
    try {
      final settings = await SettingsService.getInstance();
      if (!settings.read(SettingsService.enableCompanionRemoteServer)) return;
      if (!mounted) return;
      await startCompanionRemoteHost(context);
    } catch (e) {
      appLogger.e('CompanionRemote: Failed to auto-start server', error: e);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _serverRetry.dispose();
    unawaited(_retryConnectivitySub?.cancel());
    _offlineTryNowFocus.dispose();
    unawaited(_remoteVoiceSub?.cancel());
    unawaited(_deepLinkSub?.cancel());
    _profileRouteObserver?.unsubscribe(this);
    if (PlatformDetector.isDesktopOS()) {
      windowManager.removeListener(this);
      windowManager.setPreventClose(false);
    }
    _offlineModeProvider?.removeListener(_handleOfflineStatusChanged);
    _multiServerProvider?.removeListener(_handleLiveTvChanged);
    _catalogSourcesProvider?.removeListener(_handleCatalogSourcesChanged);
    _showExploreTabListenable?.removeListener(_handleCatalogSourcesChanged);
    _enableDownloadsListenable?.removeListener(_handleDownloadsSettingChanged);
    if (_bindingSettleListener != null) {
      _activeProfileForListener?.removeListener(_bindingSettleListener!);
    }
    _activeProfileForListener?.removeListener(_onActiveProfileChanged);
    _serverStatusSub?.cancel();
    _startupSettleTimeout?.cancel();
    _startupSettleTimeout = null;
    _sidebarFocusScope.dispose();
    _contentFocusScope.removeListener(_syncSidebarFocusWithContent);
    _contentFocusScope.dispose();

    // Clean up only callbacks still owned by this screen. A replacement
    // MainScreen may already have installed its callbacks this frame.
    _pairingListenable?.removeListener(_onPairingRequested);
    if (_companionRemoteSetup) {
      final receiver = CompanionRemoteReceiver.instance;
      if (identical(receiver.navigationOwner, this)) {
        receiver.onTabNext = null;
        receiver.onTabPrevious = null;
        receiver.onTabDiscover = null;
        receiver.onTabLibraries = null;
        receiver.onTabSearch = null;
        receiver.onTabDownloads = null;
        receiver.onTabSettings = null;
        receiver.onHome = null;
        receiver.onSearchAction = null;
        receiver.onPlayMedia = null;
        receiver.onPlayMediaResult = null;
        receiver.navigationOwner = null;
        final pictureTuning = PictureTuningRemote.instance;
        if (identical(pictureTuning.send, _pictureTuningSend)) pictureTuning.send = null;
        CalibrationRemote.instance.detach(_calibrationSend);
        ProjectorLink.instance.detach(_projectorSend);
      }
    }
    final shelfCallback = _systemShelfTapCallback;
    final systemShelf = SystemShelfService();
    if (shelfCallback != null && identical(systemShelf.onShelfItemTap, shelfCallback)) {
      systemShelf.onShelfItemTap = null;
    }
    if (identical(MainScreenAgentBridge.current, this)) MainScreenAgentBridge.current = null;

    super.dispose();
  }

  @override
  NavigationTabId get agentCurrentTab => _currentTab;

  @override
  List<NavigationTabId> get agentVisibleTabs => [for (final tab in _getVisibleTabs(_isOffline)) tab.id];

  @override
  bool agentSelectTab(NavigationTabId tab) {
    if (!agentVisibleTabs.contains(tab)) return false;
    _selectTab(tab);
    return true;
  }

  @override
  void onWindowFocus() {
    if (_isOffline) unawaited(_serverRetry.tryNow(why: 'window focus'));
  }

  @override
  void onWindowClose() {
    unawaited(
      _windowCloseFuture ??= _exitOnWindowClose().whenComplete(() {
        _windowCloseFuture = null;
      }),
    );
  }

  /// The root exit observer owns the shutdown deadline. Do not time out its
  /// dispatch here or interpret a canceled close as permission to force exit.
  Future<void> _exitOnWindowClose() async {
    try {
      await AppExitService.requestGracefulExit();
    } catch (e, st) {
      appLogger.w('Graceful window close failed; destroying window', error: e, stackTrace: st);
      try {
        await windowManager.destroy().timeout(const Duration(seconds: 3));
      } catch (fallbackError, fallbackStack) {
        appLogger.e('Window destruction failed; forcing exit', error: fallbackError, stackTrace: fallbackStack);
        exit(1);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Always consume: the gates latch backgrounding on every lifecycle event.
    final resumedFromBackground = _profileSelectionResumeGate.consumePromptOn(state);
    final refreshStaleContent = _contentRefreshResumeGate.consumeRefreshOn(state);
    // Seerr authority is independent of media-server reachability and stale
    // content. A grant must recover hidden Request actions on any real resume.
    if (resumedFromBackground && mounted) {
      unawaited(context.read<SeerrAccountProvider?>()?.refreshUser());
    }
    if (shouldShowProfileSelectionOnResume(
      resumedFromBackground: resumedFromBackground,
      isOffline: _isOffline,
      alreadyShowingProfileSelection: _isShowingProfileSelection,
      isMobilePlatform: Platform.isAndroid || Platform.isIOS,
      hasActiveVideoPlayback: VideoPlayerScreenState.activeGlobalKey != null,
      // Short-circuit on resumedFromBackground: the provider is lazy and
      // otherwise unused on phones, so an unconditional read would create it
      // on the first lifecycle event for users who never open the remote.
      // isInSession, not isConnected: on resume the held reconnect cycle
      // means the session is typically still `reconnecting` (#2035).
      hasActiveCompanionRemoteSession: resumedFromBackground && context.read<CompanionRemoteProvider>().isInSession,
    )) {
      _showProfileSelectionOnResume();
    }
    if (refreshStaleContent) _refreshContentAfterStaleResume();
    if (state == AppLifecycleState.resumed && _isOffline) {
      unawaited(_serverRetry.tryNow(why: 'resume'));
    }
  }

  /// Refetch the content tabs after the app resumes from a long backgrounding.
  ///
  /// TV launchers resume the resident process rather than cold-starting it, so
  /// without this the tabs keep showing the in-memory content from the previous
  /// session — the Libraries grid could sit hours stale until the user switched
  /// libraries (#2043). Goes through [Refreshable.refresh], each screen's
  /// non-destructive refetch: Discover refreshes Continue Watching in place
  /// (plus a full hub pass when the hub list has gone stale, #1646), Libraries
  /// refetches the selected library's loaded tabs, Search re-runs a non-empty
  /// query. Skipped while playback is up — nothing content-stale is on screen
  /// and the playback path must stay quiet.
  void _refreshContentAfterStaleResume() {
    if (_isOffline || !_startupServicesPrimed || !mounted) return;
    if (VideoPlayerScreenState.activeGlobalKey != null) return;
    if (!context.read<MultiServerProvider>().hasConnectedServers) return;
    appLogger.d('Refreshing content tabs after stale resume');
    unawaited(context.read<LibrariesProvider>().refresh());
    for (final tab in _contentTabs) {
      _onScreen<Refreshable>(tab, (screen) => screen.refresh());
    }
  }

  Future<void> _showProfileSelectionOnResume() async {
    final settingsService = await SettingsService.getInstance();
    if (!mounted) return;

    if (!context.read<ActiveProfileProvider>().requiresSelectionOnOpen(settingsService)) return;

    await _pushProfileSelection();
  }

  /// IndexedStack that disables tickers for offscreen children to prevent
  /// animation controllers on non-visible tabs from scheduling frames.
  Widget _buildTickerAwareStack({bool showOfflineBar = true}) {
    if (_showOfflineCard) return _buildOfflineCard();
    return Column(
      children: [
        if (_isOffline && showOfflineBar)
          ListenableBuilder(
            listenable: _serverRetry,
            builder: (context, _) => OfflineServerBar(
              serverName: _offlineServerName,
              secondsLeft: _serverRetry.secondsLeft,
              isRetrying: _serverRetry.isRetrying || _isReconnecting,
              onTryNow: _triggerReconnect,
            ),
          ),
        const AuthErrorBanner(),
        Expanded(
          child: IndexedStack(
            index: _currentIndex,
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < _screens.length; i++) TickerMode(enabled: i == _currentIndex, child: _screens[i]),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildScreens(bool offline) {
    return [for (final tab in _getVisibleTabs(offline)) _buildScreenSlot(tab.id)];
  }

  Widget _buildScreenSlot(NavigationTabId tab) {
    if (!_mountedTabs.contains(tab)) return const SizedBox.shrink();

    return switch (tab) {
      NavigationTabId.discover => DiscoverScreen(key: _screenKeys[tab]),
      NavigationTabId.explore => ExploreScreen(key: _screenKeys[tab]),
      NavigationTabId.libraries => LibrariesScreen(
        key: _screenKeys[tab],
        onLibraryOrderChanged: _onLibraryOrderChanged,
        onLibrarySelected: _handleLibrariesScreenSelected,
      ),
      NavigationTabId.liveTv => LiveTvScreen(key: _screenKeys[tab]),
      NavigationTabId.search => SearchScreen(key: _screenKeys[tab]),
      NavigationTabId.downloads => DownloadsScreen(key: _screenKeys[tab]),
      NavigationTabId.settings => SettingsScreen(key: _screenKeys[tab]),
    };
  }

  /// Normalize tab ID when switching between offline/online modes.
  /// Preserves the current tab if it exists in the new mode, otherwise defaults to first tab.
  NavigationTabId _normalizeTabForMode(NavigationTabId currentTab, bool isOffline) {
    final tabs = _getVisibleTabs(isOffline);
    if (tabs.any((t) => t.id == currentTab)) return currentTab;
    return _defaultTabForMode(isOffline);
  }

  NavigationTabId _defaultTabForMode(bool isOffline) => NavigationTab.resolveDefaultTab(
    isOffline: isOffline,
    hasLiveTv: _hasLiveTv,
    hasExplore: _lastHasExplore,
    hasDownloads: _lastHasDownloads,
    preferredStartup: SettingsService.instanceOrNull?.read(SettingsService.startupSection),
  );

  /// The Reconnect / Try now buttons: one reconnect pass now.
  void _triggerReconnect() {
    if (_isReconnecting) return;
    unawaited(_serverRetry.tryNow(why: 'button'));
  }

  /// One reconnect pass (PLAN_SHA_101: run by [_serverRetry] on its timer,
  /// on network change, focus/resume and the buttons). True when a visible
  /// server is connected afterwards.
  Future<bool> _reconnectAttempt() async {
    if (!mounted) return false;
    setState(() => _isReconnecting = true);

    final multiServerProvider = context.read<MultiServerProvider>();
    final serverManager = multiServerProvider.serverManager;
    final activeProfile = context.read<ActiveProfileProvider>();
    final binder = context.read<ActiveProfileBinder>();
    try {
      binder.start();
      // Health check first so stale "online" servers get marked offline before
      // we snapshot the offline list for reconnection.
      await serverManager.checkServerHealth();
      await serverManager.reconnectOfflineServers(forceRediscovery: true);
      if (!mounted) return false;
      if (shouldRetryActiveProfileBindAfterReconnect(
        hasActiveProfile: activeProfile.active != null,
        hasVisibleConnectedServers: multiServerProvider.hasConnectedServers,
        hasManagerOnlineServers: serverManager.onlineServerIds.isNotEmpty,
        hasKnownOfflineServers: serverManager.offlineServerIds.isNotEmpty,
      )) {
        await binder.rebindActive();
      }
      if (!mounted) return false;
      if (multiServerProvider.hasConnectedServers) {
        _offlineUntilConnected = false;
        _handleOfflineStatusChanged();
      }
      // Done only once the shell is really back online; otherwise keep trying.
      return multiServerProvider.hasConnectedServers && !_isOffline;
    } finally {
      setStateIfMounted(() => _isReconnecting = false);
    }
  }

  /// Starts background retries when offline and stops them once online.
  void _syncServerRetry() {
    if (_isOffline) {
      if (!_serverRetry.isRunning) {
        _serverRetry.start();
        unawaited(_loadOfflineServerName());
        if (_showOfflineCard && !_isSidebarFocused) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _showOfflineCard && !_isSidebarFocused) _offlineTryNowFocus.requestFocus();
          });
        }
      }
    } else if (_serverRetry.isRunning) {
      _serverRetry.stop();
    }
  }

  Future<void> _loadOfflineServerName() async {
    final expected = context.read<MultiServerProvider>().expectedServerIds.toSet();
    final List<Connection> connections;
    try {
      connections = await context.read<ConnectionRegistry>().list();
    } catch (_) {
      return;
    }
    final servers = connections.whereType<JellyfinConnection>();
    final match = servers.where((c) => expected.contains(c.serverMachineId)).firstOrNull ?? servers.firstOrNull;
    setStateIfMounted(() => _offlineServerName = match?.serverName);
  }

  /// Offline with nothing else to show (Downloads hidden): the full-screen
  /// "Can't reach the server" card instead of the Settings page.
  bool get _showOfflineCard => _isOffline && !_lastHasDownloads && !_offlineSettingsChosen;

  void _openSettingsFromOfflineCard() {
    setState(() => _offlineSettingsChosen = true);
    _selectTab(NavigationTabId.settings);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _contentFocusScope.requestFocus();
    });
  }

  Widget _buildOfflineCard() {
    return ListenableBuilder(
      listenable: _serverRetry,
      builder: (context, _) => OfflineServerCard(
        serverName: _offlineServerName,
        reason: _offlineModeProvider?.offlineReason,
        secondsLeft: _serverRetry.secondsLeft,
        isRetrying: _serverRetry.isRetrying || _isReconnecting,
        onTryNow: _triggerReconnect,
        onOpenSettings: _openSettingsFromOfflineCard,
        backdropUrl: OfflineBackdropStore.read(),
        tryNowFocusNode: _offlineTryNowFocus,
      ),
    );
  }

  /// Rebuilds navigation after a tab's availability flipped: _currentTab may
  /// need normalizing, and passthrough depends on it being the first tab.
  void _handleTabAvailabilityChanged() {
    final previousTab = _currentTab;
    final nextTab = _normalizeTabForMode(previousTab, _isOffline);
    final restoreContentFocus = previousTab != nextTab && _contentFocusScope.hasFocus;
    setState(() {
      _currentTab = nextTab;
      _mountedTabs.add(nextTab);
      _screens = _buildScreens(_isOffline);
    });

    if (restoreContentFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _currentTab != nextTab) return;
        _onScreen<FocusableTab>(nextTab, (screen) => screen.focusActiveTabIfReady());
      });
    }
  }

  void _handleLiveTvChanged() {
    final hasLiveTv = _multiServerProvider?.hasLiveTv ?? false;
    if (hasLiveTv == _lastHasLiveTv) return;
    _lastHasLiveTv = hasLiveTv;

    _handleTabAvailabilityChanged();

    // A preferred startup section (only Live TV can be deferred) just became
    // available — switch to it via _selectTab so it gets the usual visibility
    // and focus handling. _selectTab clears _pendingStartupTab.
    final pending = _pendingStartupTab;
    if (pending != null && _getVisibleTabs(_isOffline).any((t) => t.id == pending)) {
      _selectTab(pending);
    }
  }

  bool get _showExploreTabSetting => SettingsService.instanceOrNull?.read(SettingsService.showExploreTab) ?? true;

  void _handleCatalogSourcesChanged() {
    final hasExplore = (_catalogSourcesProvider?.hasAnySource ?? false) && _showExploreTabSetting;
    if (hasExplore == _lastHasExplore) return;
    _lastHasExplore = hasExplore;

    _handleTabAvailabilityChanged();
  }

  void _handleDownloadsSettingChanged() {
    final hasDownloads = downloadsEnabled();
    if (hasDownloads == _lastHasDownloads) return;
    _lastHasDownloads = hasDownloads;

    _handleTabAvailabilityChanged();
  }

  void _handleOfflineStatusChanged() {
    final hasVisibleConnectedServers = context.read<MultiServerProvider>().hasConnectedServers;
    if (hasVisibleConnectedServers) _offlineUntilConnected = false;
    final providerOffline = _offlineModeProvider?.isOffline ?? false;
    final newOffline = shouldRenderMainScreenOffline(
      providerOffline: providerOffline,
      startupOfflineUntilConnected: _offlineUntilConnected,
      hasVisibleConnectedServers: hasVisibleConnectedServers,
    );

    if (newOffline == _isOffline) return;

    final previousTab = _currentTab;
    final wasOffline = _isOffline;
    final restoreContentFocus = _contentFocusScope.hasFocus;
    setState(() {
      _isReconnecting = false;
      _isOffline = newOffline;
      _selectedLibraryGlobalKey = _isOffline ? null : _selectedLibraryGlobalKey;

      if (_isOffline) {
        // Remember the online tab so we can restore it when reconnecting.
        if (!wasOffline) {
          _lastOnlineTabId = previousTab;
        }

        final normalizedTab = _normalizeTabForMode(_currentTab, _isOffline);
        _currentTab = normalizedTab;

        // Track if we auto-switched to Downloads (or Settings, when Downloads
        // is hidden) because the previous tab was unavailable.
        _autoSwitchedToDownloads =
            previousTab != normalizedTab &&
            (normalizedTab == NavigationTabId.downloads || normalizedTab == NavigationTabId.settings);
        // Someone already in Settings keeps it; otherwise the card shows.
        _offlineSettingsChosen = previousTab == NavigationTabId.settings;
      } else {
        // Coming back online: restore the last online tab if we forced a switch to Downloads.
        if (_autoSwitchedToDownloads) {
          final restoredTab = _lastOnlineTabId ?? _defaultTabForMode(false);
          _currentTab = _normalizeTabForMode(restoredTab, _isOffline);
        } else {
          _currentTab = _normalizeTabForMode(_currentTab, _isOffline);
        }
        _autoSwitchedToDownloads = false;
        _offlineSettingsChosen = false;
      }
      _mountedTabs.add(_currentTab);
      _screens = _buildScreens(_isOffline);
    });
    _syncServerRetry();
    final currentTab = _currentTab;
    if (previousTab != currentTab && restoreContentFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _currentTab != currentTab) return;
        _onScreen<FocusableTab>(currentTab, (screen) => screen.focusActiveTabIfReady());
      });
    }

    // Refresh sidebar focus after rebuilding navigation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sideNavKey.currentState?.focusActiveItem();
    });

    // Ensure profile settings are warmed when coming back online
    if (!_isOffline) {
      final firstOnline = !_onlineHandlersSetUp;
      _setupOnlineHandlers();
      unawaited(() async {
        final mp = context.read<MultiServerProvider>();
        final binder = context.read<ActiveProfileBinder>();
        binder.start();
        if (!mp.hasConnectedServers && context.read<ActiveProfileProvider>().active != null) {
          await binder.rebindActive();
          if (!mounted) return;
        }
        await context.read<AccountPreferencesController>().ensureActiveLoaded();
        if (!mounted) return;
        if (firstOnline && _companionRemoteSetup) unawaited(_autoStartCompanionRemoteServer());
        await _primeOnlineServices(mp.serverManager);
      }());
    }
  }

  void _focusSidebar() {
    // Capture target before requestFocus() auto-focuses a sidebar descendant
    // and overwrites lastFocusedKey (e.g. to the Libraries toggle button).
    final targetKey = _sideNavKey.currentState?.lastFocusedKey;
    setState(() => _isSidebarFocused = true);
    _sidebarFocusScope.requestFocus();
    // Focus the active item after the focus scope has focus
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sideNavKey.currentState?.focusActiveItem(targetKey: targetKey);
    });
  }

  void _focusContent({bool restorePreviousFocus = true}) {
    setState(() => _isSidebarFocused = false);
    if (restorePreviousFocus) {
      _contentFocusScope.requestFocus();
    }
    // Only programmatically focus if the scope didn't auto-restore a child.
    // This preserves the user's focus position when returning from sidebar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (restorePreviousFocus && _contentFocusScope.focusedChild != null) return;
      _onScreen<FocusableTab>(_currentTab, (screen) => screen.focusActiveTabIfReady());
    });
  }

  /// _isSidebarFocused is hand-toggled; if anything moves real focus into the
  /// content scope without going through _focusContent (e.g. a deferred
  /// focusActiveTabIfReady), collapse the rail to match reality (#1411).
  void _syncSidebarFocusWithContent() {
    if (!mounted || !_isSidebarFocused || !_contentFocusScope.hasFocus) return;
    setState(() => _isSidebarFocused = false);
  }

  void _handleOverlaySheetOpenChanged(bool open) {
    if (_isOverlaySheetOpen == open) return;
    _isOverlaySheetOpen = open;
  }

  double _sideNavigationWidth(BuildContext context, {required bool alwaysExpanded}) {
    final isExpanded = alwaysExpanded || _isSidebarFocused;
    return isExpanded
        ? SideNavigationRailState.expandedWidth
        : SideNavigationRailState.collapsedWidthForContext(context);
  }

  /// Suppress stray back events after a child route pops.
  /// On Android TV the platform popRoute can arrive before the key events,
  /// so BackKeySuppressorObserver misses them and they leak into _handleBackKey.
  bool _suppressBackAfterPop = false;

  KeyEventResult _handleMainBack() {
    final tabs = _getVisibleTabs(_isOffline);
    if (tabs.isEmpty) return KeyEventResult.handled;

    final homeTab = tabs.first.id;
    if (_currentTab != homeTab) {
      _selectTab(homeTab);
      // Keep the focus ring in step with the new selection; the sidebar scope
      // already has focus, so no post-frame deferral is needed.
      _sideNavKey.currentState?.focusHomeItem();
      _lastBackPressAt = null;
      return KeyEventResult.handled;
    }

    // On a computer Back never closes Plezy: the theater PC boots straight into
    // Plezy with no desktop to start it again from (Adrian, 2026-12-21: "it
    // needs to NOT close plezzy from the homescreen"). The window's own close
    // button still quits.
    if (PlatformDetector.isDesktopOS()) {
      _lastBackPressAt = null;
      return KeyEventResult.handled;
    }

    final now = DateTime.now();
    final lastBackPressAt = _lastBackPressAt;
    if (lastBackPressAt != null && now.difference(lastBackPressAt) < _backExitWindow) {
      _lastBackPressAt = null;
      unawaited(AppExitService.requestExit());
      return KeyEventResult.handled;
    }

    _lastBackPressAt = now;
    showMainSnackBar(t.common.pressBackAgainToExit, duration: _backExitWindow);
    return KeyEventResult.handled;
  }

  KeyEventResult _handleMainBackKeyAction(KeyEvent event) {
    if (!event.logicalKey.isBackKey) return KeyEventResult.ignored;

    if (BackKeyUpSuppressor.consumeIfSuppressed(event)) {
      return KeyEventResult.handled;
    }

    if (event is KeyUpEvent) {
      final result = _handleMainBack();
      if (result == KeyEventResult.handled) {
        BackKeyCoordinator.markHandled();
      }
      return result;
    }
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handleBackKey(KeyEvent event) {
    if (ModalRoute.of(context)?.isCurrent != true) {
      return KeyEventResult.ignored;
    }

    if (_suppressBackAfterPop && event.logicalKey.isBackKey) {
      if (event is KeyUpEvent) _suppressBackAfterPop = false;
      return KeyEventResult.handled;
    }

    if (!_isSidebarFocused) {
      // Content focused → move to sidebar
      return handleBackKeyAction(event, _focusSidebar);
    }

    return _handleMainBackKeyAction(event);
  }

  /// F11 toggles OS fullscreen from anywhere in the main UI. The in-player
  /// hotkey (default `f`) only works while the player is mounted; this is
  /// the escape hatch when fullscreen persists after the player closes.
  KeyEventResult _handleFullscreenShortcut(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.f11) return KeyEventResult.ignored;
    if (!PlatformDetector.isDesktopOS()) return KeyEventResult.ignored;

    unawaited(FullscreenStateManager().toggleFullscreen());
    return KeyEventResult.handled;
  }

  /// Desktop physical-keyboard Escape at root Home is reserved for leaving
  /// window fullscreen; it never arms the press-back-again quit, so an Escape
  /// aimed at fullscreen can't close the app (#1748). Remotes, gamepad B, and
  /// system back keep the double-press exit path. On macOS this also keeps
  /// player Escape away from native fullscreen, which is window state shared
  /// by every route.
  KeyEventResult _handleDesktopRootEscape(KeyEvent event) {
    final tabs = _getVisibleTabs(_isOffline);
    final shouldHandle = shouldHandleDesktopRootEscape(
      isDesktop: PlatformDetector.isDesktopOS(),
      isPhysicalKeyboardEvent: event.isPhysicalKeyboardEvent,
      logicalKey: event.logicalKey,
      isCurrentRoute: ModalRoute.of(context)?.isCurrent == true,
      isHomeTab: tabs.isNotEmpty && _currentTab == tabs.first.id,
    );
    if (!shouldHandle) return KeyEventResult.ignored;

    if (event is KeyUpEvent) {
      BackKeyCoordinator.markHandled();
      unawaited(FullscreenStateManager().exitFullscreenIfActive());
    }
    return event is KeyDownEvent || event is KeyRepeatEvent || event is KeyUpEvent
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  KeyEventResult _handlePageRefreshShortcut(KeyEvent event) {
    return dispatchPageRefreshShortcut(event, _screenKeys[_currentTab]?.currentState);
  }

  /// Handle Cmd+F (macOS) / Ctrl+F (Windows/Linux) to navigate to search.
  KeyEventResult _handleSearchShortcut(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.keyF) return KeyEventResult.ignored;

    final isMetaPressed = HardwareKeyboard.instance.isMetaPressed;
    final isControlPressed = HardwareKeyboard.instance.isControlPressed;

    final isMacShortcut = Platform.isMacOS && isMetaPressed && !isControlPressed;
    final isOtherShortcut = !Platform.isMacOS && isControlPressed && !isMetaPressed;

    if (!isMacShortcut && !isOtherShortcut) return KeyEventResult.ignored;
    if (_isOffline) return KeyEventResult.handled;

    _selectTab(NavigationTabId.search);
    if (_isSidebarFocused) _focusContent();
    // Schedule focus after the frame so the search screen is visible in the IndexedStack
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onScreen<SearchInputFocusable>(NavigationTabId.search, (screen) => screen.focusSearchInput());
    });
    return KeyEventResult.handled;
  }

  /// Handle Cmd+, (macOS) / Ctrl+, (Windows/Linux) to open settings (#1909).
  /// Only sees the chord while this route has focus; [SettingsShortcut] above
  /// the profile navigator covers pushed content routes.
  KeyEventResult _handleSettingsShortcut(KeyEvent event) {
    if (!isSettingsShortcut(event)) return KeyEventResult.ignored;
    _openSettings();
    return KeyEventResult.handled;
  }

  @override
  void didPush() {
    // Called when this route has been pushed (initial navigation)
    if (_currentTab == NavigationTabId.discover) {
      _onDiscoverBecameVisible();
    }
  }

  @override
  void didPushNext() {
    // Called when a child route is pushed on top (e.g., video player)
    if (_currentTab == NavigationTabId.discover) {
      _onScreen<TabVisibilityAware>(NavigationTabId.discover, (screen) => screen.onTabHidden());
    }
  }

  @override
  void didPopNext() {
    // Suppress stray back key events from the pop that just returned us here
    _suppressBackAfterPop = true;
    // Auto-clear after 2 frames in case no back event arrives
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _suppressBackAfterPop = false;
      });
    });

    // Called when returning to this route from a child route (e.g., from video player)
    if (_currentTab == NavigationTabId.discover) {
      _onScreen<TabVisibilityAware>(NavigationTabId.discover, (screen) => screen.onTabShown());
      _onDiscoverBecameVisible();
    }
  }

  void _onDiscoverBecameVisible() {
    appLogger.d('Navigated to home');
    // Refresh content when returning to discover page
    _onScreen<Refreshable>(NavigationTabId.discover, (screen) => screen.refresh());
  }

  void _onLibraryOrderChanged() {
    // Refresh side navigation when library order changes
    _sideNavKey.currentState?.reloadLibraries();
  }

  /// Invalidate cached data across screens after a profile switch.
  /// The [ActiveProfileBinder] has already pushed fresh per-server tokens
  /// into [MultiServerManager], so this just clears UI caches and refreshes
  /// the visible screens.
  Future<void> _invalidateAllScreens() async {
    appLogger.d('Invalidating screen data after profile switch');

    final multiServerProvider = context.read<MultiServerProvider>();
    final hiddenLibrariesProvider = context.read<HiddenLibrariesProvider>();
    final librariesProvider = context.read<LibrariesProvider>();
    final playbackStateProvider = context.read<PlaybackStateProvider>();

    // Drop volatile API cache rows before screens kick off their refetch.
    // Pinned rows back offline downloads and must survive profile switches.
    try {
      await ApiCache.clearRegisteredVolatile();
    } catch (e, st) {
      appLogger.w('Failed to clear ApiCache on profile switch', error: e, stackTrace: st);
    }

    await hiddenLibrariesProvider.refresh();
    if (!mounted) return;

    librariesProvider.clear();

    if (multiServerProvider.serverManager.serverIds.isNotEmpty) {
      if (!mounted) return;
      context.read<OfflineWatchSyncService>().onServersConnected();
      // Profile switches re-bind connections — give DownloadProvider a chance
      // to repopulate metadata that the per-backend caches now resolve.
      unawaited(context.read<DownloadProvider>().refreshMetadataFromCache());
      librariesProvider.initialize(multiServerProvider.aggregationService);
      await librariesProvider.refresh();
    }

    playbackStateProvider.clearShuffle();

    _fullRefreshContentTabs();
  }

  void _selectTab(NavigationTabId tab, {bool focusSearchInput = true}) {
    // Guard: ignore if tab isn't available in current mode
    if (!_getVisibleTabs(_isOffline).any((t) => t.id == tab)) return;

    final previousTab = _currentTab;
    final wasMounted = _mountedTabs.contains(tab);
    setState(() {
      _currentTab = tab;
      if (!wasMounted) {
        _mountedTabs.add(tab);
        _screens = _buildScreens(_isOffline);
      }
      // An explicit selection cancels any deferred startup-section switch.
      _pendingStartupTab = null;
      if (_isOffline && tab == NavigationTabId.settings) _offlineSettingsChosen = true;
      if (!_isOffline) {
        _lastOnlineTabId = tab;
      } else if (previousTab != tab) {
        // User made an explicit offline selection, so don't auto-restore later.
        _autoSwitchedToDownloads = false;
      }
    });

    if (previousTab != tab) {
      // The previous tab is necessarily mounted because it was current.
      _onScreen<TabVisibilityAware>(previousTab, (screen) => screen.onTabHidden());
    }

    void notifySelectedScreen() {
      if (previousTab != tab) {
        _onScreen<TabVisibilityAware>(tab, (screen) => screen.onTabShown());
        // Back-to-home keeps the sidebar focused (chain: content → sidebar →
        // home → exit); stealing focus here left _isSidebarFocused stuck true
        // while real focus sat on a content card (#1411).
        // A companion-remote search (focusSearchInput: false) must NOT focus the
        // search input, since focusing it auto-opens the on-screen keyboard; the
        // query submit focuses results instead.
        if (!_isSidebarFocused && (tab != NavigationTabId.search || focusSearchInput)) {
          _onScreen<FocusableTab>(tab, (screen) => screen.focusActiveTabIfReady());
        }
      }

      // Discover: always refresh content (even on re-selection)
      if (!_isOffline && tab == NavigationTabId.discover) {
        _onDiscoverBecameVisible();
      }
    }

    if (wasMounted) {
      notifySelectedScreen();
    } else {
      // A promoted slot does not have a State until this setState has built.
      // Imperative visibility/focus work must wait rather than silently miss.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _currentTab != tab) return;
        notifySelectedScreen();
      });
    }

    // Focus search input after rebuild so IndexedStack has made it visible.
    // Skipped for a companion-remote search (focusSearchInput: false), whose
    // submit runs the search and focuses results without opening the keyboard.
    if (tab == NavigationTabId.search && focusSearchInput) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onScreen<SearchInputFocusable>(NavigationTabId.search, (screen) => screen.focusSearchInput());
      });
    }
  }

  /// Handle library selection from side navigation rail
  void _selectLibrary(String libraryGlobalKey) {
    if (!_getVisibleTabs(_isOffline).any((tab) => tab.id == NavigationTabId.libraries)) return;
    // An IPTV library opens its own full-screen guide (PLAN_SHA_61) and
    // leaves the Libraries tab as it was.
    final library = context
        .read<LibrariesProvider>()
        .libraries
        .where((l) => l.globalKey == libraryGlobalKey)
        .firstOrNull;
    if (library != null && library.isIptv && iptvClientFor(context, library) != null) {
      unawaited(openIptv(context, library));
      return;
    }

    _selectedLibraryGlobalKey = libraryGlobalKey;
    _selectTab(NavigationTabId.libraries);
    // A first visit promotes LibrariesScreen in _selectTab. Wait for its State
    // before applying the requested library and focus; neither action may drop.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _onScreen<LibraryLoadable>(NavigationTabId.libraries, (screen) => screen.loadLibraryByKey(libraryGlobalKey));
      _onScreen<FocusableTab>(NavigationTabId.libraries, (screen) => screen.focusActiveTabIfReady());
    });
  }

  void _openSettings() {
    if (PlatformDetector.shouldUseSideNavigation(context)) {
      _selectTab(NavigationTabId.settings);
      _focusContent(restorePreviousFocus: false);
      return;
    }

    Navigator.push(context, buildSettingsRoute());
  }

  void _handleLibrariesScreenSelected(String libraryGlobalKey) {
    if (_selectedLibraryGlobalKey == libraryGlobalKey) return;
    setState(() => _selectedLibraryGlobalKey = libraryGlobalKey);
  }

  void _showLibraryQuickPicker(BuildContext context) {
    if (_isOffline) return;

    final controller = OverlaySheetController.of(context);
    final groupByServer = SettingsService.instanceOrNull?.read(SettingsService.groupLibrariesByServer) ?? false;

    controller
        .show<String>(
          showDragHandle: true,
          builder: (sheetContext) {
            return Consumer2<LibrariesProvider, HiddenLibrariesProvider>(
              builder: (context, librariesProvider, hiddenLibrariesProvider, _) {
                if (!hiddenLibrariesProvider.isInitialized) {
                  return LibraryQuickPickerSheet(
                    libraries: const [],
                    selectedLibraryKey: _selectedLibraryGlobalKey,
                    isLoading: true,
                    groupByServer: groupByServer,
                    emptyMessage: t.libraries.noLibrariesFound,
                    onSelected: (libraryGlobalKey) => controller.close(libraryGlobalKey),
                  );
                }

                final allLibraries = librariesProvider.libraries;
                final hiddenKeys = hiddenLibrariesProvider.hiddenLibraryKeys;
                final visibleLibraries = allLibraries
                    .where((library) => !hiddenKeys.contains(library.globalKey))
                    .toList();
                final emptyMessage = allLibraries.isEmpty
                    ? t.libraries.noLibrariesFound
                    : t.libraries.allLibrariesHidden;

                return LibraryQuickPickerSheet(
                  libraries: visibleLibraries,
                  selectedLibraryKey: _selectedLibraryGlobalKey,
                  isLoading: librariesProvider.isLoading,
                  groupByServer: groupByServer,
                  emptyMessage: emptyMessage,
                  onSelected: (libraryGlobalKey) => controller.close(libraryGlobalKey),
                );
              },
            );
          },
        )
        .then((libraryGlobalKey) {
          if (!mounted || libraryGlobalKey == null) return;
          _selectLibrary(libraryGlobalKey);
        });
  }

  /// Whether the Live TV tab is currently visible
  /// Use the synchronized value so screens list and nav bar always agree.
  /// Updated by _handleLiveTvChanged when the provider notifies.
  bool get _hasLiveTv => _lastHasLiveTv;

  List<NavigationTab> _getVisibleTabs(bool isOffline) {
    return NavigationTab.getVisibleTabs(
      isOffline: isOffline,
      hasLiveTv: _hasLiveTv,
      hasExplore: _lastHasExplore,
      hasDownloads: _lastHasDownloads,
    );
  }

  List<NavigationTab> _getBottomNavigationTabs(BuildContext context) {
    return mainScreenBottomNavigationTabs(
      visibleTabs: _getVisibleTabs(_isOffline),
      isMobile: PlatformDetector.isMobile(context),
      isOffline: _isOffline,
      currentTab: _currentTab,
    );
  }

  /// Invoke [fn] on a mounted tab's current [State] when it implements the
  /// capability [T]. Passive broadcasts deliberately tolerate an unvisited
  /// tab; imperative actions select it first and defer until after its build.
  void _onScreen<T>(NavigationTabId tab, void Function(T state) fn) {
    if (_screenKeys[tab]?.currentState case final T state) fn(state);
  }

  /// Full-refresh mounted primary content tabs after profile invalidation.
  /// Unvisited tabs have no stale UI state and initialize against the rebound
  /// providers when they are first selected.
  void _fullRefreshContentTabs() {
    for (final tab in _contentTabs) {
      _onScreen<FullRefreshable>(tab, (screen) => screen.fullRefresh());
    }
  }

  /// Online-entry variant used by [_primeOnlineServices]. Only mounted tabs
  /// need priming: an unvisited tab performs its initial load when selected,
  /// and mounting it here would restore the startup work this lazy stack avoids.
  void _primeContentTabs() {
    for (final tab in _contentTabs) {
      _onScreen<FullRefreshable>(tab, (screen) => screen.primeRefresh());
    }
  }

  static const _contentTabs = [NavigationTabId.discover, NavigationTabId.libraries, NavigationTabId.search];

  Widget _buildBottomNavigationBar(BuildContext context, {required bool hideLabels}) {
    final tabs = _getBottomNavigationTabs(context);
    final selectedIndex = tabs.indexWhere((tab) => tab.id == _currentTab);
    final navigationBar = NavigationBar(
      selectedIndex: selectedIndex >= 0 ? selectedIndex : 0,
      onDestinationSelected: (i) {
        if (i >= 0 && i < tabs.length) _selectTab(tabs[i].id);
      },
      labelBehavior: hideLabels
          ? NavigationDestinationLabelBehavior.alwaysHide
          : NavigationDestinationLabelBehavior.alwaysShow,
      destinations: tabs.map((tab) => tab.toDestination()).toList(),
    );

    final librariesIndex = tabs.indexWhere((tab) => tab.id == NavigationTabId.libraries);
    if (tabs.isEmpty) return navigationBar;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth) return navigationBar;

        // A destination gets an equal share of the bar and spends all of it on
        // the label, so that share is what the labels have to fit into.
        final itemWidth = constraints.maxWidth / tabs.length;
        final bar = hideLabels
            ? navigationBar
            : NavigationLabelScale(
                labels: [for (final tab in tabs) tab.getLabel()],
                labelWidth: itemWidth,
                style: navigationBarLabelStyle(context),
                child: navigationBar,
              );
        if (librariesIndex < 0) return bar;

        final isRtl = Directionality.of(context) == TextDirection.rtl;
        final left = isRtl ? constraints.maxWidth - (itemWidth * (librariesIndex + 1)) : itemWidth * librariesIndex;

        return Stack(
          children: [
            bar,
            Positioned(
              left: left,
              top: 0,
              bottom: 0,
              width: itemWidth,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                excludeFromSemantics: true,
                onLongPress: () {
                  Feedback.forLongPress(context);
                  _showLibraryQuickPicker(context);
                },
                child: const SizedBox.expand(),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final useSideNav = PlatformDetector.shouldUseSideNavigation(context);

    return _buildContent(context, useSideNav);
  }

  Widget _buildContent(BuildContext context, bool useSideNav) {
    if (useSideNav) {
      return SettingValueBuilder<bool>(
        pref: SettingsService.alwaysKeepSidebarOpen,
        builder: (context, alwaysExpanded, _) {
          final targetContentOffset = _sideNavigationWidth(context, alwaysExpanded: alwaysExpanded);
          final reservedContentOffset = alwaysExpanded
              ? SideNavigationRailState.expandedWidth
              : SideNavigationRailState.collapsedWidthForContext(context);

          return OverlaySheetHost(
            onOpenChanged: _handleOverlaySheetOpenChanged,
            // canPop:false blocks the system route-pop (matching the old inert
            // PopScope). The dpad/key back chain (content → top tabs → sidebar →
            // home) is owned entirely by the key path below; there is NO
            // onSystemBack because a pure popRoute must not short-circuit that
            // chain to home. The host still closes an open sheet on system back.
            canPop: false,
            child: Focus(
              onKeyEvent: (node, event) {
                final rootEscapeResult = _handleDesktopRootEscape(event);
                if (rootEscapeResult == KeyEventResult.handled) return rootEscapeResult;
                final fullscreenResult = _handleFullscreenShortcut(event);
                if (fullscreenResult == KeyEventResult.handled) return fullscreenResult;
                final refreshResult = _handlePageRefreshShortcut(event);
                if (refreshResult == KeyEventResult.handled) return refreshResult;
                final searchResult = _handleSearchShortcut(event);
                if (searchResult == KeyEventResult.handled) return searchResult;
                final settingsResult = _handleSettingsShortcut(event);
                if (settingsResult == KeyEventResult.handled) return settingsResult;
                return _handleBackKey(event);
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewportWidth = constraints.maxWidth;
                  // Layout from the tween END value: deriving it from the
                  // animated value changed MainScreenFocusScope every tick
                  // of the sidebar expansion, rebuilding every dependent
                  // (the whole TV content tree) per frame. The slide is a
                  // paint-only translate on the content below instead.
                  final contentLayout = mainScreenSideNavigationContentLayout(
                    viewportWidth: viewportWidth,
                    currentSideNavigationWidth: targetContentOffset,
                    reservedSideNavigationWidth: reservedContentOffset,
                  );
                  return MainScreenFocusScope(
                    focusSidebar: _focusSidebar,
                    sideNavigationWidth: targetContentOffset,
                    reservedSideNavigationWidth: reservedContentOffset,
                    foregroundLeft: contentLayout.left,
                    foregroundWidth: contentLayout.width,
                    viewportWidth: viewportWidth,
                    selectLibrary: _selectLibrary,
                    openSettings: _openSettings,
                    child: SideNavigationScope(
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned.fill(child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor)),
                          Positioned(
                            top: 0,
                            bottom: 0,
                            left: contentLayout.left,
                            width: contentLayout.width,
                            child: TweenAnimationBuilder<double>(
                              duration: SideNavigationRailState.expandDuration,
                              curve: SideNavigationRailState.expandCurve,
                              tween: Tween<double>(end: targetContentOffset),
                              child: FocusScope(
                                node: _contentFocusScope,
                                // No autofocus - we control focus programmatically to prevent
                                // autofocus from stealing focus back after setState() rebuilds
                                child: _buildTickerAwareStack(),
                              ),
                              // Duration/curve must stay in sync with
                              // SideNavigationBleedBuilder and the rail's width
                              // animation so all three track tick for tick.
                              builder: (context, contentLeftPadding, contentChild) {
                                return Transform.translate(
                                  offset: Offset(contentLeftPadding - targetContentOffset, 0),
                                  child: contentChild!,
                                );
                              },
                            ),
                          ),
                          // Scrim behind the modal (hover/touch) rail
                          // overlay; purely visual so content stays
                          // interactive and hover-out still collapses.
                          Positioned.fill(
                            child: IgnorePointer(
                              child: AnimatedOpacity(
                                opacity: _isSidebarFloatingPanel ? 1.0 : 0.0,
                                duration: SideNavigationRailState.expandDuration,
                                curve: SideNavigationRailState.expandCurve,
                                child: const ColoredBox(color: Color(0x66000000)),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            bottom: 0,
                            left: 0,
                            child: FocusScope(
                              node: _sidebarFocusScope,
                              child: SideNavigationRail(
                                key: _sideNavKey,
                                selectedTab: _currentTab,
                                selectedLibraryKey: _selectedLibraryGlobalKey,
                                isOfflineMode: _isOffline,
                                isSidebarFocused: _isSidebarFocused,
                                alwaysExpanded: alwaysExpanded,
                                isReconnecting: _isReconnecting,
                                onDestinationSelected: (tab) {
                                  final restorePreviousFocus = tab == _currentTab;
                                  _selectTab(tab);
                                  _focusContent(restorePreviousFocus: restorePreviousFocus);
                                },
                                onLibrarySelected: (key) {
                                  _selectLibrary(key);
                                  _focusContent(restorePreviousFocus: false);
                                },
                                onNavigateToContent: _focusContent,
                                onFloatingPanelChanged: (floating) {
                                  if (_isSidebarFloatingPanel == floating) return;
                                  setState(() => _isSidebarFloatingPanel = floating);
                                },
                                onReconnect: _triggerReconnect,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      );
    }

    return OverlaySheetHost(
      onOpenChanged: _handleOverlaySheetOpenChanged,
      // Host owns sheet + system back; onSystemBack mirrors the old PopScope
      // (go to home tab, then press-back-twice to exit).
      canPop: false,
      onSystemBack: () {
        if (BackKeyCoordinator.consumeIfHandled()) return;
        _handleMainBack();
      },
      child: ScaffoldMessenger(
        key: ProfileNavigationScope.of(context).mainScaffoldMessengerKey,
        child: PlatformDetector.shouldUseLandscapeNavigationRail(context)
            ? _buildLandscapeShell(context)
            : _buildPortraitShell(context),
      ),
    );
  }

  /// Mobile landscape: the bottom bar's destinations on a leading rail, the
  /// content beside it. The rail absorbs the leading system inset itself, so
  /// the content must not indent for it a second time.
  Widget _buildLandscapeShell(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (context) {
          final isRtl = Directionality.of(context) == TextDirection.rtl;
          return Row(
            children: [
              SettingValueBuilder<bool>(
                pref: SettingsService.showNavBarLabels,
                builder: (context, showNavBarLabels, _) {
                  return MobileNavigationRail(
                    tabs: _getBottomNavigationTabs(context),
                    selectedTab: _currentTab,
                    showLabels: showNavBarLabels,
                    onDestinationSelected: _selectTab,
                    onLibrariesLongPress: () => _showLibraryQuickPicker(context),
                    isOffline: _isOffline,
                    isReconnecting: _isReconnecting,
                    onReconnect: _triggerReconnect,
                  );
                },
              ),
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeLeft: !isRtl,
                  removeRight: isRtl,
                  child: _buildTickerAwareStack(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPortraitShell(BuildContext context) {
    return Scaffold(
      body: _buildTickerAwareStack(showOfflineBar: false),
      bottomNavigationBar: Column(
        mainAxisSize: .min,
        children: [
          // Reconnect bar when offline
          if (_isOffline)
            Material(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: InkWell(
                onTap: _isReconnecting ? null : _triggerReconnect,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisAlignment: .center,
                    children: [
                      if (_isReconnecting)
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        )
                      else
                        AppIcon(Symbols.wifi_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        t.common.reconnect,
                        style: TextStyle(fontSize: 14, fontWeight: .w500, color: Theme.of(context).colorScheme.primary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SettingValueBuilder<bool>(
            pref: SettingsService.showNavBarLabels,
            builder: (context, showNavBarLabels, _) {
              final hideLabels = !showNavBarLabels;
              return NavigationBarTheme(
                data: NavigationBarTheme.of(context).copyWith(height: hideLabels ? 56 : null),
                child: _buildBottomNavigationBar(context, hideLabels: hideLabels),
              );
            },
          ),
        ],
      ),
    );
  }
}
