/// Small hooks that screens register while they are open, so the developer
/// actions (lib/dev/dev_actions.dart, PLAN_SHA_113 B) can drive them directly
/// instead of pressing remote keys and guessing where focus is. Each screen sets
/// its hook when it mounts and clears it, only if still its own, when it goes.
library;

import '../navigation/navigation_tabs.dart';

/// What the calibration screen lets an agent do. Every method checks the
/// wizard's stage itself and throws a [StateError] that says why when the
/// stage is wrong.
abstract interface class CalibrationAgentControl {
  /// checklist, setup, running, result or summary.
  String get agentStage;

  /// Where the wizard is: stage, phase, patch n of m, time left, last reading.
  Map<String, dynamic> agentStatus();

  /// The checklist's Continue (only on the checklist).
  Future<void> agentSkipChecklist();

  /// Changes the set-up choices given (only on set-up); returns all of them.
  Map<String, dynamic> agentSetup({
    String? primaries,
    String? gamma,
    bool? blackSurround,
    String? patchSet,
    bool? greysOnly,
  });

  /// Start (only on set-up); the run goes on in the background.
  void agentStart();

  /// The numbers on the result (or the several-mode summary).
  Map<String, dynamic> agentResult();

  /// Use (the result), or Use all that passed (the summary).
  Future<Map<String, dynamic>> agentUse();

  /// Discard (the result), or Done (the summary: unused corrections deleted).
  Future<Map<String, dynamic>> agentDiscard();

  /// Save report (only on the result); returns the report's path.
  Future<String?> agentSaveReport();

  /// Draws again after a change made from outside (a clear).
  void agentRefresh();
}

class CalibrationAgentBridge {
  CalibrationAgentBridge._();

  /// The open calibration screen, if any.
  static CalibrationAgentControl? current;
}

/// The main screen's sections (Home, Libraries, Search, ...).
abstract interface class MainScreenAgentControl {
  NavigationTabId get agentCurrentTab;
  List<NavigationTabId> get agentVisibleTabs;

  /// Switches section; false when it isn't shown right now.
  bool agentSelectTab(NavigationTabId tab);
}

class MainScreenAgentBridge {
  MainScreenAgentBridge._();

  static MainScreenAgentControl? current;
}

/// The code on screen while a remote's pairing request (Home Assistant) is
/// open, so pairing can be finished without reading the screen.
class PairingCodeHolder {
  PairingCodeHolder._();

  static ({String code, String formatted, String device, DateTime expiresAt})? current;
}
