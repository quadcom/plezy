import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/projector/projector_link.dart';

/// The projector's picture mode over the companion remote (PLAN_SHA_105).
void main() {
  late List<Map<String, dynamic>> sent;
  late bool connected;
  late String? remembered;
  late ProjectorLink link;

  setUp(() {
    sent = [];
    connected = true;
    remembered = null;
    link = ProjectorLink(readLastMode: () => remembered, writeLastMode: (m) async => remembered = m)
      ..attach(send: sent.add, connected: () => connected, changes: ChangeNotifier());
  });

  test('reads a state, ignoring off/unknown values and extra keys', () {
    link.handle({
      'pictureMode': 'Bright Cinema',
      'pictureModes': ['Reference', 'Bright Cinema', 'unavailable'],
      'dynamicControl': 'limited',
      'laser': 80,
    });
    expect(link.pictureMode, 'Bright Cinema');
    expect(link.pictureModes, ['Reference', 'Bright Cinema']);
    expect(link.known, isTrue);
    expect(remembered, 'Bright Cinema');

    link.handle({'pictureMode': 'unavailable', 'pictureModes': <String>[], 'connected': false});
    expect(link.state.value!.connected, isFalse);
    // The projector is off: the last mode it reported still counts.
    expect(link.pictureMode, 'Bright Cinema');
  });

  test('the remembered mode applies before Home Assistant connects', () {
    remembered = 'Reference';
    expect(link.pictureMode, 'Reference');
    expect(link.known, isFalse);
  });

  test('asking for a mode sends projectorSet and waits until it is reported', () async {
    link.handle({
      'pictureMode': 'Reference',
      'pictureModes': ['Reference', 'Cinema Film 2'],
    });
    final done = link.setPictureMode('Cinema Film 2');
    expect(sent.single, {'pictureMode': 'Cinema Film 2'});
    link.handle({
      'pictureMode': 'Cinema Film 2',
      'pictureModes': ['Reference', 'Cinema Film 2'],
    });
    expect(await done, isTrue);
  });

  test('no answer in time, or nobody connected, is false', () async {
    link.handle({
      'pictureMode': 'Reference',
      'pictureModes': ['Reference', 'Cinema Film 2'],
    });
    expect(await link.setPictureMode('Cinema Film 2', timeout: const Duration(milliseconds: 20)), isFalse);
    connected = false;
    expect(await link.setPictureMode('Cinema Film 2'), isFalse);
    expect(link.canSet, isFalse);
  });

  test('a simulated projector switches at once and ignores real states', () async {
    link.simulate(['Reference', 'Cinema Film 1'], current: 'Cinema Film 1');
    expect(link.known, isTrue);
    expect(await link.setPictureMode('Reference'), isTrue);
    expect(link.pictureMode, 'Reference');
    expect(sent, isEmpty);
    link.handle({
      'pictureMode': 'TV',
      'pictureModes': ['TV'],
    });
    expect(link.pictureMode, 'Reference');
    link.stopSimulating();
    expect(link.state.value, isNull);
  });

  test('an off projector keeps the last mode list', () {
    link.handle({
      'pictureMode': 'Reference',
      'pictureModes': ['Reference', 'TV'],
    });
    link.handle({'pictureMode': 'unavailable', 'pictureModes': <String>[], 'connected': false});
    expect(link.projectorOff, isTrue);
    expect(link.pictureModes, ['Reference', 'TV']);
  });

  test('fresh values mean the read-back: the second push after the request', () async {
    link.handle({'pictureMode': 'TV', 'dynamicControl': 'limited'});
    final before = link.pushCount;
    final wait = link.waitForFreshState(after: before, timeout: const Duration(seconds: 1));
    // "Accepted": the asked mode at once, Dynamic Control still the old one.
    link.handle({'pictureMode': 'Reference', 'dynamicControl': 'limited'});
    // Read back after HA refreshed the projector.
    link.handle({'pictureMode': 'Reference', 'dynamicControl': 'full'});
    expect(await wait, isTrue);
    expect(await link.waitForFreshState(after: link.pushCount, timeout: const Duration(milliseconds: 20)), isFalse);
  });

  test('only the "accepted" push is not fresh yet: times out', () async {
    link.handle({'pictureMode': 'TV', 'dynamicControl': 'limited'});
    final before = link.pushCount;
    final wait = link.waitForFreshState(after: before, timeout: const Duration(milliseconds: 50));
    link.handle({'pictureMode': 'Reference', 'dynamicControl': 'limited'});
    expect(await wait, isFalse);
  });

  test('a read-back with the same fields as the accepted push still counts', () async {
    link.handle({'pictureMode': 'TV', 'dynamicControl': 'limited'});
    final before = link.pushCount;
    final wait = link.waitForFreshState(after: before, timeout: const Duration(seconds: 1));
    link.handle({'pictureMode': 'Reference', 'dynamicControl': 'limited'});
    link.handle({'pictureMode': 'Reference', 'dynamicControl': 'limited'});
    expect(await wait, isTrue);
  });

  test('both pushes already in before waiting starts: true at once', () async {
    final before = link.pushCount;
    link.handle({'pictureMode': 'Reference', 'dynamicControl': 'limited'});
    link.handle({'pictureMode': 'Reference', 'dynamicControl': 'off'});
    expect(await link.waitForFreshState(after: before, timeout: const Duration(milliseconds: 20)), isTrue);
  });

  test('reads the enhancers, colour temperature, colour space and gamma (Amendment 15), nulls when absent', () {
    final s = ProjectorState.fromJson({
      'pictureMode': 'Reference',
      'enhancers': {'contrastEnhancer': 'High', 'motionflow': 'off', 'realityCreation': null, 'noiseReduction': ''},
      'colourTemperature': 'D65',
      'colourSpace': 'bt2020',
      'gamma': 2.4,
      'somethingNew': 'ignored',
    })!;
    expect(s.enhancers, {'contrastEnhancer': 'High', 'motionflow': 'off'});
    expect(s.colourTemperature, 'D65');
    expect(s.colourSpace, 'bt2020');
    expect(s.gamma, '2.4');
    expect(s, ProjectorState.fromJson(s.toJson()));

    final old = ProjectorState.fromJson({'pictureMode': 'Reference', 'dynamicControl': 'off'})!;
    expect(old.enhancers, isNull);
    expect(old.colourTemperature, isNull);
    expect(old.colourSpace, isNull);
    expect(old.gamma, isNull);
    expect(ProjectorState.fromJson({'enhancers': <String, dynamic>{}})!.enhancers, isNull);
    expect(ProjectorState.fromJson({'enhancers': 'off'})!.enhancers, isNull);
  });

  test('a state with no mode list keeps the last list and every other field', () {
    link.handle({
      'pictureMode': 'Reference',
      'pictureModes': ['Reference', 'Bright Cinema'],
    });
    link.handle({
      'pictureMode': 'Reference',
      'colourTemperature': 'd65',
      'enhancers': {'motionflow': 'off'},
      'poweredOnAt': '2026-12-26T16:43:40Z',
    });
    final s = link.state.value!;
    expect(s.pictureModes, ['Reference', 'Bright Cinema']);
    expect(s.colourTemperature, 'd65');
    expect(s.enhancers, {'motionflow': 'off'});
    expect(s.poweredOnAt, DateTime.utc(2026, 12, 26, 16, 43, 40));
  });
}
