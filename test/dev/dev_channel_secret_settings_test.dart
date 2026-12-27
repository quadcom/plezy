import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/dev/dev_channel.dart';
import 'package:plezy/services/settings_service.dart';

import '../test_helpers/prefs.dart';

/// The remote's Home Assistant links can be set through the dev channel, but
/// are never listed or echoed (plezy-mcp.md Amendment 2).
void main() {
  late SettingsService settings;
  const link = 'http://192.0.2.10:8123/api/webhook/never-show-this';

  setUp(() async {
    resetSharedPreferencesForTest();
    settings = await SettingsService.getInstance();
  });

  test('settings.set writes a button link and answers without it', () async {
    final result = await DevChannel.handleCommand({
      'cmd': 'settings.set',
      'key': 'remote_youtube_button_url',
      'value': link,
    });
    expect(settings.read(SettingsService.remoteYoutubeButtonUrl), link);
    expect(result, {'key': 'remote_youtube_button_url', 'before': 'empty', 'now': 'set'});
    expect(result.toString(), isNot(contains('never-show-this')));
    expect(DevChannel.changes.join(' '), isNot(contains('never-show-this')));
  });

  test('settings.get masks a button link', () async {
    await settings.write(SettingsService.remotePowerButtonUrl, link);
    expect(await DevChannel.handleCommand({'cmd': 'settings.get', 'key': 'remote_power_button_url'}), 'set');
  });

  test('settings.list leaves the button links out', () async {
    await settings.write(SettingsService.remoteNetflixButtonUrl, link);
    final listed = await DevChannel.handleCommand({'cmd': 'settings.list'}) as Map;
    expect(listed.containsKey('remote_netflix_button_url'), isFalse);
    expect(listed.toString(), isNot(contains('never-show-this')));
  });
}
