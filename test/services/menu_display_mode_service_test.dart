import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/menu_display_mode_service.dart';
import 'package:plezy/services/settings_service.dart';

import '../test_helpers/prefs.dart';

/// PLAN_SHA_112: the screen mode kept while no film plays.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test_menu_display_mode');
  late List<MethodCall> calls;
  late Map<String, Object?> current;
  bool overrideLive = false;

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    await SettingsService.getInstance();
    calls = [];
    overrideLive = false;
    current = {'width': 3840, 'height': 2160, 'refreshRate': 60};
    MenuDisplayModeService.channel = channel;
    MenuDisplayModeService.isWindowsOverride = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'isModeChanged' => overrideLive,
        'getCurrentDisplayMode' => current,
        'getDisplayModes' => [
          {'width': 3840, 'height': 2160, 'refreshRate': 60},
          {'width': 3840, 'height': 2160, 'refreshRate': 23},
          {'width': 3840, 'height': 2160, 'refreshRate': 24},
          {'width': 1920, 'height': 1080, 'refreshRate': 60},
          {'width': 3840, 'height': 2160, 'refreshRate': 23},
        ],
        'setMenuDisplayMode' => true,
        _ => null,
      };
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    MenuDisplayModeService.isWindowsOverride = null;
  });

  test('parses and labels modes; anything else means keep Windows\' mode', () {
    expect(MenuDisplayMode.parse('3840x2160@23'), const MenuDisplayMode(3840, 2160, 23));
    expect(MenuDisplayMode.parse(''), isNull);
    expect(MenuDisplayMode.parse('4k@24'), isNull);
    expect(MenuDisplayMode.rateLabel(23), '23.976 Hz');
    expect(MenuDisplayMode.rateLabel(59), '59.94 Hz');
    expect(MenuDisplayMode.rateLabel(24), '24 Hz');
    expect(MenuDisplayMode.rateLabel(60), '60 Hz');
    expect(const MenuDisplayMode(3840, 2160, 23).encoded, '3840x2160@23');
  });

  test('lists the rates at the current resolution only, once each, lowest first', () async {
    final modes = await MenuDisplayModeService.availableModes();
    expect([for (final m in modes) m.encoded], ['3840x2160@23', '3840x2160@24', '3840x2160@60']);
  });

  test('nothing chosen: never touches the screen', () async {
    expect(await MenuDisplayModeService.apply(), isFalse);
    expect(calls, isEmpty);
  });

  test('chosen mode is set when the screen is elsewhere', () async {
    await SettingsService.instance.write(SettingsService.menuDisplayMode, '3840x2160@23');
    expect(await MenuDisplayModeService.apply(), isTrue);
    final set = calls.singleWhere((c) => c.method == 'setMenuDisplayMode');
    expect(set.arguments, {'width': 3840, 'height': 2160, 'refreshRate': 23});
  });

  test('already in the chosen mode, or a film override is live: no change', () async {
    await SettingsService.instance.write(SettingsService.menuDisplayMode, '3840x2160@23');
    current = {'width': 3840, 'height': 2160, 'refreshRate': 23};
    expect(await MenuDisplayModeService.apply(), isFalse);
    current = {'width': 3840, 'height': 2160, 'refreshRate': 60};
    overrideLive = true;
    expect(await MenuDisplayModeService.apply(), isFalse);
    expect(calls.where((c) => c.method == 'setMenuDisplayMode'), isEmpty);
  });
}
