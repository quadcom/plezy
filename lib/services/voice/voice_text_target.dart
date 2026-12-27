import 'package:flutter/foundation.dart';

/// A text box on screen that wants spoken words (PLAN_SHA_114).
///
/// Holding the Google TV remote's mic on Windows normally opens Search with
/// what was said. While a filter text box is showing, the words belong in that
/// box instead, so the box registers itself here and the main screen hands
/// the heard text to the newest active target first.
class VoiceTextTarget {
  VoiceTextTarget({required this.onHeard, required this.isActive, this.prompt});

  /// Receives what was said.
  final ValueChanged<String> onHeard;

  /// Whether the box can take words right now (mounted, on the top route).
  final bool Function() isActive;

  /// Prompt for the listening card, or null for the default.
  final String? prompt;
}

abstract final class VoiceTextTargets {
  static final List<VoiceTextTarget> _targets = [];

  static void add(VoiceTextTarget target) => _targets.add(target);

  static void remove(VoiceTextTarget target) => _targets.remove(target);

  /// The newest target that can take words now, or null.
  static VoiceTextTarget? get current {
    for (final target in _targets.reversed) {
      if (target.isActive()) return target;
    }
    return null;
  }

  @visibleForTesting
  static int get debugCount => _targets.length;
}
