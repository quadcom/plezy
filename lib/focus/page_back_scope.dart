import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import 'dpad_navigator.dart';
import 'input_mode_tracker.dart';
import 'key_event_utils.dart';

/// Back handling for a full page that has no other: the remote's Back, Escape
/// and the gamepad's B pop the page, the way the item page does
/// (local/plans/episode-detail-back.md).
///
/// On Android TV the key and the system back that follows it arrive one after
/// the other; [BackKeyCoordinator] lets only the first one pop.
class PageBackScope extends StatelessWidget {
  const PageBackScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !InputModeTracker.shouldBlockSystemBack(context),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (BackKeyCoordinator.consumeIfHandled()) return;
        Navigator.pop(context);
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => handleBackKeyNavigation(context, event),
        child: child,
      ),
    );
  }
}

/// Safety net for computers (Windows, Linux, macOS): a Back key no page or
/// dialog used goes back one page.
///
/// Android turns an unused Back into a system back that pops the page; a
/// computer has none, so on the theater PC the remote's Back was simply lost on
/// a page that forgot to handle it (local/plans/episode-detail-back.md). Sits
/// above the navigators, so anything nearer the focused widget wins. Never acts
/// on a dialog or pop-up (they close themselves, or are meant not to), on the
/// first page of a navigator, or while text is being edited.
class DesktopBackFallback extends StatelessWidget {
  const DesktopBackFallback({super.key, required this.child});

  final Widget child;

  /// Tests on the Linux build box would otherwise always count as a computer.
  @visibleForTesting
  static bool? debugEnabledOverride;

  static bool get _enabled => debugEnabledOverride ?? (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  static KeyEventResult _onKeyEvent(FocusNode _, KeyEvent event) {
    if (!_enabled || !event.logicalKey.isBackKey) return KeyEventResult.ignored;
    if (isTextEditingFocused()) return KeyEventResult.ignored;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted) return KeyEventResult.ignored;
    final route = ModalRoute.of(focused);
    if (route is! PageRoute || !route.isCurrent) return KeyEventResult.ignored;
    final navigator = Navigator.maybeOf(focused);
    if (navigator == null || !navigator.canPop()) return KeyEventResult.ignored;
    return handleBackKeyAction(event, () => navigator.maybePop());
  }

  @override
  Widget build(BuildContext context) {
    return Focus(canRequestFocus: false, skipTraversal: true, onKeyEvent: _onKeyEvent, child: child);
  }
}
