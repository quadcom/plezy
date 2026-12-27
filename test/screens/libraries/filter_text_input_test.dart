import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/screens/libraries/filters/filter_text_input.dart';
import 'package:plezy/services/voice/voice_text_target.dart';
import 'package:plezy/services/voice_search_service.dart';
import 'package:plezy/utils/platform_detector.dart';

const _tvKeyboardPanel = Key('tv_virtual_keyboard_panel');
const _mic = ValueKey('filter-text-input-mic');

void main() {
  tearDown(() {
    TvDetectionService.debugSetTvOverride(null);
    VoiceSearchService.debugSetAvailable(null);
  });

  Future<({TextEditingController controller, FocusNode focusNode, List<String> heard})> pumpInput(
    WidgetTester tester, {
    bool withVoice = true,
  }) async {
    final controller = TextEditingController();
    final focusNode = FocusNode(debugLabel: 'filter_text');
    final other = FocusNode(debugLabel: 'other');
    final heard = <String>[];
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    addTearDown(other.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FilterTextInput(
                controller: controller,
                focusNode: focusNode,
                decoration: const InputDecoration(hintText: 'Search values'),
                onVoiceText: withVoice ? heard.add : null,
              ),
              Focus(focusNode: other, child: const SizedBox(width: 1, height: 1)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (controller: controller, focusNode: focusNode, heard: heard);
  }

  testWidgets('on a TV, OK opens Plezy\'s keyboard; arriving on the field does not', (tester) async {
    TvDetectionService.debugSetTvOverride(true);
    VoiceSearchService.debugSetAvailable(false);
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final input = await pumpInput(tester);

    input.focusNode.requestFocus();
    await tester.pumpAndSettle();
    expect(find.byKey(_tvKeyboardPanel), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byKey(_tvKeyboardPanel), findsOneWidget);
  });

  testWidgets('the mic shows only when the device has voice input', (tester) async {
    VoiceSearchService.debugSetAvailable(true);
    await pumpInput(tester);
    expect(find.byKey(_mic), findsOneWidget);
  });

  testWidgets('no mic without voice input', (tester) async {
    VoiceSearchService.debugSetAvailable(false);
    await pumpInput(tester);
    expect(find.byKey(_mic), findsNothing);
  });

  testWidgets('no mic on a box that takes no spoken words', (tester) async {
    VoiceSearchService.debugSetAvailable(true);
    await pumpInput(tester, withVoice: false);
    expect(find.byKey(_mic), findsNothing);
    expect(VoiceTextTargets.current, isNull);
  });

  testWidgets('the remote\'s mic fills the box while it is showing', (tester) async {
    VoiceSearchService.debugSetAvailable(false);
    final input = await pumpInput(tester);

    final target = VoiceTextTargets.current;
    expect(target, isNotNull);
    target!.onHeard(' Pixar ');
    await tester.pump();
    expect(input.controller.text, 'Pixar');
    expect(input.heard, ['Pixar']);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(VoiceTextTargets.current, isNull);
  });
}
