import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/deep_links/deep_link_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.plezy/deep_link_test');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('the start link is read once from the runner on Windows', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'takeInitialLink');
      calls++;
      return calls == 1 ? 'plezy://open' : null;
    });
    final service = DeepLinkService.forTesting(channel);
    expect(await service.takeInitialLink(isWindows: true), 'plezy://open');
    expect(await service.takeInitialLink(isWindows: true), isNull);
  });

  test('other platforms never ask the runner', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => fail('asked the runner'));
    expect(await DeepLinkService.forTesting(channel).takeInitialLink(isWindows: false), isNull);
  });

  test('a runner without the channel gives no link', () async {
    expect(await DeepLinkService.forTesting(channel).takeInitialLink(isWindows: true), isNull);
  });

  test('links opened while running arrive on the stream', () async {
    final service = DeepLinkService.forTesting(channel);
    final received = <String>[];
    final sub = service.links.listen(received.add);
    await messenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(const MethodCall('onLink', 'plezy://play?id=1')),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
    expect(received, ['plezy://play?id=1']);
    await sub.cancel();
  });
}
