import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../connection/connection.dart';
import '../../connection/connection_registry.dart';
import '../../focus/focusable_wrapper.dart';
import '../../i18n/strings.g.dart';
import '../../mixins/mounted_set_state_mixin.dart';
import '../../models/plezyfin_person.dart';
import '../../profiles/active_profile_binder.dart';
import '../../profiles/active_profile_provider.dart';
import '../../profiles/plezyfin_person_switch.dart';
import '../../profiles/profile_connection_cleanup.dart';
import '../../profiles/profile_connection_registry.dart';
import '../../providers/multi_server_provider.dart';
import '../../services/jellyfin_client.dart';
import '../../services/multi_server_manager.dart';
import '../../services/storage_service.dart';
import '../../theme/mono_tokens.dart';
import '../../utils/app_logger.dart';
import '../../utils/dialogs.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/settings_page.dart';
import 'pin_entry_dialog.dart';
import 'plezyfin_pin_section.dart';

/// The PlezyFin "People" calls the picker and the PIN row need. [JellyfinPlezyFinPeopleBackend] talks to the
/// server; tests pass a fake.
abstract class PlezyFinPeopleBackend {
  Future<List<PlezyFinPickPerson>> fetchPeople();
  Future<PlezyFinSwitchResult> switchPerson(String userId, {String? pin});
  Future<void> setMyPin({String? currentPin, required String newPin});
  Future<void> removeMyPin({required String currentPin});
  String? imageUrl(PlezyFinPickPerson person);
}

class JellyfinPlezyFinPeopleBackend implements PlezyFinPeopleBackend {
  JellyfinPlezyFinPeopleBackend(this.client);

  final JellyfinClient client;

  @override
  Future<List<PlezyFinPickPerson>> fetchPeople() => client.fetchPlezyFinPeople();

  @override
  Future<PlezyFinSwitchResult> switchPerson(String userId, {String? pin}) =>
      client.switchPlezyFinPerson(userId, pin: pin);

  @override
  Future<void> setMyPin({String? currentPin, required String newPin}) =>
      client.setMyPlezyFinPin(currentPin: currentPin, newPin: newPin);

  @override
  Future<void> removeMyPin({required String currentPin}) => client.removeMyPlezyFinPin(currentPin: currentPin);

  @override
  String? imageUrl(PlezyFinPickPerson person) => client.plezyFinPersonImageUrl(person);
}

/// The active profile's PlezyFin connection plus a backend for it, or null when there is none or its client isn't
/// bound yet.
({JellyfinConnection connection, PlezyFinPeopleBackend backend})? resolvePlezyFinPeopleBackend(BuildContext context) {
  final target = activePlezyFinConnection(context.read<ActiveProfileProvider>());
  if (target == null) return null;
  final JellyfinClient? client;
  try {
    client = context.read<MultiServerProvider>().serverManager.getJellyfinClientByCompoundId(target.connection.id);
  } on ProviderNotFoundException {
    return null;
  }
  if (client == null) return null;
  return (connection: target.connection, backend: JellyfinPlezyFinPeopleBackend(client));
}

/// After a successful Switch: store the new token first, then rebind the active profile like a profile switch, then
/// drop the now-unused old connection. Built from the widget tree BEFORE the Switch call, so the save never depends on
/// the screen still being open: the server has already signed the old token out when it answers.
class PlezyFinSwitchApplier {
  PlezyFinSwitchApplier.fromContext(BuildContext context)
    : _active = context.read<ActiveProfileProvider>(),
      _binder = context.read<ActiveProfileBinder>(),
      _connections = context.read<ConnectionRegistry>(),
      _profileConnections = context.read<ProfileConnectionRegistry>(),
      _serverManager = context.read<MultiServerProvider>().serverManager;

  final ActiveProfileProvider _active;
  final ActiveProfileBinder _binder;
  final ConnectionRegistry _connections;
  final ProfileConnectionRegistry _profileConnections;
  final MultiServerManager _serverManager;

  /// Returns whether the new person's server bound.
  Future<bool> apply(JellyfinConnection from, PlezyFinSwitchResult result) async {
    final profileId = _active.activeId;
    if (profileId == null) return false;
    await savePlezyFinPersonSwitch(
      connections: _connections,
      profileConnections: _profileConnections,
      profileId: profileId,
      from: from,
      result: result,
    );
    await _active.reloadFromStorage();
    await _binder.rebindIfActive(profileId);
    final bound = await _active.awaitBindingSettle();
    try {
      await ProfileConnectionCleanup(
        profileConnections: _profileConnections,
        connections: _connections,
        storage: await StorageService.getInstance(),
        serverManager: _serverManager,
      ).pruneUnreferencedJellyfinConnections();
    } catch (e, st) {
      appLogger.w('Switch: could not drop the old connection', error: e, stackTrace: st);
    }
    return bound;
  }
}

/// The sentence to show for a refused People call: the server's own when it sent one.
String plezyFinPeopleErrorText(PlezyFinPeopleException e) {
  final message = e.message;
  if (message != null && message.isNotEmpty) return message;
  return switch (e.statusCode) {
    401 => t.profiles.incorrectPinTryAgain,
    429 => plezyFinLockedText(e.lockedUntil),
    403 => t.plezyfinPeople.adminNeedsPin,
    400 => t.plezyfinPeople.pinMustBe4,
    404 => t.plezyfinPeople.personGone,
    _ => t.plezyfinPeople.requestFailed,
  };
}

String plezyFinLockedText(DateTime? until) {
  if (until == null) return t.plezyfinPeople.lockedNoTime;
  final local = until.toLocal();
  final time = '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  return t.plezyfinPeople.lockedUntil(time: time);
}

/// "People on PlezyFin" in the profile picker: tap a person to sign this device in as them, with their PIN when they
/// have one. Hidden unless the server lists more than one person, so a single-user setup looks as before.
class PlezyFinPeopleSection extends StatefulWidget {
  const PlezyFinPeopleSection({
    super.key,
    required this.enabled,
    required this.onBusyChanged,
    required this.onSwitched,
    this.backend,
    this.from,
    this.applySwitch,
  });

  final bool enabled;
  final ValueChanged<bool> onBusyChanged;
  final VoidCallback onSwitched;

  /// Test hooks; production resolves both from the active profile.
  final PlezyFinPeopleBackend? backend;
  final JellyfinConnection? from;
  final Future<bool> Function(JellyfinConnection from, PlezyFinSwitchResult result)? applySwitch;

  @override
  State<PlezyFinPeopleSection> createState() => _PlezyFinPeopleSectionState();
}

class _PlezyFinPeopleSectionState extends State<PlezyFinPeopleSection> with MountedSetStateMixin {
  PlezyFinPeopleBackend? _backend;
  JellyfinConnection? _from;
  List<PlezyFinPickPerson> _people = const [];
  final Map<String, FocusNode> _focusNodes = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.backend != null) {
      _backend = widget.backend;
      _from = widget.from;
    } else {
      final resolved = resolvePlezyFinPeopleBackend(context);
      _backend = resolved?.backend;
      _from = resolved?.connection;
    }
    _load();
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final backend = _backend;
    if (backend == null) return;
    try {
      final people = await backend.fetchPeople();
      setStateIfMounted(() => _people = people);
    } catch (e) {
      // A plain Jellyfin server (404) or an unreachable one: no section, as before.
      appLogger.d('PlezyFin people unavailable: $e');
    }
  }

  void _setBusy(bool busy) {
    setStateIfMounted(() => _busy = busy);
    widget.onBusyChanged(busy);
  }

  Future<void> _pick(PlezyFinPickPerson person) async {
    final backend = _backend;
    final from = _from;
    if (backend == null || from == null || _busy || person.isCurrent || !widget.enabled) return;
    if (person.lockedAt(DateTime.now())) {
      showErrorSnackBar(context, plezyFinLockedText(person.lockedUntil));
      return;
    }
    if (!await _confirmSwitch(person) || !mounted) return;
    String? pinError;
    while (true) {
      if (!mounted) return;
      String? pin;
      if (person.hasPin) {
        pin = await showPinEntryDialog(context, person.name, errorMessage: pinError);
        if (pin == null || !mounted) return;
      }
      if (!mounted) return;
      final apply = widget.applySwitch ?? PlezyFinSwitchApplier.fromContext(context).apply;
      _setBusy(true);
      try {
        final result = await backend.switchPerson(person.id, pin: pin);
        // No mounted check before the save: the old token is already dead.
        final bound = await apply(from, result);
        if (!mounted) return;
        if (!bound) showErrorSnackBar(context, t.errors.failedToSwitchProfile(displayName: person.name));
        widget.onSwitched();
        return;
      } on PlezyFinPeopleException catch (e) {
        if (!mounted) return;
        if (e.isWrongPin && person.hasPin) {
          pinError = plezyFinPeopleErrorText(e);
          continue;
        }
        showErrorSnackBar(context, plezyFinPeopleErrorText(e));
        if (e.isLocked) await _load();
        return;
      } catch (e, st) {
        appLogger.w('PlezyFin person switch failed', error: e, stackTrace: st);
        if (mounted) showErrorSnackBar(context, t.errors.failedToSwitchProfile(displayName: person.name));
        return;
      } finally {
        _setBusy(false);
      }
    }
  }

  /// A switch signs this profile's current PlezyFin account out at once, so it is never one tap. An administrator
  /// without a PIN can't be switched back to (the server refuses it), so they set a PIN before leaving.
  Future<bool> _confirmSwitch(PlezyFinPickPerson person) async {
    PlezyFinPickPerson? current;
    for (final p in _people) {
      if (p.isCurrent) current = p;
    }
    if (current != null && current.isAdministrator && !current.hasPin) {
      final setPin = await showConfirmDialog(
        context,
        title: t.plezyfinPeople.setPinFirstTitle,
        message: t.plezyfinPeople.setPinFirstMessage(name: current.name),
        confirmText: t.plezyfinPeople.setPinAction,
      );
      if (setPin && mounted) {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PlezyFinPinPage(backend: _backend)));
        if (mounted) await _load();
      }
      return false;
    }
    return showConfirmDialog(
      context,
      title: t.plezyfinPeople.confirmSwitchTitle(name: person.name),
      message: t.plezyfinPeople.confirmSwitchMessage(name: person.name),
      confirmText: t.plezyfinPeople.confirmSwitchAction,
    );
  }

  FocusNode _focusNode(PlezyFinPickPerson person) =>
      _focusNodes.putIfAbsent(person.id, () => FocusNode(debugLabel: 'PlezyFinPickPerson:${person.id}'));

  @override
  Widget build(BuildContext context) {
    if (_people.length < 2 || _from == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final tokensRef = tokens(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              t.plezyfinPeople.title(server: _from!.serverName),
              style: theme.textTheme.labelLarge?.copyWith(color: tokensRef.textMuted),
            ),
          ),
          for (final (index, person) in _people.indexed)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : tokensRef.groupGap),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: groupItemRadii(context, index, _people.length)),
                clipBehavior: Clip.antiAlias,
                child: FocusableWrapper(
                  key: ValueKey('plezyfin-person-${person.id}'),
                  focusNode: _focusNode(person),
                  disableScale: true,
                  useBackgroundFocus: true,
                  borderRadii: groupItemRadii(context, index, _people.length),
                  onSelect: _busy || person.isCurrent || !widget.enabled ? null : () => _pick(person),
                  child: _PersonTile(
                    person: person,
                    imageUrl: _backend?.imageUrl(person),
                    onTap: person.isCurrent || !widget.enabled ? null : () => _pick(person),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The PIN row on its own page, opened when an administrator must set a PIN before switching away.
class PlezyFinPinPage extends StatelessWidget {
  const PlezyFinPinPage({super.key, this.backend});

  /// Test hook; production resolves it from the active profile.
  final PlezyFinPeopleBackend? backend;

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: Text(t.plezyfinPeople.pinSectionTitle),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [PlezyFinPinSection(backend: backend)],
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({required this.person, required this.imageUrl, required this.onTap});

  final PlezyFinPickPerson person;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = tokens(context).textMuted;
    final locked = person.lockedAt(DateTime.now());
    return InkWell(
      canRequestFocus: false,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _PersonAvatar(name: person.name, imageUrl: imageUrl),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(person.name, style: theme.textTheme.titleMedium, overflow: .ellipsis),
                      ),
                      if (person.isCurrent) ...[
                        const SizedBox(width: 8),
                        AppIcon(Symbols.check_circle_rounded, fill: 1, size: 16, color: muted),
                        const SizedBox(width: 4),
                        Text(t.profiles.active, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
                      ],
                    ],
                  ),
                  if (locked) ...[
                    const SizedBox(height: 4),
                    Text(
                      plezyFinLockedText(person.lockedUntil),
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.error),
                    ),
                  ],
                ],
              ),
            ),
            if (person.hasPin) AppIcon(Symbols.lock_rounded, fill: 1, size: 18, color: muted),
            if (!person.isCurrent)
              const Padding(padding: .only(left: 8), child: AppIcon(Symbols.chevron_right_rounded, fill: 1)),
          ],
        ),
      ),
    );
  }
}

class _PersonAvatar extends StatelessWidget {
  const _PersonAvatar({required this.name, required this.imageUrl});

  final String name;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = Text(
      name.characters.first.toUpperCase(),
      style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
    );
    final url = imageUrl;
    return SizedBox(
      width: 44,
      height: 44,
      child: ClipOval(
        child: ColoredBox(
          color: theme.colorScheme.primaryContainer,
          child: url == null
              ? Center(child: initial)
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  cacheWidth: 132,
                  errorBuilder: (_, _, _) => Center(child: initial),
                ),
        ),
      ),
    );
  }
}
