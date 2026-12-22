import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../focus/focusable_button.dart';
import '../../i18n/strings.g.dart';
import '../../mixins/mounted_set_state_mixin.dart';
import '../../models/plezyfin_person.dart';
import '../../theme/mono_tokens.dart';
import '../../utils/app_logger.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/app_icon.dart';
import 'pin_entry_dialog.dart';
import 'pin_status_row.dart';
import 'plezyfin_people_section.dart';

/// "PlezyFin PIN" on the active profile's page: set, change or remove the signed-in person's own server PIN
/// (PLAN_PFN_95). Resetting someone else's forgotten PIN stays on the web dashboard. Hidden when the server has no
/// People API (plain Jellyfin) or only one person.
class PlezyFinPinSection extends StatefulWidget {
  const PlezyFinPinSection({super.key, this.backend});

  /// Test hook; production resolves it from the active profile.
  final PlezyFinPeopleBackend? backend;

  @override
  State<PlezyFinPinSection> createState() => _PlezyFinPinSectionState();
}

class _PlezyFinPinSectionState extends State<PlezyFinPinSection> with MountedSetStateMixin {
  PlezyFinPeopleBackend? _backend;
  PlezyFinPickPerson? _me;
  bool _showSection = false;
  bool _busy = false;
  final _setFocus = FocusNode(debugLabel: 'PlezyFinPin:Set');
  final _changeFocus = FocusNode(debugLabel: 'PlezyFinPin:Change');

  @override
  void initState() {
    super.initState();
    _backend = widget.backend ?? resolvePlezyFinPeopleBackend(context)?.backend;
    _load();
  }

  @override
  void dispose() {
    _setFocus.dispose();
    _changeFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final backend = _backend;
    if (backend == null) return;
    try {
      final people = await backend.fetchPeople();
      PlezyFinPickPerson? me;
      for (final p in people) {
        if (p.isCurrent) me = p;
      }
      setStateIfMounted(() {
        _me = me;
        _showSection = me != null && people.length > 1;
      });
    } catch (e) {
      appLogger.d('PlezyFin PIN row unavailable: $e');
    }
  }

  Future<void> _run(Future<void> Function(PlezyFinPeopleBackend backend) action, String done) async {
    final backend = _backend;
    if (backend == null || _busy) return;
    setState(() => _busy = true);
    try {
      await action(backend);
      if (!mounted) return;
      showSuccessSnackBar(context, done);
      await _load();
    } on PlezyFinPeopleException catch (e) {
      if (mounted) showErrorSnackBar(context, plezyFinPeopleErrorText(e));
    } catch (e, st) {
      appLogger.w('PlezyFin PIN change failed', error: e, stackTrace: st);
      if (mounted) showErrorSnackBar(context, t.plezyfinPeople.requestFailed);
    } finally {
      setStateIfMounted(() => _busy = false);
    }
  }

  Future<void> _set() async {
    final pin = await captureAndConfirmPin(
      context,
      onMismatch: (ctx) => showErrorSnackBar(ctx, t.profiles.pinsDontMatch),
    );
    if (pin == null || !mounted) return;
    await _run((b) => b.setMyPin(newPin: pin), t.plezyfinPeople.pinSaved);
  }

  Future<void> _change() async {
    final current = await showPinEntryDialog(context, t.plezyfinPeople.currentPinTitle);
    if (current == null || !mounted) return;
    final pin = await captureAndConfirmPin(
      context,
      onMismatch: (ctx) => showErrorSnackBar(ctx, t.profiles.pinsDontMatch),
    );
    if (pin == null || !mounted) return;
    await _run((b) => b.setMyPin(currentPin: current, newPin: pin), t.plezyfinPeople.pinSaved);
  }

  Future<void> _remove() async {
    final me = _me;
    if (me == null) return;
    if (me.isAdministrator) return;
    final current = await showPinEntryDialog(context, t.plezyfinPeople.currentPinTitle);
    if (current == null || !mounted) return;
    await _run((b) => b.removeMyPin(currentPin: current), t.plezyfinPeople.pinRemoved);
  }

  @override
  Widget build(BuildContext context) {
    final me = _me;
    if (!_showSection || me == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(t.plezyfinPeople.pinSectionTitle, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(
            t.plezyfinPeople.pinSectionHint,
            style: theme.textTheme.bodySmall?.copyWith(color: tokens(context).textMuted),
          ),
          const SizedBox(height: 8),
          if (!me.hasPin)
            FocusableButton(
              focusNode: _setFocus,
              useBackgroundFocus: true,
              onPressed: _busy ? null : _set,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _set,
                icon: const AppIcon(Symbols.lock_outline_rounded, fill: 1),
                label: Text(t.profiles.setPin),
              ),
            )
          else
            PinStatusRow(
              onChange: _change,
              onRemove: me.isAdministrator ? null : _remove,
              changeFocusNode: _changeFocus,
            ),
        ],
      ),
    );
  }
}
