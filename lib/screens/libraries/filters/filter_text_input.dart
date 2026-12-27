import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../focus/focusable_button.dart';
import '../../../focus/focusable_text_field.dart';
import '../../../i18n/strings.g.dart';
import '../../../services/voice/voice_text_target.dart';
import '../../../services/voice_search_service.dart';
import '../../../utils/snackbar_helper.dart';
import '../../../widgets/app_icon.dart';
import '../../../widgets/voice_listening_dialog.dart';

/// The typed box on the filter pages (PLAN_SHA_114 stage 1).
///
/// On a TV it uses Plezy's own keyboard, not the platform one: the theater
/// PC runs Windows in TV mode with no touch keyboard, so the platform path
/// showed nothing. The keyboard does not open on the field's first focus
/// (the page's entry stop is the row below, and arriving must not bury the
/// sheet); OK opens it, and so does coming back to the field later.
///
/// With [onVoiceText], spoken words fill the box: a mic button beside it
/// when the device has speech input (the search screen's check and listening
/// card), and the Google TV remote's mic on Windows while the box is showing.
class FilterTextInput extends StatefulWidget {
  final TextEditingController controller;
  final InputDecoration decoration;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onBack;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;

  /// Called with what was said, after it is put in the box. Null: no voice.
  final ValueChanged<String>? onVoiceText;

  const FilterTextInput({
    super.key,
    required this.controller,
    required this.decoration,
    this.onChanged,
    this.onSubmitted,
    this.onBack,
    this.keyboardType,
    this.inputFormatters,
    this.focusNode,
    this.onVoiceText,
  });

  @override
  State<FilterTextInput> createState() => _FilterTextInputState();
}

class _FilterTextInputState extends State<FilterTextInput> {
  final _tvTextInputController = TvTextInputController();
  final _micFocusNode = FocusNode(debugLabel: 'FilterTextInput.mic');
  bool _voiceAvailable = false;
  bool _listening = false;
  VoiceTextTarget? _remoteTarget;

  @override
  void initState() {
    super.initState();
    if (widget.onVoiceText != null) {
      unawaited(_checkVoice());
      final target = _remoteTarget = VoiceTextTarget(
        onHeard: _applyHeard,
        isActive: () => mounted && (ModalRoute.of(context)?.isCurrent ?? true),
        prompt: t.libraries.advancedFilters.voicePrompt,
      );
      VoiceTextTargets.add(target);
    }
  }

  Future<void> _checkVoice() async {
    final available = await VoiceSearchService.isAvailable();
    if (!mounted || available == _voiceAvailable) return;
    setState(() => _voiceAvailable = available);
  }

  @override
  void dispose() {
    final target = _remoteTarget;
    if (target != null) VoiceTextTargets.remove(target);
    _micFocusNode.dispose();
    super.dispose();
  }

  void _applyHeard(String text) {
    final heard = text.trim();
    if (heard.isEmpty || !mounted) return;
    widget.controller.value = TextEditingValue(
      text: heard,
      selection: TextSelection.collapsed(offset: heard.length),
    );
    widget.onVoiceText?.call(heard);
  }

  Future<void> _listen() async {
    if (_listening) return;
    _listening = true;
    try {
      _tvTextInputController.closeTextInput();
      final result = await showVoiceListeningDialog(context, prompt: t.libraries.advancedFilters.voicePrompt);
      if (!mounted) return;
      final text = result.text;
      if (result.outcome == VoiceSearchOutcome.heard && text != null) {
        _applyHeard(text);
      } else if (result.outcome == VoiceSearchOutcome.permissionDenied) {
        showAppSnackBar(context, t.search.voiceNeedsMic);
      } else if (result.outcome == VoiceSearchOutcome.failed) {
        showAppSnackBar(context, t.search.voiceNoMatch);
      }
    } finally {
      _listening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final showMic = widget.onVoiceText != null && _voiceAvailable;
    final field = FocusableTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofocus: false,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      tvTextInputPresentation: TvTextInputPresentation.flutterOverlay,
      tvTextInputAutoOpenBehavior: TvTextInputAutoOpenBehavior.afterFirstFocus,
      tvTextInputController: _tvTextInputController,
      decoration: widget.decoration,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onBack: widget.onBack,
      onNavigateLeft: showMic ? _micFocusNode.requestFocus : null,
    );
    if (!showMic) return field;
    return Row(
      children: [
        FocusableButton(
          focusNode: _micFocusNode,
          onPressed: _listen,
          onBack: widget.onBack,
          autoScroll: false,
          child: IconButton(
            key: const ValueKey('filter-text-input-mic'),
            icon: const AppIcon(Symbols.mic_rounded, fill: 1),
            tooltip: t.libraries.advancedFilters.voiceInput,
            onPressed: _listen,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: field),
      ],
    );
  }
}
