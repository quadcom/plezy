import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:universal_gamepad/universal_gamepad.dart';

import '../media/ids.dart';
import '../mpv/mpv.dart';
import '../navigation/navigation_tabs.dart';
import '../navigation/profile_navigation_scope.dart';
import '../navigation/settings_shortcut.dart';
import '../providers/companion_remote_provider.dart';
import '../providers/multi_server_provider.dart';
import '../screens/calibration/calibration_screen.dart';
import '../screens/settings/about_screen.dart';
import '../screens/settings/appearance_settings_screen.dart';
import '../screens/settings/dev_tools_screen.dart';
import '../screens/settings/external_player_screen.dart';
import '../screens/settings/general_settings_screen.dart';
import '../screens/settings/home_sections_screen.dart';
import '../screens/settings/keyboard_shortcuts_screen.dart';
import '../screens/settings/licenses_screen.dart';
import '../screens/settings/logs_screen.dart';
import '../screens/settings/mpv_config_screen.dart';
import '../screens/settings/playback_settings_screen.dart';
import '../screens/settings/receiver_volume_settings_screen.dart';
import '../screens/settings/remote_voice_settings_screen.dart';
import '../screens/settings/services_settings_screen.dart';
import '../screens/settings/subtitle_styling_screen.dart';
import '../services/agent_control_service.dart';
import '../services/calibration/calibration_clear.dart';
import '../services/calibration/calibration_math.dart';
import '../services/calibration/calibration_patches.dart';
import '../services/image_cache_service.dart';
import '../services/keyboard_shortcuts_service.dart';
import '../services/settings_mutation_service.dart';
import '../services/settings_service.dart';
import '../services/update_service.dart';
import '../utils/app_logger.dart' show MemoryLogOutput;
import '../utils/dev_log_file.dart';
import '../utils/key_event_simulator.dart' as key_sim;
import '../utils/media_navigation_helper.dart';
import 'agent_bridges.dart';
import 'dev_calibration.dart';
import 'server_write_guard.dart';
import 'startup_timeline.dart';

/// An on-screen accessibility node found by its text (ui.tap, ui.focus).
typedef _TextMatch = ({SemanticsNode node, SemanticsOwner owner, Rect rect, String text});

/// One input of a [DevAction].
class DevActionInput {
  const DevActionInput(this.name, this.type, this.description, {this.required = false, this.choices});

  final String name;

  /// `string`, `int`, `number`, `bool` or `choice`.
  final String type;
  final String description;
  final bool required;
  final List<String>? choices;

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type,
    'description': description,
    'required': required,
    'choices': ?choices,
  };
}

/// Something a developer, or an agent through the dev channel, can do to the
/// running app (local/plans/dev-tools.md). The Developer tools page and the
/// channel's `actions.list` / `actions.run` both come from [DevActions.all].
class DevAction {
  const DevAction({
    required this.name,
    required this.group,
    required this.description,
    this.inputs = const [],
    this.changes = false,
    required this.run,
  });

  final String name;

  /// `look`, `navigate`, `player` or `app`.
  final String group;
  final String description;
  final List<DevActionInput> inputs;

  /// Whether it changes anything (shown on screen when run).
  final bool changes;
  final Future<Object?> Function(Map<String, dynamic> args) run;

  Map<String, dynamic> toJson() => {
    'name': name,
    'group': group,
    'description': description,
    'changes': changes,
    'inputs': [for (final i in inputs) i.toJson()],
  };
}

class DevActions {
  DevActions._();

  static const groups = ['look', 'navigate', 'player', 'app'];

  static BuildContext? Function() _rootContext = () => null;
  static void Function(String text) _announce = (_) {};
  static int _requestSeq = 0;

  /// Wired by the dev channel. [rootContext] is a context under the root
  /// navigator; [announce] shows a change on screen and logs it.
  static void configure({required BuildContext? Function() rootContext, required void Function(String text) announce}) {
    _rootContext = rootContext;
    _announce = announce;
  }

  static DevAction? byName(String name) {
    for (final action in all) {
      if (action.name == name) return action;
    }
    return null;
  }

  /// Checks [args] against the action's inputs, then runs it.
  /// [fromPage] is a person pressing the button on the Developer tools page,
  /// who needs no on-screen note; the dev channel's runs are always shown.
  static Future<Object?> run(String name, Map<String, dynamic> args, {bool fromPage = false}) async {
    if (!DevLogFile.enabled) throw StateError('Developer mode is off.');
    final action = byName(name);
    if (action == null) throw StateError('Unknown action "$name". Ask actions.list for the names.');
    final clean = validate(action, args);
    if (action.changes && !fromPage) _announce('ran ${action.name}${clean.isEmpty ? '' : ' ${jsonEncode(clean)}'}');
    return action.run(clean);
  }

  /// Returns the arguments with numbers and booleans in their declared types.
  @visibleForTesting
  static Map<String, dynamic> validate(DevAction action, Map<String, dynamic> args) {
    final known = {for (final i in action.inputs) i.name: i};
    for (final key in args.keys) {
      if (!known.containsKey(key)) throw ArgumentError('${action.name} has no input "$key".');
    }
    final out = <String, dynamic>{};
    for (final input in action.inputs) {
      final raw = args[input.name];
      if (raw == null) {
        if (input.required) throw ArgumentError('${action.name} needs "${input.name}".');
        continue;
      }
      out[input.name] = switch (input.type) {
        'int' =>
          raw is num
              ? raw.toInt()
              : int.tryParse('$raw') ?? (throw ArgumentError('${input.name} must be a whole number.')),
        'number' =>
          raw is num
              ? raw.toDouble()
              : double.tryParse('$raw') ?? (throw ArgumentError('${input.name} must be a number.')),
        'bool' =>
          raw is bool
              ? raw
              : switch ('$raw'.toLowerCase()) {
                  'true' || 'yes' || '1' || 'on' => true,
                  'false' || 'no' || '0' || 'off' => false,
                  _ => throw ArgumentError('${input.name} must be true or false.'),
                },
        'choice' =>
          (input.choices ?? const []).contains('$raw')
              ? '$raw'
              : throw ArgumentError('${input.name} must be one of ${input.choices?.join(', ')}.'),
        _ => '$raw',
      };
    }
    return out;
  }

  // ------------------------------------------------------------------ list

  static final List<DevAction> all = [
    // look
    DevAction(
      name: 'app.status',
      group: 'look',
      description: 'App version, platform, developer mode, servers, whether a video plays, blocked server writes.',
      run: (_) => appStatus(),
    ),
    DevAction(
      name: 'ui.screen',
      group: 'look',
      description: 'Which pages are open (oldest first) and which item has focus.',
      run: (_) async => screenInfo(),
    ),
    DevAction(
      name: 'ui.read',
      group: 'look',
      description: 'The text on screen with positions (logical pixels), read from the accessibility tree.',
      inputs: const [DevActionInput('max', 'int', 'Most nodes to return (default 400).')],
      run: (args) => readScreen(max: (args['max'] as int?) ?? 400),
    ),
    DevAction(
      name: 'ui.screenshot',
      group: 'look',
      description: 'Saves a PNG of the app window in the logs folder and returns its path. Video may show black.',
      inputs: const [DevActionInput('scale', 'number', 'Size against the screen (default 1, max 2).')],
      run: (args) => screenshot(scale: (args['scale'] as double?) ?? 1),
    ),
    DevAction(
      name: 'startup.timeline',
      group: 'look',
      description: 'How long each start-up step took in this run.',
      run: (_) async => StartupTimeline.toJson(),
    ),
    DevAction(
      name: 'log.tail',
      group: 'look',
      description: 'The newest app log lines.',
      inputs: const [
        DevActionInput('count', 'int', 'How many lines (default 100, max 1000).'),
        DevActionInput('contains', 'string', 'Only lines containing this text.'),
      ],
      run: (args) async => logTail(count: (args['count'] as int?) ?? 100, contains: args['contains'] as String?),
    ),
    DevAction(
      name: 'server.blocked_writes',
      group: 'look',
      description: 'Server writes held back by the switch file (newest last).',
      run: (_) async => ServerWriteGuard.recentBlocked(),
    ),
    DevAction(
      name: 'media.servers',
      group: 'look',
      description: 'The servers this profile uses, with their ids.',
      run: (_) => agent('media.servers', const {}),
    ),
    DevAction(
      name: 'media.search',
      group: 'look',
      description: 'Search a server for items; returns ids for nav.open and player.play.',
      inputs: const [
        DevActionInput('query', 'string', 'What to search for.', required: true),
        DevActionInput('serverId', 'string', 'Server id (default: the first server).'),
        DevActionInput('type', 'string', 'Only this kind, such as movie, show, episode.'),
        DevActionInput('limit', 'int', 'Most results (default 20).'),
      ],
      run: (args) async => agent('media.search', {
        ...args,
        'serverId': await _serverId(args['serverId'] as String?),
        'limit': args['limit'] ?? 20,
      }),
    ),
    DevAction(
      name: 'media.get',
      group: 'look',
      description: 'One item\'s details by id.',
      inputs: const [
        DevActionInput('itemId', 'string', 'Item id.', required: true),
        DevActionInput('serverId', 'string', 'Server id (default: the first server).'),
      ],
      run: (args) async => agent('media.get', {...args, 'serverId': await _serverId(args['serverId'] as String?)}),
    ),
    DevAction(
      name: 'media.children',
      group: 'look',
      description: 'The seasons, episodes or tracks inside an item.',
      inputs: const [
        DevActionInput('itemId', 'string', 'Parent item id.', required: true),
        DevActionInput('serverId', 'string', 'Server id (default: the first server).'),
        DevActionInput('limit', 'int', 'Most results (default 50).'),
      ],
      run: (args) async => agent('media.children', {
        ...args,
        'serverId': await _serverId(args['serverId'] as String?),
        'limit': args['limit'] ?? 50,
      }),
    ),
    DevAction(
      name: 'devices.gamepads',
      group: 'look',
      description: 'Game controllers the gamepad library sees.',
      run: (_) async => (await Gamepad.instance.listGamepads()).map((g) => {'id': g.id, 'name': g.name}).toList(),
    ),
    DevAction(
      name: 'companion.pairing_code',
      group: 'look',
      description:
          'The code shown while a remote\'s pairing request (Home Assistant) is open on screen, or null when none is.',
      run: (_) async => pairingCode(),
    ),
    DevAction(
      name: 'companion.pair_status',
      group: 'look',
      description: 'Paired remotes (Home Assistant), whether the remote server runs, and any pairing request open now.',
      run: (_) async => pairStatus(),
    ),

    // navigate
    DevAction(
      name: 'ui.key',
      group: 'navigate',
      description: 'Presses a remote or keyboard key on whatever has focus, like a TV remote.',
      changes: true,
      inputs: [
        DevActionInput(
          'key',
          'string',
          'One of ${_namedKeys.keys.join(', ')}, or a single letter or digit.',
          required: true,
        ),
        const DevActionInput('times', 'int', 'How many presses (default 1, max 50).'),
      ],
      run: (args) => pressKey(args['key'] as String, times: (args['times'] as int?) ?? 1),
    ),
    DevAction(
      name: 'nav.back',
      group: 'navigate',
      description: 'Goes back one page (closes the top dialog or page).',
      changes: true,
      run: (_) => back(),
    ),
    DevAction(
      name: 'nav.home',
      group: 'navigate',
      description: 'Closes every page back to the home screen.',
      changes: true,
      run: (_) => home(),
    ),
    DevAction(
      name: 'nav.settings',
      group: 'navigate',
      description: 'Opens Settings, or the Developer tools page.',
      changes: true,
      inputs: const [
        DevActionInput('page', 'choice', 'Which page (default settings).', choices: ['settings', 'dev_tools']),
      ],
      run: (args) => openSettings(devTools: args['page'] == 'dev_tools'),
    ),
    DevAction(
      name: 'nav.open',
      group: 'navigate',
      description: 'Opens an item\'s page (movie, show, season, episode, collection) by id.',
      changes: true,
      inputs: const [
        DevActionInput('itemId', 'string', 'Item id.', required: true),
        DevActionInput('serverId', 'string', 'Server id (default: the first server).'),
      ],
      run: (args) => openItem(args['itemId'] as String, serverId: args['serverId'] as String?),
    ),
    DevAction(
      name: 'settings.open',
      group: 'navigate',
      description:
          'Opens a Settings page directly (controls = the video player controls page). nav.settings still works.',
      changes: true,
      inputs: const [DevActionInput('page', 'choice', 'Which page.', required: true, choices: settingsPageNames)],
      run: (args) => openSettingsPage(args['page'] as String),
    ),
    DevAction(
      name: 'calibration.open',
      group: 'navigate',
      description:
          'Opens the calibration screen (like Settings > Video playback > Calibrate) and returns calibration.status.',
      changes: true,
      inputs: const [
        DevActionInput('skip_checklist', 'bool', 'Go past the "Before you start" checklist to set-up (default on).'),
      ],
      run: (args) => openCalibration(skipChecklist: (args['skip_checklist'] as bool?) ?? true),
    ),
    DevAction(
      name: 'nav.screen',
      group: 'navigate',
      description:
          'Switches the main screen to a section (home = discover). Closes pages and the player over it first.',
      changes: true,
      inputs: [
        DevActionInput('screen', 'choice', 'Which section.', required: true, choices: _screenTabs.keys.toList()),
      ],
      run: (args) => openScreen(args['screen'] as String),
    ),
    DevAction(
      name: 'ui.tap',
      group: 'navigate',
      description:
          'Presses the button, row or link whose on-screen text matches (the text ui.read lists), like a tap. '
          'Whole-line matches win over partial ones; several matches need index.',
      changes: true,
      inputs: const [
        DevActionInput('text', 'string', 'The text or label to find (case and spacing ignored).', required: true),
        DevActionInput('index', 'int', 'Which match when several (0 = first, in screen order).'),
        DevActionInput('exact', 'bool', 'Only whole-line matches (default false).'),
      ],
      run: (args) => actOnText(
        args['text'] as String,
        index: args['index'] as int?,
        exact: (args['exact'] as bool?) ?? false,
        activate: true,
      ),
    ),
    DevAction(
      name: 'ui.focus',
      group: 'navigate',
      description:
          'Moves focus to the item whose on-screen text matches, without pressing it (then ui.key select presses it).',
      changes: true,
      inputs: const [
        DevActionInput('text', 'string', 'The text or label to find (case and spacing ignored).', required: true),
        DevActionInput('index', 'int', 'Which match when several (0 = first, in screen order).'),
        DevActionInput('exact', 'bool', 'Only whole-line matches (default false).'),
      ],
      run: (args) => actOnText(
        args['text'] as String,
        index: args['index'] as int?,
        exact: (args['exact'] as bool?) ?? false,
        activate: false,
      ),
    ),

    // player
    DevAction(
      name: 'player.play',
      group: 'player',
      description: 'Plays an item by id. Nothing is reported to the server while the switch file is on.',
      changes: true,
      inputs: const [
        DevActionInput('itemId', 'string', 'Item id.', required: true),
        DevActionInput('serverId', 'string', 'Server id (default: the first server).'),
        DevActionInput(
          'start',
          'choice',
          'From the start or the saved spot (default resume).',
          choices: ['resume', 'beginning'],
        ),
        DevActionInput('positionSeconds', 'number', 'Start at this many seconds instead.'),
      ],
      run: (args) async => agent('playback.start', {
        'serverId': await _serverId(args['serverId'] as String?),
        'itemId': args['itemId'],
        'start': ?args['start'],
        if (args['positionSeconds'] != null) 'positionMs': ((args['positionSeconds'] as double) * 1000).round(),
      }),
    ),
    DevAction(
      name: 'player.status',
      group: 'player',
      description: 'What is playing, its stage, and the player\'s position, length and pause state.',
      run: (_) => playerStatus(),
    ),
    DevAction(
      name: 'player.pause',
      group: 'player',
      description: 'Pauses the video.',
      changes: true,
      run: (_) async {
        await _requirePlayer().pause();
        return 'paused';
      },
    ),
    DevAction(
      name: 'player.resume',
      group: 'player',
      description: 'Resumes the video.',
      changes: true,
      run: (_) async {
        await _requirePlayer().play();
        return 'playing';
      },
    ),
    DevAction(
      name: 'player.seek',
      group: 'player',
      description: 'Jumps to a time, or by an amount.',
      changes: true,
      inputs: const [
        DevActionInput('seconds', 'number', 'Where to go, in seconds from the start.'),
        DevActionInput('by', 'number', 'Or how far to move, in seconds (negative goes back).'),
      ],
      run: (args) => seek(to: args['seconds'] as double?, by: args['by'] as double?),
    ),
    DevAction(
      name: 'player.stop',
      group: 'player',
      description: 'Stops the video or music and leaves the player.',
      changes: true,
      run: (_) => agent('playback.stop', const {}),
    ),
    DevAction(
      name: 'calibration.measure',
      group: 'player',
      description:
          'Measures patches with the calibration meter through the wizard\'s mpv patch stage and writes every '
          'reading to calibration/raw/*.csv. Never builds or applies a correction.',
      inputs: const [
        DevActionInput(
          'patches',
          'string',
          'Patch ids (grey50,redRamp30), a set (quick, full, verify), or c:R/G/B.',
          required: true,
        ),
        DevActionInput('window', 'number', 'Patch window, % of the screen (default 18; 100 = full screen).'),
        DevActionInput('surround', 'choice', 'constant (the wizard\'s grey) or black.', choices: ['constant', 'black']),
        DevActionInput('lut', 'string', 'A .cube to apply while measuring (a verify run).'),
        DevActionInput('label', 'string', 'Name for the output files.'),
      ],
      changes: true,
      run: (args) async {
        final root = _rootContext();
        final navigator = root != null && root.mounted ? Navigator.maybeOf(root, rootNavigator: true) : null;
        if (navigator == null) throw StateError('No navigator.');
        return DevCalibration.run(
          navigator: navigator,
          patches: args['patches'] as String,
          window: (args['window'] as double?) ?? 18,
          blackSurround: args['surround'] == 'black',
          lutPath: (args['lut'] as String?)?.isEmpty ?? true ? null : args['lut'] as String,
          label: (args['label'] as String?) ?? 'run',
        );
      },
    ),
    DevAction(
      name: 'player.tracks',
      group: 'player',
      description: 'The audio, subtitle and video tracks of the playing video. Switch with mpv.set aid/sid.',
      run: (_) => tracks(),
    ),
    DevAction(
      name: 'calibration.setup',
      group: 'player',
      description: 'Changes the calibration set-up choices given (set-up stage only) and returns them all.',
      changes: true,
      inputs: [
        DevActionInput(
          'primaries',
          'choice',
          'Target colour space.',
          choices: [for (final v in CalibrationPrimaries.values) v.name],
        ),
        DevActionInput('gamma', 'choice', 'Target gamma.', choices: [for (final v in CalibrationGamma.values) v.name]),
        const DevActionInput(
          'surround',
          'choice',
          'Around the patch: black (projectors) or the constant grey.',
          choices: ['black', 'grey'],
        ),
        DevActionInput('patch_set', 'choice', 'Which patches.', choices: [for (final v in PatchSet.offered) v.name]),
        const DevActionInput('greys_only', 'bool', 'Correct greys only.'),
      ],
      run: (args) async => _calibration().agentSetup(
        primaries: args['primaries'] as String?,
        gamma: args['gamma'] as String?,
        blackSurround: args['surround'] == null ? null : args['surround'] == 'black',
        patchSet: args['patch_set'] as String?,
        greysOnly: args['greys_only'] as bool?,
      ),
    ),
    DevAction(
      name: 'calibration.start',
      group: 'player',
      description: 'Starts measuring (set-up stage only). Returns at once; follow it with calibration.status.',
      changes: true,
      run: (_) async {
        final calibration = _calibration()..agentStart();
        await WidgetsBinding.instance.endOfFrame;
        return calibration.agentStatus();
      },
    ),
    DevAction(
      name: 'calibration.status',
      group: 'player',
      description:
          'Where the calibration wizard is: stage, phase, patch n of m, patch name, time left, last reading, error.',
      run: (_) async => _calibration().agentStatus(),
    ),
    DevAction(
      name: 'calibration.result',
      group: 'player',
      description:
          'The result: before/after averages (greys, colours, max), white, black, contrast, checks, correction kind, '
          'LUT and report paths. On a several-mode run, each mode\'s numbers.',
      run: (_) async => _calibration().agentResult(),
    ),
    DevAction(
      name: 'calibration.use',
      group: 'player',
      description: 'Uses the calibration on the result and closes the screen (on the summary: uses all that passed).',
      changes: true,
      run: (_) => _calibration().agentUse(),
    ),
    DevAction(
      name: 'calibration.discard',
      group: 'player',
      description: 'Discards the result (its LUT is deleted) and closes the screen (on the summary: Done).',
      changes: true,
      run: (_) => _calibration().agentDiscard(),
    ),
    DevAction(
      name: 'calibration.save_report',
      group: 'player',
      description: 'Saves the result\'s report (HTML and readings CSV) and returns its path.',
      changes: true,
      run: (_) async => {'path': await _calibration().agentSaveReport()},
    ),
    DevAction(
      name: 'calibration.clear',
      group: 'player',
      description:
          'Deletes saved calibrations and their LUT and report files. Skips the confirmation the screen asks for. '
          'Works with the calibration screen closed too.',
      changes: true,
      inputs: const [
        DevActionInput('mode', 'string', 'Only this picture mode (\'\' = the unnamed one); leave out to clear all.'),
      ],
      run: (args) => clearCalibration(mode: args['mode'] as String?),
    ),

    // app
    DevAction(
      name: 'cache.clear_images',
      group: 'app',
      description: 'Empties the artwork cache (memory and disk); images load again from the server.',
      changes: true,
      run: (_) async {
        PaintingBinding.instance.imageCache
          ..clear()
          ..clearLiveImages();
        await MediaImageCacheManager.instance.emptyCache();
        return 'image cache emptied';
      },
    ),
    DevAction(
      name: 'server.check',
      group: 'app',
      description: 'Checks every server connection again now.',
      changes: true,
      run: (_) async {
        final servers = _rootRead<MultiServerProvider>();
        await servers.checkServerHealth();
        return {'online': servers.serverIds.where((id) => servers.isServerOnline(ServerId(id))).toList()};
      },
    ),
    DevAction(
      name: 'update.check',
      group: 'app',
      description: 'Asks GitHub whether a newer Plezy is out. Never installs anything.',
      run: (_) async => await UpdateService.checkForUpdates() ?? {'update': false},
    ),
    DevAction(
      name: 'gamepad.pause',
      group: 'app',
      description: 'Stops the gamepad library reading devices until gamepad.resume or the window regains focus.',
      changes: true,
      run: (_) async {
        await Gamepad.instance.pause();
        return 'gamepad paused';
      },
    ),
    DevAction(
      name: 'gamepad.resume',
      group: 'app',
      description: 'Starts the gamepad library reading devices again.',
      changes: true,
      run: (_) async {
        await Gamepad.instance.resume();
        return 'gamepad resumed';
      },
    ),
  ];

  // --------------------------------------------------------------- helpers

  static T _rootRead<T>() {
    final context = _profileContext() ?? _rootContext();
    if (context == null || !context.mounted) throw StateError('The app has not finished starting.');
    return context.read<T>();
  }

  static BuildContext? _profileContext() {
    final navigator = profileNavigationRegistry.navigator;
    return navigator?.overlay?.context ?? navigator?.context;
  }

  static Future<String> _serverId(String? given) async {
    if (given != null && given.isNotEmpty) return given;
    final ids = _rootRead<MultiServerProvider>().serverIds;
    if (ids.isEmpty) throw StateError('No server is connected.');
    return ids.first;
  }

  static Player _requirePlayer() {
    final player = playerLookup?.call();
    if (player == null) throw StateError('No video is playing.');
    return player;
  }

  /// The player the video screen handed to the dev channel, if any.
  static Player? Function()? playerLookup;

  /// Wraps the app (in main.dart) so [screenshot] can draw it in any build.
  static final screenshotKey = GlobalKey(debugLabel: 'dev-screenshot');

  // ------------------------------------------------- agent control bridge

  static const _agentMutations = {
    'settings.set',
    'settings.reset',
    'settings.apply',
    'playback.start',
    'playback.stop',
  };

  /// Runs one command of the built-in agent control service
  /// (lib/services/agent_control_service.dart) and returns its result.
  /// Setting changes are limited to this device's own settings (scope app):
  /// developer mode never changes anything stored on the server.
  static Future<Object?> agent(String command, Map<String, dynamic> arguments) async {
    if (command.startsWith('settings.') && command != 'settings.list' && command != 'settings.get') {
      final changes = command == 'settings.apply' ? (arguments['changes'] as List? ?? const []) : [arguments];
      for (final change in changes) {
        final scope = change is Map ? change['scope'] : null;
        if (scope != null && (scope is! Map || scope['type'] != 'app')) {
          throw StateError('Developer mode only changes this device\'s own settings (scope app).');
        }
      }
    }
    final service = AgentControlService.instance;
    String? token;
    if (_agentMutations.contains(command)) {
      final status = await service.executePayload(_payload('app.status', const {}));
      token = (status['result'] as Map?)?['sessionToken'] as String?;
    }
    BuildContext? rebuild;
    final response = await service.executePayload(
      _payload(command, arguments, sessionToken: token),
      onRootRebuild: (context) => rebuild = context.context,
    );
    final context = rebuild;
    if (context != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) SettingsMutationService.rebuild(context);
      });
    }
    if (response['ok'] != true) throw StateError('agent $command failed: ${jsonEncode(response['error'])}');
    return response['result'];
  }

  static String _payload(String command, Map<String, dynamic> arguments, {String? sessionToken}) => jsonEncode({
    'version': AgentControlService.protocolVersion,
    'requestId': 'dev-${++_requestSeq}',
    'command': command,
    'arguments': arguments,
    'sessionToken': ?sessionToken,
  });

  // ----------------------------------------------------------------- look

  static Future<Map<String, dynamic>> appStatus() async {
    final info = await PackageInfo.fromPlatform();
    Map<String, dynamic>? servers;
    try {
      final provider = _rootRead<MultiServerProvider>();
      servers = {
        for (final id in provider.serverIds)
          id: {
            'name': provider.serverManager.serverDisplayName(ServerId(id)),
            'online': provider.isServerOnline(ServerId(id)),
          },
      };
    } catch (_) {}
    return {
      'version': info.version,
      'build': info.buildNumber,
      'platform': Platform.operatingSystem,
      'developerMode': DevLogFile.enabled,
      'developerModeBySwitchFile': DevLogFile.switchedOnByFile,
      'serverWritesBlocked': ServerWriteGuard.active,
      'blockedWriteCount': ServerWriteGuard.blockedCount,
      'videoPlaying': playerLookup?.call() != null,
      'servers': ?servers,
    };
  }

  static Map<String, dynamic> screenInfo() {
    final screens = <String>[];
    void visit(Element element) {
      final name = element.widget.runtimeType.toString();
      if (_isScreenName(name) && (screens.isEmpty || screens.last != name)) screens.add(name);
      element.visitChildElements(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildElements(visit);
    final focus = FocusManager.instance.primaryFocus;
    final focusContext = focus?.context;
    final chain = <String>[];
    focusContext?.visitAncestorElements((element) {
      final name = element.widget.runtimeType.toString();
      if (_isScreenName(name)) chain.add(name);
      return chain.length < 6;
    });
    String? focusText;
    if (focusContext != null) {
      final texts = <String>[];
      void collect(Element element) {
        final widget = element.widget;
        if (widget is Text && (widget.data ?? widget.textSpan?.toPlainText() ?? '').isNotEmpty) {
          texts.add(widget.data ?? widget.textSpan!.toPlainText());
        }
        if (texts.length < 4) element.visitChildElements(collect);
      }

      (focusContext as Element).visitChildElements(collect);
      if (texts.isNotEmpty) focusText = texts.join(' | ');
    }
    return {
      'screens': screens,
      'focus': focus == null
          ? null
          : {
              'label': focus.debugLabel,
              'text': ?focusText,
              'insideScreens': chain,
              if (focus.rect.isFinite) 'rect': _rect(focus.rect),
            },
    };
  }

  static bool _isScreenName(String name) =>
      !name.startsWith('_') &&
      (name.endsWith('Screen') || name.endsWith('Page') || name.endsWith('Dialog') || name.endsWith('Sheet'));

  static Map<String, int> _rect(Rect r) => {
    'x': r.left.round(),
    'y': r.top.round(),
    'w': r.width.round(),
    'h': r.height.round(),
  };

  static Future<Map<String, dynamic>> readScreen({int max = 400}) async {
    final limit = max.clamp(1, 5000);
    final handle = SemanticsBinding.instance.ensureSemantics();
    try {
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
      final nodes = <Map<String, dynamic>>[];
      var truncated = false;
      for (final view in RendererBinding.instance.renderViews) {
        final root = view.owner?.semanticsOwner?.rootSemanticsNode;
        if (root == null) continue;
        final ratio = view.flutterView.devicePixelRatio;
        void walk(SemanticsNode node, Matrix4 parent) {
          if (nodes.length >= limit) {
            truncated = true;
            return;
          }
          final transform = node.transform == null ? parent : (parent.clone()..multiply(node.transform!));
          final data = node.getSemanticsData();
          final flags = data.flagsCollection;
          final text = [data.label, data.value].where((s) => s.isNotEmpty).join(' | ');
          final focused = flags.isFocused == ui.Tristate.isTrue;
          if (!node.isInvisible && !flags.isHidden && (text.isNotEmpty || focused)) {
            final rect = MatrixUtils.transformRect(transform, node.rect);
            nodes.add({
              'text': text,
              if (data.hint.isNotEmpty) 'hint': data.hint,
              'rect': _rect(
                Rect.fromLTRB(rect.left / ratio, rect.top / ratio, rect.right / ratio, rect.bottom / ratio),
              ),
              if (flags.isButton) 'button': true,
              if (flags.isLink) 'link': true,
              if (flags.isHeader) 'header': true,
              if (flags.isTextField) 'textField': true,
              if (focused) 'focused': true,
              if (flags.isSelected == ui.Tristate.isTrue) 'selected': true,
            });
          }
          node.visitChildren((child) {
            walk(child, transform);
            return nodes.length < limit;
          });
        }

        walk(root, Matrix4.identity());
      }
      return {'nodes': nodes, 'truncated': truncated};
    } finally {
      handle.dispose();
    }
  }

  static Future<Map<String, dynamic>> screenshot({double scale = 1}) async {
    final boundary = screenshotKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) throw StateError('Nothing has been drawn yet.');
    final ratio = WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    final image = await boundary.toImage(pixelRatio: ratio * scale.clamp(0.25, 2.0));
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('The picture could not be encoded.');
      final dir = Directory(p.join((await getApplicationSupportDirectory()).path, 'logs', 'screenshots'));
      await dir.create(recursive: true);
      final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final file = File(p.join(dir.path, 'plezy-$stamp.png'));
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      return {'path': file.path, 'width': image.width, 'height': image.height};
    } finally {
      image.dispose();
    }
  }

  static List<String> logTail({int count = 100, String? contains}) {
    final wanted = count.clamp(1, 1000);
    final lines = <String>[];
    for (final entry in MemoryLogOutput.getLogs()) {
      final line = '${entry.timestamp.toIso8601String().substring(11, 23)} ${entry.level.name} ${entry.message}';
      if (contains != null && !line.contains(contains)) continue;
      lines.add(line);
      if (lines.length >= wanted) break;
    }
    return lines.reversed.toList();
  }

  // ------------------------------------------------------------- navigate

  static const Map<String, LogicalKeyboardKey> _namedKeys = {
    'up': LogicalKeyboardKey.arrowUp,
    'down': LogicalKeyboardKey.arrowDown,
    'left': LogicalKeyboardKey.arrowLeft,
    'right': LogicalKeyboardKey.arrowRight,
    'select': LogicalKeyboardKey.select,
    'enter': LogicalKeyboardKey.enter,
    'back': LogicalKeyboardKey.goBack,
    'escape': LogicalKeyboardKey.escape,
    'menu': LogicalKeyboardKey.contextMenu,
    'space': LogicalKeyboardKey.space,
    'tab': LogicalKeyboardKey.tab,
    'pageup': LogicalKeyboardKey.pageUp,
    'pagedown': LogicalKeyboardKey.pageDown,
    'home': LogicalKeyboardKey.home,
    'end': LogicalKeyboardKey.end,
    'playpause': LogicalKeyboardKey.mediaPlayPause,
    'fastforward': LogicalKeyboardKey.mediaFastForward,
    'rewind': LogicalKeyboardKey.mediaRewind,
  };

  @visibleForTesting
  static LogicalKeyboardKey keyFor(String name) {
    final lower = name.toLowerCase().trim();
    final named = _namedKeys[lower];
    if (named != null) return named;
    if (lower.length == 1) {
      final code = lower.codeUnitAt(0);
      final isLetter = code >= 0x61 && code <= 0x7a;
      final isDigit = code >= 0x30 && code <= 0x39;
      if (isLetter || isDigit) return LogicalKeyboardKey(code);
    }
    throw ArgumentError('Unknown key "$name".');
  }

  static Future<Map<String, dynamic>> pressKey(String name, {int times = 1}) async {
    final key = keyFor(name);
    final count = times.clamp(1, 50);
    for (var i = 0; i < count; i++) {
      key_sim.simulateKeyPress(key);
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 60));
    }
    return {'pressed': name, 'times': count, ...screenInfo()};
  }

  static Future<bool> back() async {
    final focusNavigator = FocusManager.instance.primaryFocus?.context == null
        ? null
        : Navigator.maybeOf(FocusManager.instance.primaryFocus!.context!);
    final root = _rootContext();
    final rootNavigator = root != null && root.mounted ? Navigator.maybeOf(root, rootNavigator: true) : null;
    // A dialog or the player sits on the root navigator; pages on the profile one.
    if (rootNavigator != null && rootNavigator.canPop()) return rootNavigator.maybePop();
    if (focusNavigator != null && focusNavigator.canPop()) return focusNavigator.maybePop();
    return profileNavigationRegistry.maybePopProfileRoute();
  }

  static Future<Map<String, dynamic>> home() async {
    final root = _rootContext();
    final rootNavigator = root != null && root.mounted ? Navigator.maybeOf(root, rootNavigator: true) : null;
    rootNavigator?.popUntil((route) => route.isFirst);
    profileNavigationRegistry.navigator?.popUntil((route) => route.isFirst);
    // Let the closing pages finish their exit animation before reporting.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return screenInfo();
  }

  static Future<Map<String, dynamic>> openSettings({required bool devTools}) async {
    final navigator = profileNavigationRegistry.navigator;
    if (navigator == null) throw StateError('No profile is open.');
    unawaited(
      devTools
          ? navigator.push(MaterialPageRoute<void>(builder: (_) => const DevToolsScreen()))
          : navigator.push(buildSettingsRoute()),
    );
    await WidgetsBinding.instance.endOfFrame;
    return screenInfo();
  }

  static Future<Map<String, dynamic>> openItem(String itemId, {String? serverId}) async {
    final server = await _serverId(serverId);
    final client = _rootRead<MultiServerProvider>().getClientForServer(ServerId(server));
    if (client == null) throw StateError('Server $server is not connected.');
    final item = await client.fetchItem(itemId);
    if (item == null) throw StateError('No item $itemId on that server.');
    final context = _profileContext();
    if (context == null || !context.mounted) throw StateError('No profile is open.');
    unawaited(navigateToMediaItem(context, item.copyWith(serverId: server)));
    await WidgetsBinding.instance.endOfFrame;
    return {'opened': item.title, 'kind': item.kind.name};
  }

  // --------------------------------------------------------------- player

  static Future<Map<String, dynamic>> playerStatus() async {
    Object? session;
    try {
      session = await agent('playback.status', const {});
    } catch (e) {
      session = '$e';
    }
    final player = playerLookup?.call();
    Map<String, String?>? props;
    if (player != null) {
      props = {};
      // Not media-title or path: they hold the stream address with its access key.
      for (final name in const ['time-pos', 'duration', 'pause', 'hwdec-current', 'speed']) {
        try {
          props[name] = await player.getProperty(name);
        } catch (_) {
          props[name] = null;
        }
      }
    }
    return {'session': session, 'player': ?props};
  }

  static Future<Map<String, dynamic>> seek({double? to, double? by}) async {
    if ((to == null) == (by == null)) throw ArgumentError('Give either seconds or by.');
    final player = _requirePlayer();
    var target = to;
    if (by != null) {
      final now = double.tryParse(await player.getProperty('time-pos') ?? '') ?? 0;
      target = now + by;
    }
    final seconds = target!.clamp(0, double.infinity);
    await player.seek(Duration(milliseconds: (seconds * 1000).round()));
    return {'seconds': seconds};
  }

  static Future<Object?> tracks() async {
    final player = _requirePlayer();
    final raw = await player.getProperty('track-list');
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return [
        for (final t in list.whereType<Map>())
          {
            'type': t['type'],
            'id': t['id'],
            'title': ?t['title'],
            'lang': ?t['lang'],
            'codec': ?t['codec'],
            'selected': t['selected'] == true,
          },
      ];
    } catch (_) {
      return raw;
    }
  }

  // ---------------------------------------------- direct actions (113 B)

  /// The Settings pages settings.open can open, by short name.
  static const settingsPageNames = [
    'settings',
    'general',
    'appearance',
    'home_sections',
    'playback',
    'subtitles',
    'external_player',
    'mpv_config',
    'services',
    'controls',
    'remote_voice',
    'receiver_volume',
    'logs',
    'about',
    'licenses',
    'dev_tools',
  ];

  static Map<String, Future<Widget> Function()> _defaultSettingsPages() => {
    'general': () async => const GeneralSettingsScreen(),
    'appearance': () async => const AppearanceSettingsScreen(),
    'home_sections': () async => const HomeSectionsScreen(),
    'playback': () async => const PlaybackSettingsScreen(),
    'subtitles': () async => const SubtitleStylingScreen(),
    'external_player': () async => const ExternalPlayerScreen(),
    'mpv_config': () async => const MpvConfigScreen(),
    'services': () async => const ServicesSettingsScreen(),
    'controls': () async => KeyboardShortcutsScreen(keyboardService: await KeyboardShortcutsService.getInstance()),
    'remote_voice': () async => const RemoteVoiceSettingsScreen(),
    'receiver_volume': () async => const ReceiverVolumeSettingsScreen(),
    'logs': () async => const LogsScreen(),
    'about': () async => const AboutScreen(),
    'licenses': () async => const LicensesScreen(),
    'dev_tools': () async => const DevToolsScreen(),
  };

  /// The pages behind settings.open; tests put stand-ins in.
  @visibleForTesting
  static Map<String, Future<Widget> Function()> settingsPages = _defaultSettingsPages();

  /// The calibration screen's route; tests swap in one with a pretend meter.
  @visibleForTesting
  static Route<void> Function() calibrationRoute = CalibrationScreen.route;

  static NavigatorState _pageNavigator() {
    final profile = profileNavigationRegistry.navigator;
    if (profile != null) return profile;
    final root = _rootContext();
    final navigator = root != null && root.mounted ? Navigator.maybeOf(root, rootNavigator: true) : null;
    if (navigator == null) throw StateError('No profile is open.');
    return navigator;
  }

  /// Settings pages are pushed on the profile navigator, as the Settings list
  /// itself pushes them, so Back leaves them the usual way.
  static Future<Map<String, dynamic>> openSettingsPage(String page) async {
    final navigator = _pageNavigator();
    if (page == 'settings') {
      unawaited(navigator.push(buildSettingsRoute()));
    } else {
      final build = settingsPages[page];
      if (build == null) throw ArgumentError('No settings page "$page".');
      final screen = await build();
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => screen)));
    }
    await WidgetsBinding.instance.endOfFrame;
    return {'opened': page, ...screenInfo()};
  }

  static CalibrationAgentControl _calibration() {
    final calibration = CalibrationAgentBridge.current;
    if (calibration == null) throw StateError('The calibration screen is not open; run calibration.open first.');
    return calibration;
  }

  static Future<Map<String, dynamic>> openCalibration({required bool skipChecklist}) async {
    if (CalibrationAgentBridge.current == null) {
      unawaited(_pageNavigator().push(calibrationRoute()));
      // The screen registers itself when it is built, a frame or two later.
      for (var i = 0; i < 120 && CalibrationAgentBridge.current == null; i++) {
        await WidgetsBinding.instance.endOfFrame;
      }
    }
    final calibration = _calibration();
    if (skipChecklist && calibration.agentStage == 'checklist') await calibration.agentSkipChecklist();
    await WidgetsBinding.instance.endOfFrame;
    return calibration.agentStatus();
  }

  static Future<Map<String, dynamic>> clearCalibration({String? mode}) async {
    final settings = SettingsService.instance;
    final deleted = await clearCalibrations(settings, mode: mode);
    CalibrationAgentBridge.current?.agentRefresh();
    return {
      'cleared': mode ?? 'all',
      'deleted_files': deleted,
      'remaining': [for (final c in settings.read(SettingsService.calibrationsByMode).ordered) c.mode],
    };
  }

  static const Map<String, NavigationTabId> _screenTabs = {
    'home': NavigationTabId.discover,
    'discover': NavigationTabId.discover,
    'explore': NavigationTabId.explore,
    'libraries': NavigationTabId.libraries,
    'live_tv': NavigationTabId.liveTv,
    'search': NavigationTabId.search,
    'downloads': NavigationTabId.downloads,
    'settings': NavigationTabId.settings,
  };

  static String _tabName(NavigationTabId tab) => tab == NavigationTabId.liveTv ? 'live_tv' : tab.name;

  static Future<Map<String, dynamic>> openScreen(String name) async {
    final main = MainScreenAgentBridge.current;
    if (main == null) throw StateError('The main screen is not open (no profile chosen yet?).');
    final tab = _screenTabs[name];
    if (tab == null) throw ArgumentError('No section "$name".');
    final shown = [for (final t in main.agentVisibleTabs) _tabName(t)];
    if (!main.agentVisibleTabs.contains(tab)) throw StateError('"$name" is not shown now. Shown: ${shown.join(', ')}.');
    // A page or the player over the main screen would hide the section.
    final root = _rootContext();
    final rootNavigator = root != null && root.mounted ? Navigator.maybeOf(root, rootNavigator: true) : null;
    rootNavigator?.popUntil((route) => route.isFirst);
    profileNavigationRegistry.navigator?.popUntil((route) => route.isFirst);
    main.agentSelectTab(tab);
    await WidgetsBinding.instance.endOfFrame;
    return {'screen': _tabName(main.agentCurrentTab), 'shown': shown, ...screenInfo()};
  }

  static String _normalise(String text) => text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  /// On-screen accessibility nodes whose text matches [text], in screen order.
  /// Whole-line matches win; partial ones count only when there are none.
  static List<_TextMatch> _findText(String text, {required bool exact}) {
    final wanted = _normalise(text);
    if (wanted.isEmpty) throw ArgumentError('text is empty.');
    final whole = <_TextMatch>[];
    final partial = <_TextMatch>[];
    for (final view in RendererBinding.instance.renderViews) {
      final owner = view.owner?.semanticsOwner;
      final root = owner?.rootSemanticsNode;
      if (owner == null || root == null) continue;
      final ratio = view.flutterView.devicePixelRatio;
      void walk(SemanticsNode node, Matrix4 parent) {
        final transform = node.transform == null ? parent : (parent.clone()..multiply(node.transform!));
        final data = node.getSemanticsData();
        if (!node.isInvisible && !data.flagsCollection.isHidden) {
          final lines = [
            ...data.label.split('\n'),
            if (data.value.isNotEmpty) data.value,
            if (data.tooltip.isNotEmpty) data.tooltip,
          ].map(_normalise).where((l) => l.isNotEmpty).toList();
          final all = _normalise([data.label, data.value].where((s) => s.isNotEmpty).join(' '));
          if (lines.isNotEmpty) {
            final r = MatrixUtils.transformRect(transform, node.rect);
            final match = (
              node: node,
              owner: owner,
              rect: Rect.fromLTRB(r.left / ratio, r.top / ratio, r.right / ratio, r.bottom / ratio),
              text: [data.label, data.value].where((s) => s.isNotEmpty).join(' | '),
            );
            if (all == wanted || lines.contains(wanted)) {
              whole.add(match);
            } else if (!exact && (all.contains(wanted) || lines.any((l) => l.contains(wanted)))) {
              partial.add(match);
            }
          }
        }
        node.visitChildren((child) {
          walk(child, transform);
          return true;
        });
      }

      walk(root, Matrix4.identity());
    }
    int byPosition(_TextMatch a, _TextMatch b) {
      final dy = (a.rect.top - b.rect.top).round();
      return dy != 0 ? dy : (a.rect.left - b.rect.left).round();
    }

    return (whole.isNotEmpty ? whole : partial)..sort(byPosition);
  }

  /// ui.tap ([activate]) and ui.focus: finds the item by its text in the
  /// accessibility tree (the one ui.read reads) instead of pressing arrow keys.
  static Future<Map<String, dynamic>> actOnText(
    String text, {
    int? index,
    bool exact = false,
    required bool activate,
  }) async {
    final handle = SemanticsBinding.instance.ensureSemantics();
    try {
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
      final matches = _findText(text, exact: exact);
      if (matches.isEmpty) throw StateError('Nothing on screen reads "$text"; ui.read lists what does.');
      if (index == null && matches.length > 1) {
        final listed = [for (final (i, m) in matches.indexed) '$i: ${m.text} ${_rect(m.rect)}'].join('; ');
        throw StateError('${matches.length} items read "$text" - give index. $listed');
      }
      final i = index ?? 0;
      if (i < 0 || i >= matches.length) throw ArgumentError('index must be 0 to ${matches.length - 1}.');
      final match = matches[i];
      final String did;
      if (activate) {
        // The text may sit on a child of the pressable node: look a few
        // levels up, never further (a whole-screen tap target would be wrong).
        SemanticsNode? target = match.node;
        for (var up = 0; target != null && up < 3; up++) {
          if (target.getSemanticsData().hasAction(SemanticsAction.tap)) break;
          target = target.parent;
        }
        if (target == null || !target.getSemanticsData().hasAction(SemanticsAction.tap)) {
          throw StateError('"${match.text}" can\'t be pressed; ui.focus moves focus to it instead.');
        }
        match.owner.performAction(target.id, SemanticsAction.tap);
        did = 'tapped';
      } else {
        final node = _focusNodeAt(match.rect.center);
        if (node == null) throw StateError('"${match.text}" can\'t take focus.');
        node.requestFocus();
        did = 'focused';
      }
      await WidgetsBinding.instance.endOfFrame;
      return {did: match.text, 'rect': _rect(match.rect), ...screenInfo()};
    } finally {
      handle.dispose();
    }
  }

  /// The smallest focusable item covering [point] (logical pixels).
  static FocusNode? _focusNodeAt(Offset point) {
    FocusNode? best;
    double? bestArea;
    for (final node in FocusManager.instance.rootScope.descendants) {
      if (node is FocusScopeNode || !node.canRequestFocus || node.context == null) continue;
      Rect rect;
      try {
        rect = node.rect;
      } catch (_) {
        continue; // not laid out
      }
      if (!rect.contains(point)) continue;
      final area = rect.width * rect.height;
      if (bestArea == null || area < bestArea) {
        best = node;
        bestArea = area;
      }
    }
    return best;
  }

  static Map<String, dynamic>? pairingCode() {
    final pairing = PairingCodeHolder.current;
    if (pairing == null) return null;
    return {
      'code': pairing.formatted,
      'raw': pairing.code,
      'device': pairing.device,
      'expires_in_seconds': pairing.expiresAt.difference(DateTime.now()).inSeconds,
    };
  }

  static Map<String, dynamic> pairStatus() {
    Map<String, dynamic>? host;
    try {
      final remote = _rootRead<CompanionRemoteProvider>();
      host = {
        'server_running': remote.isHostServerRunning,
        'paired': [
          for (final p in remote.pairedRemotes)
            {
              'device': p.deviceName,
              'platform': p.platform,
              'id': p.clientIdentifier,
              'paired_at': p.pairedAt.toIso8601String(),
            },
        ],
      };
    } catch (e) {
      host = {'error': '$e'};
    }
    return {...host, 'pairing_request': pairingCode()};
  }

  @visibleForTesting
  static void debugReset() {
    _rootContext = () => null;
    _announce = (_) {};
    playerLookup = null;
    settingsPages = _defaultSettingsPages();
    calibrationRoute = CalibrationScreen.route;
  }
}
