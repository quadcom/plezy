import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plezy/dev/dev_actions.dart';
import 'package:plezy/dev/mcp_server.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/utils/app_logger.dart';
import 'package:plezy/utils/dev_log_file.dart';

import '../test_helpers/io_fakes.dart';
import '../test_helpers/prefs.dart';

/// Plezy's MCP server (local/plans/plezy-mcp.md): JSON-RPC over a real
/// loopback HTTP connection, the way Claude reaches it from another computer.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late PathProviderPlatform originalPlatform;
  late HttpClient client;
  var echoRuns = 0;

  // A read-only action that needs no app around it.
  final echo = DevAction(
    name: 'test.echo',
    group: 'look',
    description: 'Echoes its inputs back.',
    inputs: const [
      DevActionInput('text', 'string', 'Words to echo.', required: true),
      DevActionInput('times', 'int', 'How many times.'),
      DevActionInput('loud', 'bool', 'Shout it.'),
      DevActionInput('mood', 'choice', 'How it sounds.', choices: ['calm', 'odd']),
    ],
    run: (args) async {
      echoRuns++;
      if (args['text'] == 'fail') throw StateError('Echo refused.');
      return {'echo': args['text'], 'times': args['times']};
    },
  );

  setUpAll(() {
    // The test binding answers every HttpClient request with a fake 400; this test needs real ones.
    HttpOverrides.global = null;
    PackageInfo.setMockInitialValues(
      appName: 'Plezy',
      packageName: 'plezy',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
  });

  setUp(() async {
    originalPlatform = PathProviderPlatform.instance;
    tempRoot = Directory.systemTemp.createTempSync('mcp_server_test');
    PathProviderPlatform.instance = FakePathProvider(tempRoot);
    setLoggerLevel(false);
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
    echoRuns = 0;
    DevActions.all.add(echo);
    McpServer.configure();
    await DevLogFile.setSwitch(true);
    await McpServer.settled;
    client = HttpClient();
  });

  tearDown(() async {
    client.close(force: true);
    DevActions.all.remove(echo);
    DevActions.debugReset();
    await DevLogFile.setSwitch(false);
    await McpServer.settled;
    setLoggerLevel(false);
    PathProviderPlatform.instance = originalPlatform;
    tempRoot.deleteSync(recursive: true);
  });

  File logsFile(String name) => File(p.join(tempRoot.path, 'support', 'logs', name));

  Future<({int status, String body})> post(
    Object? message, {
    String? token,
    Map<String, String> headers = const {},
  }) async {
    final request = await client.post('127.0.0.1', McpServer.port, McpServer.path);
    request.headers.contentType = ContentType.json;
    final bearer = token ?? McpServer.token;
    if (bearer != null) request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
    headers.forEach(request.headers.set);
    request.write(message is String ? message : jsonEncode(message));
    final response = await request.close();
    return (status: response.statusCode, body: await utf8.decodeStream(response));
  }

  Future<Map<String, dynamic>> rpc(String method, [Map<String, Object?>? params]) async {
    final reply = await post({'jsonrpc': '2.0', 'id': 7, 'method': method, 'params': ?params});
    expect(reply.status, HttpStatus.ok, reason: reply.body);
    final json = jsonDecode(reply.body) as Map<String, dynamic>;
    expect(json['id'], 7);
    return json;
  }

  Future<Map<String, dynamic>> callTool(String name, [Map<String, Object?>? arguments]) async =>
      (await rpc('tools/call', {'name': name, 'arguments': ?arguments}))['result'] as Map<String, dynamic>;

  String text(Map<String, dynamic> result) => ((result['content'] as List).single as Map)['text'] as String;

  test('starts with developer mode, writes its token and port, and cleans up when it goes off', () async {
    expect(McpServer.port, isNot(0));
    expect(logsFile('mcp-token').readAsStringSync(), McpServer.token);
    expect(McpServer.token, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    expect(logsFile('mcp.port').readAsStringSync(), '${McpServer.port}');

    await DevLogFile.setSwitch(false);
    await McpServer.settled;
    expect(McpServer.port, 0);
    expect(logsFile('mcp-token').existsSync(), isFalse);
    expect(logsFile('mcp.port').existsSync(), isFalse);
  });

  test('initialize names the server, agrees a protocol version and says how to use the tools', () async {
    final json = await rpc('initialize', {
      'protocolVersion': '2025-06-18',
      'capabilities': <String, Object?>{},
      'clientInfo': {'name': 'test', 'version': '1'},
    });
    final result = json['result'] as Map<String, dynamic>;
    expect(result['protocolVersion'], '2025-06-18');
    expect(result['capabilities'], {
      'tools': {'listChanged': false},
    });
    expect(result['serverInfo'], {'name': 'plezy', 'version': '1.2.3+4'});
    expect(result['instructions'], allOf(contains('ui_screen'), contains('ui_read'), contains('ui_key')));

    final older = await rpc('initialize', {'protocolVersion': '2025-03-26'});
    expect((older['result'] as Map)['protocolVersion'], '2025-03-26');
    final unknown = await rpc('initialize', {'protocolVersion': '1999-01-01'});
    expect((unknown['result'] as Map)['protocolVersion'], McpServer.protocolVersion);
  });

  test('notifications get 202 with no body; ping gets an empty result', () async {
    final note = await post({'jsonrpc': '2.0', 'method': 'notifications/initialized'});
    expect(note.status, HttpStatus.accepted);
    expect(note.body, isEmpty);
    expect((await rpc('ping'))['result'], isEmpty);
  });

  test('tools/list maps names and builds each input schema', () async {
    final tools = ((await rpc('tools/list'))['result'] as Map)['tools'] as List;
    final byName = {for (final t in tools.cast<Map<String, dynamic>>()) t['name'] as String: t};

    final tool = byName['test_echo']!;
    expect(tool['description'], 'Echoes its inputs back.');
    expect(tool['annotations'], {'readOnlyHint': true});
    expect(tool['inputSchema'], {
      'type': 'object',
      'properties': {
        'text': {'type': 'string', 'description': 'Words to echo.'},
        'times': {'type': 'integer', 'description': 'How many times.'},
        'loud': {'type': 'boolean', 'description': 'Shout it.'},
        'mood': {
          'type': 'string',
          'description': 'How it sounds.',
          'enum': ['calm', 'odd'],
        },
      },
      'required': ['text'],
    });

    // Real actions: dots become underscores, and changing actions are not read-only.
    expect((byName['ui_key']!['annotations'] as Map)['readOnlyHint'], isFalse);
    expect((byName['app_status']!['annotations'] as Map)['readOnlyHint'], isTrue);

    // Dev channel commands.
    final set = byName['channel_settings_set']!;
    expect((set['annotations'] as Map)['readOnlyHint'], isFalse);
    expect((set['inputSchema'] as Map)['required'], ['key', 'value']);
    final agent = byName['channel_agent']!['inputSchema'] as Map;
    expect(((agent['properties'] as Map)['arguments'] as Map)['additionalProperties'], isTrue);
    expect((byName['channel_status']!['annotations'] as Map)['readOnlyHint'], isTrue);
  });

  test('every action and channel command gets its own valid tool name', () async {
    expect(McpServer.channelCommandsWithoutTool, isEmpty);
    final tools = ((await rpc('tools/list'))['result'] as Map)['tools'] as List;
    final names = [for (final t in tools.cast<Map<String, dynamic>>()) t['name'] as String];
    expect(names.toSet(), hasLength(names.length));
    expect(names.length, DevActions.all.length + 14);
    for (final name in names) {
      expect(name, matches(RegExp(r'^[a-zA-Z0-9_-]{1,64}$')));
    }
  });

  test('tools/call runs the action and returns its JSON as text', () async {
    final result = await callTool('test_echo', {'text': 'hello', 'times': '2'});
    expect(result['isError'], isNot(true));
    final content = (result['content'] as List).single as Map<String, dynamic>;
    expect(content['type'], 'text');
    expect(jsonDecode(content['text'] as String), {'echo': 'hello', 'times': 2});
    expect(echoRuns, 1);
  });

  test('a failing or misused action comes back as isError', () async {
    final failed = await callTool('test_echo', {'text': 'fail'});
    expect(failed['isError'], isTrue);
    expect(text(failed), 'Echo refused.');

    final missing = await callTool('test_echo', {});
    expect(missing['isError'], isTrue);
    expect(text(missing), contains('needs "text"'));
  });

  test('channel tools run the dev channel commands', () async {
    final ping = await callTool('channel_ping');
    expect(ping['isError'], isNot(true));
    expect(jsonDecode(text(ping)), 'pong');

    final events = await callTool('channel_events', {'count': 5});
    expect(jsonDecode(text(events)), isA<List<dynamic>>());

    final noVideo = await callTool('channel_mpv_get', {'name': 'pause'});
    expect(noVideo['isError'], isTrue);
    expect(text(noVideo), 'No video is playing.');

    final stray = await callTool('channel_ping', {'loud': true});
    expect(stray['isError'], isTrue);
    expect(text(stray), contains('no input "loud"'));

    final needs = await callTool('channel_mpv_get');
    expect(needs['isError'], isTrue);
    expect(text(needs), contains('"name" or "names"'));
  });

  test('an unknown tool or method is a JSON-RPC error', () async {
    final tool = await rpc('tools/call', {'name': 'no_such_tool'});
    expect((tool['error'] as Map)['code'], -32602);
    expect(tool.containsKey('result'), isFalse);

    final method = await rpc('resources/list');
    expect((method['error'] as Map)['code'], -32601);
  });

  test('bad JSON is a parse error; a batch gets a batch reply', () async {
    final bad = await post('{not json');
    expect(bad.status, HttpStatus.ok);
    expect(((jsonDecode(bad.body) as Map)['error'] as Map)['code'], -32700);

    final batch = await post([
      {'jsonrpc': '2.0', 'id': 1, 'method': 'ping'},
      {'jsonrpc': '2.0', 'method': 'notifications/initialized'},
      {'jsonrpc': '2.0', 'id': 2, 'method': 'tools/list'},
    ]);
    final replies = (jsonDecode(batch.body) as List).cast<Map<String, dynamic>>();
    expect(replies.map((r) => r['id']), [1, 2]);
  });

  test('a missing or wrong token gets 401', () async {
    final request = await client.post('127.0.0.1', McpServer.port, McpServer.path);
    request.write(jsonEncode({'jsonrpc': '2.0', 'id': 1, 'method': 'ping'}));
    final none = await request.close();
    await none.drain<void>();
    expect(none.statusCode, HttpStatus.unauthorized);

    final wrong = await post({'jsonrpc': '2.0', 'id': 1, 'method': 'ping'}, token: 'not-the-token');
    expect(wrong.status, HttpStatus.unauthorized);
  });

  test('a browser (any Origin header) gets 403, even with the token', () async {
    final reply = await post({'jsonrpc': '2.0', 'id': 1, 'method': 'ping'}, headers: {'origin': 'http://evil.example'});
    expect(reply.status, HttpStatus.forbidden);
  });

  test('GET is 405: there is no event stream', () async {
    final request = await client.get('127.0.0.1', McpServer.port, McpServer.path);
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${McpServer.token}');
    final response = await request.close();
    await response.drain<void>();
    expect(response.statusCode, HttpStatus.methodNotAllowed);
  });

  test('the token is kept across restarts until renewed (fixed token)', () async {
    final first = McpServer.token!;
    expect(SettingsService.instance.read(SettingsService.mcpToken), first);
    await DevLogFile.setSwitch(false);
    await McpServer.settled;
    await DevLogFile.setSwitch(true);
    await McpServer.settled;
    expect(McpServer.token, first, reason: 'a restart keeps the token');
    expect(logsFile('mcp-token').readAsStringSync(), first);
    final renewed = await McpServer.renewToken();
    expect(renewed, isNot(first));
    expect(McpServer.token, renewed);
    expect(logsFile('mcp-token').readAsStringSync(), renewed);
    expect((await post({'jsonrpc': '2.0', 'id': 1, 'method': 'ping'}, token: first)).status, HttpStatus.unauthorized);
  });
}
