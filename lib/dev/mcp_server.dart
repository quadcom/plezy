import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;

import '../utils/app_logger.dart';
import '../utils/dev_log_file.dart';
import 'dev_actions.dart';
import 'dev_channel.dart';
import '../services/settings_service.dart';

/// Plezy as an MCP server (local/plans/plezy-mcp.md, PLAN_SHA_113), so Claude
/// can run the developer actions as tools instead of guessing with key presses.
///
/// Like the [DevChannel], it only runs while developer mode is on. The tools
/// are the same [DevActions.all] list, run through [DevActions.run], plus every
/// channel command as `channel_<cmd>`, run through [DevChannel.handleCommand],
/// so nothing the channel can do is missing here, and a change shows the same
/// "Claude changed: ..." note on screen.
///
/// Unlike the channel it listens on every network address, because Claude on
/// another computer (the desk PC) drives a TV or theater PC over the LAN. So
/// every request needs the bearer token made when it starts (in
/// `logs/mcp-token`, readable only on this device), and anything a browser
/// sends (it always adds an `Origin` header) is refused, so a web page can't
/// reach it.
///
/// Transport: MCP "Streamable HTTP", the smallest form of it. `POST /mcp` with
/// one JSON-RPC 2.0 message (or a batch) gets one JSON reply; there is no
/// event stream, so `GET /mcp` is 405.
class McpServer {
  McpServer._();

  static const preferredPort = 47812;
  static const path = '/mcp';
  static const protocolVersion = '2025-06-18';

  /// Older versions whose tool calls look the same, for clients that ask for one.
  static const _supportedVersions = {protocolVersion, '2025-03-26', '2024-11-05'};

  /// Tool arguments are small; this only stops a runaway request filling memory.
  static const _maxBodyBytes = 1024 * 1024;

  static HttpServer? _server;
  static String? _token;
  static bool _configured = false;
  static Future<void> _syncTail = Future<void>.value();
  static String? _version;

  /// Called once at start, after [DevChannel.configure] (which wires the
  /// actions to the app). The server then follows developer mode.
  static void configure() {
    if (_configured) return;
    _configured = true;
    DevLogFile.enabledListenable.addListener(_sync);
    _sync();
  }

  /// The port it listens on, or 0 while it is closed.
  static int get port => _server?.port ?? 0;

  /// The current bearer token, for tests on this device.
  @visibleForTesting
  static String? get token => _token;

  /// Finishes once every queued start or stop is done, for tests.
  @visibleForTesting
  static Future<void> get settled => _syncTail;

  /// Opens or closes the server to match developer mode. Calls queue, so a
  /// quick on-off-on can't leave two listeners.
  static void _sync() {
    _syncTail = _syncTail.then((_) async {
      try {
        if (DevLogFile.enabled && _server == null) {
          await _open();
        } else if (!DevLogFile.enabled && _server != null) {
          await _shutdown();
        }
      } catch (e) {
        appLogger.w('MCP server: could not follow developer mode', error: e);
      }
    });
  }

  static Future<void> _open() async {
    HttpServer server;
    try {
      server = await HttpServer.bind(InternetAddress.anyIPv4, preferredPort);
    } catch (_) {
      server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    }
    _server = server;
    _token = await _storedToken();
    server.listen(
      (request) => unawaited(_serve(request)),
      onError: (Object e) => appLogger.w('MCP server: listener error', error: e),
    );
    // Written after listening, so whoever reads the files can connect at once.
    try {
      final dir = await DevChannel.logsDir();
      await File(p.join(dir.path, 'mcp-token')).writeAsString(_token!);
      await File(p.join(dir.path, 'mcp.port')).writeAsString('${server.port}');
    } catch (e) {
      appLogger.w('MCP server: token or port file not written', error: e);
    }
    appLogger.i('MCP server: listening on 0.0.0.0:${server.port}$path');
  }

  static Future<void> _shutdown() async {
    final server = _server;
    _server = null;
    _token = null;
    await server?.close(force: true);
    try {
      final dir = await DevChannel.logsDir();
      for (final name in ['mcp-token', 'mcp.port']) {
        final file = File(p.join(dir.path, name));
        if (await file.exists()) await file.delete();
      }
    } catch (_) {}
    appLogger.i('MCP server: closed');
  }

  /// The kept token, made on first use (PLAN_SHA_113 amendment: Adrian asked for a
  /// fixed one so Claude Code's registration doesn't go stale).
  static Future<String> _storedToken() async {
    final settings = await SettingsService.getInstance();
    final kept = settings.read(SettingsService.mcpToken);
    if (kept.length >= 32) return kept;
    final token = _newToken();
    await settings.write(SettingsService.mcpToken, token);
    return token;
  }

  /// Replaces the kept token (Developer tools > New token); a running server
  /// switches to it at once and rewrites logs/mcp-token. Returns the new token.
  static Future<String> renewToken() async {
    final token = _newToken();
    final settings = await SettingsService.getInstance();
    await settings.write(SettingsService.mcpToken, token);
    if (_server != null) {
      _token = token;
      try {
        final dir = await DevChannel.logsDir();
        await File(p.join(dir.path, 'mcp-token')).writeAsString(token);
      } catch (e) {
        appLogger.w('MCP server: token file not written', error: e);
      }
    }
    appLogger.i('MCP server: token renewed');
    return token;
  }

  /// 32 random bytes, base64url without padding (safe in a header and a file).
  static String _newToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  // ------------------------------------------------------------------ http

  static Future<void> _serve(HttpRequest request) async {
    final response = request.response;
    try {
      // Checked before the token, so a web page learns nothing, not even
      // whether a guessed token was right.
      if (request.headers.value('origin') != null) {
        return await _plain(response, HttpStatus.forbidden, 'Browsers may not use this server.');
      }
      if (!_authorized(request.headers.value(HttpHeaders.authorizationHeader))) {
        response.headers.set(HttpHeaders.wwwAuthenticateHeader, 'Bearer');
        return await _plain(response, HttpStatus.unauthorized, 'Send Authorization: Bearer <logs/mcp-token>.');
      }
      if (request.uri.path != path) {
        return await _plain(response, HttpStatus.notFound, 'The MCP endpoint is $path.');
      }
      if (request.method != 'POST') {
        response.headers.set(HttpHeaders.allowHeader, 'POST');
        return await _plain(response, HttpStatus.methodNotAllowed, 'POST JSON-RPC messages; there is no stream.');
      }
      final body = await _readBody(request);
      if (body == null) {
        return await _plain(response, HttpStatus.requestEntityTooLarge, 'The request is too large.');
      }
      final reply = await handle(body);
      if (reply == null) {
        response.statusCode = HttpStatus.accepted;
        return await response.close();
      }
      response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(reply);
      await response.close();
    } catch (e) {
      appLogger.w('MCP server: request failed', error: e);
      try {
        await _plain(response, HttpStatus.internalServerError, 'Request failed.');
      } catch (_) {}
    }
  }

  /// Compares in constant time, so the reply time doesn't hint at the token.
  static bool _authorized(String? header) {
    final token = _token;
    if (token == null || header == null || !header.startsWith('Bearer ')) return false;
    final given = utf8.encode(header.substring(7).trim());
    final want = utf8.encode(token);
    if (given.length != want.length) return false;
    var diff = 0;
    for (var i = 0; i < want.length; i++) {
      diff |= given[i] ^ want[i];
    }
    return diff == 0;
  }

  static Future<String?> _readBody(HttpRequest request) async {
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in request) {
      bytes.add(chunk);
      if (bytes.length > _maxBodyBytes) return null;
    }
    return utf8.decode(bytes.takeBytes(), allowMalformed: true);
  }

  static Future<void> _plain(HttpResponse response, int status, String text) async {
    response
      ..statusCode = status
      ..headers.contentType = ContentType.text
      ..write(text);
    await response.close();
  }

  // -------------------------------------------------------------- json-rpc

  /// Answers one POST body: the JSON to send back, or null when it held only
  /// notifications (HTTP 202, empty body).
  @visibleForTesting
  static Future<String?> handle(String body) async {
    Object? message;
    try {
      message = jsonDecode(body);
    } catch (_) {
      return _encode(_error(null, -32700, 'Parse error: the body is not JSON.'));
    }
    if (message is List) {
      if (message.isEmpty) return _encode(_error(null, -32600, 'Invalid request: empty batch.'));
      final replies = <Map<String, Object?>>[];
      for (final m in message) {
        final reply = await _message(m);
        if (reply != null) replies.add(reply);
      }
      return replies.isEmpty ? null : _encode(replies);
    }
    final reply = await _message(message);
    return reply == null ? null : _encode(reply);
  }

  static Future<Map<String, Object?>?> _message(Object? m) async {
    if (m is! Map) return _error(null, -32600, 'Invalid request: send a JSON-RPC object.');
    final id = m['id'];
    final isRequest = m.containsKey('id');
    final method = m['method'];
    if (method is! String) {
      // A reply from the client (we never ask it anything) needs no answer.
      if (!isRequest || m.containsKey('result') || m.containsKey('error')) return null;
      return _error(id, -32600, 'Invalid request: no method.');
    }
    final params = m['params'] is Map ? Map<String, dynamic>.from(m['params'] as Map) : <String, dynamic>{};
    if (!isRequest) {
      // notifications/initialized, notifications/cancelled, ...: nothing to say back.
      return null;
    }
    try {
      final result = await _call(method, params);
      return {'jsonrpc': '2.0', 'id': id, 'result': result};
    } on _RpcError catch (e) {
      return _error(id, e.code, e.message);
    } catch (e) {
      return _error(id, -32603, 'Internal error: ${_describe(e)}');
    }
  }

  static Future<Object?> _call(String method, Map<String, dynamic> params) async {
    switch (method) {
      case 'initialize':
        final asked = params['protocolVersion'];
        return {
          'protocolVersion': asked is String && _supportedVersions.contains(asked) ? asked : protocolVersion,
          'capabilities': {
            'tools': {'listChanged': false},
          },
          'serverInfo': {'name': 'plezy', 'version': await _appVersion()},
          'instructions': instructions,
        };
      case 'ping':
        return <String, Object?>{};
      case 'tools/list':
        return {
          'tools': [for (final tool in _tools().values) tool.toJson()],
        };
      case 'tools/call':
        final name = params['name'];
        final tool = name is String ? _tools()[name] : null;
        if (tool == null) throw _RpcError(-32602, 'Unknown tool "$name". Ask tools/list for the names.');
        final arguments = params['arguments'];
        if (arguments != null && arguments is! Map) throw const _RpcError(-32602, 'arguments must be an object.');
        try {
          final result = await tool.run(Map<String, dynamic>.from((arguments as Map?) ?? const {}));
          return {
            'content': [
              {'type': 'text', 'text': jsonEncode(result, toEncodable: (o) => '$o')},
            ],
          };
        } catch (e) {
          // A failed action is a tool result, not a protocol error, so Claude
          // sees why and can try again.
          return {
            'content': [
              {'type': 'text', 'text': _describe(e)},
            ],
            'isError': true,
          };
        }
    }
    throw _RpcError(-32601, 'Method not found: $method.');
  }

  static Map<String, Object?> _error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  static String _encode(Object reply) => jsonEncode(reply);

  /// The message without Dart's "Bad state:" style prefixes.
  static String _describe(Object e) => switch (e) {
    StateError(:final message) => message,
    ArgumentError(:final message) => '$message',
    FormatException(:final message) => message,
    _ => '$e',
  };

  static Future<String> _appVersion() async {
    if (_version != null) return _version!;
    try {
      final info = await PackageInfo.fromPlatform();
      return _version = '${info.version}+${info.buildNumber}';
    } catch (_) {
      // The Windows version resource can fail to read; the name still says enough.
      return 'unknown';
    }
  }

  // ----------------------------------------------------------------- tools

  /// Sent with `initialize`: how a client should go about using the tools.
  static const instructions =
      'These tools drive the running Plezy app (a media player) while its developer mode is on. Look before '
      'you act: ui_screen says which pages are open and what has focus, ui_read returns the text on screen '
      'with positions, and app_status and player_status give the app and playback state. Prefer the direct '
      'actions (nav_open, nav_home, nav_settings, nav_back, media_search, player_play, player_seek and the '
      'rest) over ui_key presses, which can overshoot a menu; use ui_key only when no direct action does the '
      'job, and read the screen again after it. Tools whose readOnlyHint is false change the app and show a '
      '"Claude changed: ..." note on its screen. The channel_* tools are the developer channel\'s own '
      'commands: live mpv player properties and this device\'s settings (channel_mpv_set and '
      'channel_settings_set, all undone by channel_revert or when developer mode goes off), playback timing '
      'events and hitch marks, and the agent control commands.';

  /// MCP tool names allow only letters, digits, `_` and `-`, so `ui.key`
  /// becomes `ui_key`.
  static String toolName(String actionName) => actionName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

  /// Tool name to tool: every developer action, then every dev channel
  /// command as `channel_<cmd>`. Read fresh each time so new actions show at
  /// once. If two ever map to one name, the first keeps it.
  static Map<String, _Tool> _tools() {
    final tools = <String, _Tool>{};
    for (final action in DevActions.all) {
      tools.putIfAbsent(toolName(action.name), () => _actionTool(action));
    }
    for (final command in _channelCommands) {
      tools.putIfAbsent('channel_${toolName(command.cmd)}', () => _channelTool(command));
    }
    return tools;
  }

  /// The dev channel's commands that have no tool yet, for a test that keeps
  /// the two lists in step.
  @visibleForTesting
  static List<String> get channelCommandsWithoutTool {
    final covered = {for (final c in _channelCommands) c.cmd};
    return [
      for (final cmd in DevChannel.commands)
        if (!covered.contains(cmd)) cmd,
    ];
  }

  static _Tool _actionTool(DevAction action) => _Tool(
    name: toolName(action.name),
    title: action.name,
    description: action.description,
    inputSchema: inputSchema(action),
    readOnly: !action.changes,
    // DevActions.run shows the on-screen note for changing actions.
    run: (args) => DevActions.run(action.name, args),
  );

  static _Tool _channelTool(_ChannelCommand command) => _Tool(
    name: 'channel_${toolName(command.cmd)}',
    title: 'dev channel ${command.cmd}',
    description: command.description,
    inputSchema: {
      'type': 'object',
      'properties': command.properties,
      'required': command.required,
      'additionalProperties': false,
    },
    readOnly: !command.changes,
    run: (args) async {
      for (final key in args.keys) {
        if (!command.properties.containsKey(key)) throw ArgumentError('${command.cmd} has no input "$key".');
      }
      for (final key in command.required) {
        if (args[key] == null) throw ArgumentError('${command.cmd} needs "$key".');
      }
      command.check?.call(args);
      final result = await DevChannel.handleCommand({...args, 'cmd': command.cmd});
      // mpv.set, settings.set, revert and actions.run already show their own note.
      final note = command.note?.call(args);
      if (note != null) DevChannel.announce(note);
      return result;
    },
  );

  /// The JSON Schema for an action's inputs.
  @visibleForTesting
  static Map<String, Object?> inputSchema(DevAction action) => {
    'type': 'object',
    'properties': {
      for (final input in action.inputs)
        input.name: {
          'type': switch (input.type) {
            'int' => 'integer',
            'number' => 'number',
            'bool' => 'boolean',
            _ => 'string',
          },
          'description': input.description,
          if (input.type == 'choice' && input.choices != null) 'enum': input.choices,
        },
    },
    'required': [
      for (final input in action.inputs)
        if (input.required) input.name,
    ],
  };

  /// The agent control service's commands that only read; any other one
  /// (settings.set, playback.start, ...) gets an on-screen note.
  static const _agentReads = {
    'app.status',
    'settings.list',
    'settings.get',
    'media.servers',
    'media.search',
    'media.get',
    'media.children',
    'playback.status',
  };

  /// Every dev channel command (DevChannel._handle), with its arguments as
  /// that code reads them.
  static final List<_ChannelCommand> _channelCommands = [
    const _ChannelCommand('ping', 'Checks the developer channel answers; returns "pong".'),
    const _ChannelCommand(
      'status',
      'Developer channel state: its port, whether a video plays, whether the switch file turned developer mode '
          'on, the timing sample interval, the mpv pipe, the changes made so far and the last timing sample.',
    ),
    const _ChannelCommand(
      'events',
      'The latest playback timing events (dropped or late frames, stalls, sync jumps, buffer dips, marks), '
          'oldest first.',
      properties: {
        'count': {'type': 'integer', 'description': 'How many of the latest events (default 50).'},
      },
    ),
    const _ChannelCommand(
      'mark',
      'Marks a playback hitch in the timing and developer logs, with the last 5 seconds of samples (like the H '
          'key in the player). Shows "Hitch marked" during a video.',
      properties: {
        'why': {'type': 'string', 'description': 'What was seen (default "dev channel").'},
      },
      changes: true,
    ),
    _ChannelCommand(
      'timing.interval',
      'Sets how often the timing recorder samples the player, in milliseconds (50 to 5000; starts at 200).',
      properties: const {
        'ms': {'type': 'integer', 'description': 'Milliseconds between samples.'},
      },
      required: const ['ms'],
      changes: true,
      note: (args) => 'timing samples every ${args['ms']} ms',
    ),
    _ChannelCommand(
      'mpv.get',
      'Reads mpv player properties while a video plays (any mpv property name, such as video-params, '
          'hwdec-current or audio-device). Give name or names.',
      properties: const {
        'name': {'type': 'string', 'description': 'One property name.'},
        'names': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Several property names.',
        },
      },
      check: (args) {
        final names = args['names'];
        if (names != null && (names is! List || names.any((n) => n is! String))) {
          throw ArgumentError('names must be a list of property names.');
        }
        if (names == null && args['name'] is! String) throw ArgumentError('mpv.get needs "name" or "names".');
      },
    ),
    const _ChannelCommand(
      'mpv.set',
      'Sets an mpv player property while a video plays and shows it on screen. Undone by channel_revert or when '
          'developer mode goes off.',
      properties: {
        'name': {'type': 'string', 'description': 'The mpv property name.'},
        'value': {
          'type': ['string', 'number', 'boolean'],
          'description': 'The new value (sent to mpv as text).',
        },
      },
      required: ['name', 'value'],
      changes: true,
    ),
    const _ChannelCommand(
      'settings.list',
      "This device's editable app settings and their values (ones that reach outside the device are left out).",
    ),
    const _ChannelCommand(
      'settings.get',
      "One of this device's app settings, by key (see channel_settings_list).",
      properties: {
        'key': {'type': 'string', 'description': 'The setting key.'},
      },
      required: ['key'],
    ),
    const _ChannelCommand(
      'settings.set',
      "Changes one of this device's app settings live, with its effect applied, and shows it on screen. Undone "
          'by channel_revert or when developer mode goes off.',
      properties: {
        'key': {'type': 'string', 'description': 'The setting key.'},
        'value': {'description': 'The new value, in the type channel_settings_get shows.'},
      },
      required: ['key', 'value'],
      changes: true,
    ),
    const _ChannelCommand(
      'revert',
      'Undoes every change made with channel_mpv_set and channel_settings_set (or the Developer tools page), '
          'newest first; returns what was undone.',
      changes: true,
    ),
    const _ChannelCommand(
      'actions.list',
      'Every developer action with its group and inputs. Each one is also a tool here (its name with _ for .).',
    ),
    const _ChannelCommand(
      'actions.run',
      'Runs a developer action by its dotted name. Calling the action\'s own tool does the same with a schema.',
      properties: {
        'name': {'type': 'string', 'description': 'The action name, such as ui.key.'},
        'args': {'type': 'object', 'additionalProperties': true, 'description': "The action's inputs."},
      },
      required: ['name'],
      changes: true,
    ),
    _ChannelCommand(
      'agent',
      'Runs a command of the app\'s built-in agent control service: reads app.status, settings.list, '
          'settings.get, media.servers, media.search, media.get, media.children, playback.status; changes '
          'settings.set, settings.reset, settings.apply, playback.start, playback.stop. Setting changes are '
          "limited to this device's own settings (scope app).",
      properties: const {
        'command': {'type': 'string', 'description': 'The agent command, such as media.search.'},
        'arguments': {'type': 'object', 'additionalProperties': true, 'description': "The command's arguments."},
      },
      required: const ['command'],
      changes: true,
      note: (args) => _agentReads.contains(args['command']) ? null : 'ran agent ${args['command']}',
    ),
  ];
}

/// One MCP tool: a developer action or a dev channel command.
class _Tool {
  const _Tool({
    required this.name,
    required this.title,
    required this.description,
    required this.inputSchema,
    required this.readOnly,
    required this.run,
  });

  final String name;
  final String title;
  final String description;
  final Map<String, Object?> inputSchema;
  final bool readOnly;
  final Future<Object?> Function(Map<String, dynamic> args) run;

  Map<String, Object?> toJson() => {
    'name': name,
    'title': title,
    'description': description,
    'inputSchema': inputSchema,
    'annotations': {'readOnlyHint': readOnly},
  };
}

/// A dev channel command offered as a tool. [note] says what to show on
/// screen after it ran, for changes the channel itself doesn't show.
class _ChannelCommand {
  const _ChannelCommand(
    this.cmd,
    this.description, {
    this.properties = const {},
    this.required = const [],
    this.changes = false,
    this.check,
    this.note,
  });

  final String cmd;
  final String description;
  final Map<String, Object?> properties;
  final List<String> required;
  final bool changes;
  final void Function(Map<String, dynamic> args)? check;
  final String? Function(Map<String, dynamic> args)? note;
}

class _RpcError implements Exception {
  const _RpcError(this.code, this.message);

  final int code;
  final String message;
}
