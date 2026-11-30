import 'dart:async';
import '../../utils/app_logger.dart';
import '../server_messages.dart';
import 'dart:convert';

import '../../media/media_browser_dialect.dart';
import 'library_event_socket.dart';
import 'old_school_guide_events.dart';
import 'remote_user_data_events.dart';

/// MediaBrowser (Jellyfin/Emby) session socket:
/// `ws(s)://<server><dialect.webSocketPath>?<dialect token key>=<token>&deviceId=<id>`.
///
/// Protocol (verified against Jellyfin 10.11 and Emby 4.9.5):
/// - The server opens with `ForceKeepAlive` whose `Data` is the timeout in
///   seconds; the client must send `{"MessageType": "KeepAlive"}` within it
///   or the session is dropped. jellyfin-web pings at half the timeout.
/// - `LibraryChanged` carries the batched change sets — the server already
///   coalesces a scan into one frame (~30 s trailing), delivered to admin
///   and non-admin sessions alike:
///
/// ```json
/// {"MessageType": "LibraryChanged", "Data": {
///   "FoldersAddedTo": [...], "FoldersRemovedFrom": [...],
///   "ItemsAdded": [...], "ItemsRemoved": [...], "ItemsUpdated": [...],
///   "CollectionFolders": ["f137a2dd..."], "IsEmpty": false}}
/// ```
///
/// Emby additionally requires the session to have registered device
/// capabilities before it routes `LibraryChanged` frames — see
/// [MediaBrowserDialect.requiresSessionCapabilitiesForLibraryEvents]; the
/// client supplies that call through [registerCapabilities].
/// - PlezyFin adds `OldSchoolGuideChanged` (`{"ChannelIds", "From", "To"}`)
///   when stored Old School guide entries change (PLAN_PFN_87); it goes to
///   [OldSchoolGuideEvents], not the library-change path; so does
///   `OldSchoolRemindersChanged` (PLAN_PFN_100).
/// - `UserDataChanged` carries this user's new watch state for items changed on
///   any device (`{"UserId", "UserDataList": [UserItemDataDto...]}`); it goes to
///   [RemoteUserDataEvents] (local/plans/watched-on-other-tv.md).
class MediaBrowserLibraryEventSocket extends LibraryEventSocket {
  MediaBrowserLibraryEventSocket({
    required super.serverId,
    required this.dialect,
    required this.baseUrl,
    required this.accessToken,
    required this.deviceId,
    String? cacheServerId,
    this.registerCapabilities,
    OldSchoolGuideEvents? oldSchoolGuideEvents,
    RemoteUserDataEvents? remoteUserDataEvents,
    super.channelFactory,
    super.debounce = const Duration(seconds: 2),
    super.retryBaseDelay,
    super.maxConnectAttempts,
  }) : cacheServerId = cacheServerId ?? serverId.value,
       _oldSchoolGuideEvents = oldSchoolGuideEvents ?? OldSchoolGuideEvents.instance,
       _remoteUserDataEvents = remoteUserDataEvents ?? RemoteUserDataEvents.instance;

  final MediaBrowserDialect dialect;

  /// Read live so an endpoint failover lands on the next connect attempt.
  final String Function() baseUrl;
  final String accessToken;
  final String deviceId;

  /// The client's user-scoped cache id, so watch patches made from
  /// `UserDataChanged` land under the same user as the client's own.
  final String cacheServerId;

  /// Runs before each connect on dialects that need it (Emby's
  /// `POST /Sessions/Capabilities/Full`).
  final Future<void> Function()? registerCapabilities;

  final OldSchoolGuideEvents _oldSchoolGuideEvents;
  final RemoteUserDataEvents _remoteUserDataEvents;

  /// Set after the first connect, so only a reconnect asks pages to resync.
  bool _connectedBefore = false;

  Timer? _keepAliveTimer;

  @override
  Uri buildUri() {
    final base = webSocketBase(baseUrl());
    return base.replace(
      path: '${base.path}${dialect.webSocketPath}',
      queryParameters: {dialect.tokenQueryParam: accessToken, 'deviceId': deviceId},
    );
  }

  @override
  Future<void> prepareConnection() async {
    final register = registerCapabilities;
    if (register == null) return;
    if (dialect.requiresSessionCapabilitiesForLibraryEvents) {
      // Without this Emby accepts the socket but never routes LibraryChanged
      // to it. A failure fails the attempt into the normal retry path.
      await register();
      return;
    }
    // Jellyfin routes library events either way; the capabilities only say
    // this session shows server messages, so a failure costs nothing more.
    try {
      await register();
    } catch (e) {
      appLogger.d('Session capabilities not registered', error: e);
    }
  }

  @override
  void onFrame(dynamic frame) {
    final message = tryDecodeJsonFrame(frame);
    if (message == null) return;
    switch (message['MessageType']) {
      case 'ForceKeepAlive':
        _startKeepAlive(message['Data']);
      case 'LibraryChanged':
        _handleLibraryChanged(message['Data']);
      case 'OldSchoolGuideChanged':
        final change = OldSchoolGuideChange.fromJson(serverId, message['Data']);
        if (change != null) _oldSchoolGuideEvents.notifyChanged(change);
      case 'UserDataChanged':
        final entries = RemoteUserData.listFromMessage(message['Data']);
        if (entries.isNotEmpty) {
          _remoteUserDataEvents.notify(
            RemoteUserDataChange(serverId: serverId, cacheServerId: cacheServerId, entries: entries),
          );
        }
      case 'OldSchoolRemindersChanged':
        _oldSchoolGuideEvents.notifyRemindersChanged(serverId);
      case 'GeneralCommand':
        // Fork: on-screen messages from the server ("Upgrade Ready").
        final data = message['Data'];
        if (data is Map && data['Name'] == 'DisplayMessage') {
          final shown = ServerMessage.fromArguments(serverId, data['Arguments']);
          if (shown != null) ServerMessages.instance.add(shown);
        }
      default:
        // KeepAlive acks, RefreshProgress, session traffic — not library
        // content.
        break;
    }
  }

  void _handleLibraryChanged(dynamic data) {
    if (data is! Map) return;
    bool nonEmpty(dynamic value) => value is List && value.isNotEmpty;
    final collectionFolders = data['CollectionFolders'];
    final itemsRemoved = data['ItemsRemoved'];
    final itemsUpdated = data['ItemsUpdated'];
    scheduleLibraryChange(
      libraryIds: [
        if (collectionFolders is List)
          for (final id in collectionFolders)
            if (id != null) id.toString(),
      ],
      removedItemIds: [
        if (itemsRemoved is List)
          for (final id in itemsRemoved)
            if (id != null) id.toString(),
      ],
      // A server-side file swap keeps the item id and arrives here, so open
      // screens can refetch exactly that item.
      updatedItemIds: [
        if (itemsUpdated is List)
          for (final id in itemsUpdated)
            if (id != null) id.toString(),
      ],
      added: nonEmpty(data['ItemsAdded']) || nonEmpty(data['FoldersAddedTo']),
      removed: nonEmpty(itemsRemoved) || nonEmpty(data['FoldersRemovedFrom']),
      updated: nonEmpty(itemsUpdated),
    );
  }

  void _startKeepAlive(dynamic timeoutSeconds) {
    final seconds = timeoutSeconds is num ? timeoutSeconds.toInt() : 60;
    // Half the advertised timeout, floored so a bogus tiny value cannot spin.
    final interval = Duration(seconds: (seconds ~/ 2).clamp(10, 300));
    _keepAliveTimer?.cancel();
    _keepAliveTimer = Timer.periodic(interval, (_) => _sendKeepAlive());
    _sendKeepAlive();
  }

  void _sendKeepAlive() => sendFrame(jsonEncode(const {'MessageType': 'KeepAlive'}));

  /// Notices may have been missed while the socket was down: an open Old
  /// School guide re-fetches once, and after a reconnect pages showing watch
  /// state resync once.
  @override
  void onConnected() {
    _oldSchoolGuideEvents.notifyConnected(serverId);
    if (_connectedBefore) {
      _remoteUserDataEvents.notify(
        RemoteUserDataChange(serverId: serverId, cacheServerId: cacheServerId, resync: true),
      );
    }
    _connectedBefore = true;
  }

  @override
  void onDisconnected() {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;
  }
}
