import '../connection/connection.dart';
import '../connection/connection_registry.dart';
import '../models/plezyfin_person.dart';
import '../utils/app_logger.dart';
import 'active_profile_provider.dart';
import 'profile_connection.dart';
import 'profile_connection_registry.dart';

/// "Pick a person + PIN" (PLAN_PFN_95; Plezy side local/plans/plezyfin-pick-pin.md).
///
/// A PlezyFin person switch keeps the Plezy profile and swaps which server user its PlezyFin connection signs in as:
/// the profile's join row moves from `machine/oldUser` to `machine/newUser`. Device settings stay; user settings come
/// from the server ([[user-vs-device-prefs]]).

/// The active profile's PlezyFin connection (its default one first), or null when there is no active profile or it
/// has no PlezyFin connection.
({ProfileConnection row, JellyfinConnection connection})? activePlezyFinConnection(ActiveProfileProvider active) {
  final profileId = active.activeId;
  if (profileId == null) return null;
  final rows = [...?active.connectionsByProfile[profileId]]
    ..sort((a, b) => (b.isDefault ? 1 : 0) - (a.isDefault ? 1 : 0));
  for (final row in rows) {
    final connection = active.connectionsById[row.connectionId];
    if (connection is JellyfinConnection) return (row: row, connection: connection);
  }
  return null;
}

/// Store the token a Switch handed back, before anything else talks to the server: the server signed the old token
/// out when it answered, so a crash between the answer and this save leaves the device signed out.
///
/// Writes the new connection row and the profile's join row (keeping its default flag), then drops the old join
/// row. The old connection row itself is left for [ProfileConnectionCleanup] (another profile may still use it).
Future<JellyfinConnection> savePlezyFinPersonSwitch({
  required ConnectionRegistry connections,
  required ProfileConnectionRegistry profileConnections,
  required String profileId,
  required JellyfinConnection from,
  required PlezyFinSwitchResult result,
  DateTime? now,
}) async {
  final at = now ?? DateTime.now();
  final next = from.copyWith(
    id: '${from.serverMachineId}/${result.userId}',
    userId: result.userId,
    userName: result.userName,
    accessToken: result.accessToken,
    isAdministrator: result.isAdministrator,
    primaryImageTag: result.primaryImageTag,
    clearPrimaryImageTag: result.primaryImageTag == null,
    lastAuthenticatedAt: at,
  );
  final oldRow = await profileConnections.get(profileId, from.id);
  await connections.upsert(next);
  await profileConnections.upsert(
    ProfileConnection(
      profileId: profileId,
      connectionId: next.id,
      userToken: result.accessToken,
      userIdentifier: result.userId,
      tokenAcquiredAt: at,
      lastUsedAt: at,
    ),
    makeDefault: oldRow?.isDefault ?? false,
  );
  appLogger.i('Switch: token saved for ${result.userName}');
  if (next.id != from.id && oldRow != null) {
    await profileConnections.remove(profileId, from.id);
  }
  return next;
}
