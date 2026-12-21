import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:plezy/providers/hidden_libraries_provider.dart';
import 'package:plezy/services/jellyfin_client.dart';

import 'backend_client_fixtures.dart';
import 'http_fixtures.dart';

/// Binds [provider] to a plain (non-PlezyFin) Jellyfin server for each of
/// [serverIds], so `setLibraryState` can store a library's state the way it
/// does for any MediaBrowser library: the server-side hidden flag through
/// `/Users/{id}/Configuration`, the device state locally. Returns the clients
/// (close them in a tear-down) and the configuration bodies each one received.
({List<JellyfinClient> clients, List<Map<String, dynamic>> posted}) bindPlainJellyfinServers(
  HiddenLibrariesProvider provider, {
  required List<String> serverIds,
}) {
  final posted = <Map<String, dynamic>>[];
  final clients = <String, JellyfinClient>{};
  for (final serverId in serverIds) {
    final excludes = <String>[];
    clients[serverId] = testJellyfinClient(
      connection: testJellyfinConnection(machineId: serverId),
      handler: (request) async {
        // Not a PlezyFin server, so the provider stays in device mode.
        if (request.url.path == '/System/Info/Public') return jsonResponse({'Id': serverId});
        if (request.method == 'GET' && request.url.path == '/Users/Me') {
          return jsonResponse({
            'Configuration': {'MyMediaExcludes': excludes},
          });
        }
        if (request.method == 'POST' && request.url.path == '/Users/user-1/Configuration') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          posted.add(body);
          excludes
            ..clear()
            ..addAll(((body['MyMediaExcludes'] as List?) ?? const []).cast<String>());
          return http.Response('', 204);
        }
        return http.Response('', 404);
      },
    );
  }
  provider.bind(clientFor: (serverId) => clients[serverId.toString()], onServerHiddenChanged: (_, _) {});
  return (clients: clients.values.toList(), posted: posted);
}
