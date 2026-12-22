import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../i18n/strings.g.dart';
import '../../services/receiver/eiscp.dart';
import '../../services/receiver/receiver_volume_service.dart';
import '../../services/settings_service.dart';
import '../../utils/dialogs.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/setting_tile.dart';
import '../../widgets/settings_page.dart';

/// Windows: the theater remote's volume buttons -> an Onkyo / Integra
/// receiver over the network (PLAN_SHA_100, local/plans/onkyo-volume.md).
/// A device setting: it stays on this PC.
class ReceiverVolumeSettingsScreen extends StatefulWidget {
  /// Tests swap in a service with a fake connection, and fake discovery.
  final ReceiverVolumeService? service;
  final Future<List<FoundReceiver>> Function()? discover;

  const ReceiverVolumeSettingsScreen({super.key, this.service, this.discover});

  /// An IP address or a host name; no scheme, path or spaces.
  static bool isValidAddress(String value) {
    final text = value.trim();
    if (text.isEmpty || text.contains('://') || text.contains('/')) return false;
    return RegExp(r'^[A-Za-z0-9.\-:\[\]]+$').hasMatch(text);
  }

  @override
  State<ReceiverVolumeSettingsScreen> createState() => _ReceiverVolumeSettingsScreenState();
}

class _ReceiverVolumeSettingsScreenState extends State<ReceiverVolumeSettingsScreen> {
  ReceiverVolumeService get _service => widget.service ?? ReceiverVolumeService.instance;
  SettingsService get _settings => SettingsService.instance;
  bool _searching = false;
  bool _testing = false;

  String get _address => _settings.read(SettingsService.receiverAddress).trim();

  Future<void> _editAddress() async {
    final value = await showTextInputDialog(
      context,
      title: t.receiverVolume.address,
      labelText: t.receiverVolume.address,
      hintText: t.receiverVolume.addressHint,
      initialValue: _address,
      keyboardType: TextInputType.url,
      allowEmpty: true,
      validator: (text) => text.trim().isEmpty || ReceiverVolumeSettingsScreen.isValidAddress(text)
          ? null
          : t.receiverVolume.addressInvalid,
    );
    if (value == null) return;
    await _settings.write(SettingsService.receiverAddress, value.trim());
    if (mounted) setState(() {});
  }

  Future<void> _find() async {
    if (_searching) return;
    setState(() => _searching = true);
    final found = await (widget.discover ?? ReceiverVolumeService.discover)();
    if (!mounted) return;
    setState(() => _searching = false);
    if (found.isEmpty) {
      showAppSnackBar(context, t.receiverVolume.noneFound);
      return;
    }
    final picked = await showOptionPickerDialog<FoundReceiver>(
      context,
      title: t.receiverVolume.pickTitle,
      options: [
        for (final receiver in found)
          (icon: Symbols.speaker_rounded, label: '${receiver.model} (${receiver.address})', value: receiver),
      ],
    );
    if (picked == null) return;
    await _settings.write(SettingsService.receiverAddress, picked.address);
    await _settings.write(SettingsService.receiverPort, picked.port);
    if (mounted) setState(() {});
  }

  Future<void> _test() async {
    final address = _address;
    if (_testing || address.isEmpty) return;
    setState(() => _testing = true);
    final result = await _service.test(address, _settings.read(SettingsService.receiverPort));
    if (!mounted) return;
    setState(() => _testing = false);
    final volume = result.volume;
    if (!result.reached) {
      showErrorSnackBar(context, t.receiverVolume.unreachable);
    } else if (result.muted == true) {
      showAppSnackBar(context, t.receiverVolume.testMuted);
    } else {
      showAppSnackBar(context, t.receiverVolume.testOk(volume: volume == null ? '-' : Eiscp.displayVolume(volume)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: Text(t.receiverVolume.title),
      children: [
        SettingSwitchTile(
          pref: SettingsService.receiverVolumeEnabled,
          icon: Symbols.volume_up_rounded,
          title: t.receiverVolume.enable,
          subtitle: t.receiverVolume.enableHint,
        ),
        SettingNavigationTile(
          icon: Symbols.lan_rounded,
          title: t.receiverVolume.address,
          subtitle: _address.isEmpty ? t.receiverVolume.addressNotSet : _address,
          onTap: _editAddress,
        ),
        SettingNumberTile(
          pref: SettingsService.receiverPort,
          icon: Symbols.settings_ethernet_rounded,
          title: t.receiverVolume.port,
          subtitleBuilder: (value) => '$value',
          labelText: t.receiverVolume.port,
          suffixText: '',
        ),
        SettingNumberTile(
          pref: SettingsService.receiverMaxVolume,
          icon: Symbols.volume_up_rounded,
          title: t.receiverVolume.maxVolume,
          subtitleBuilder: (value) => t.receiverVolume.maxVolumeHint(volume: '$value'),
          labelText: t.receiverVolume.maxVolume,
          suffixText: '',
        ),
        SettingNavigationTile(
          icon: Symbols.search_rounded,
          title: t.receiverVolume.find,
          subtitle: _searching ? t.receiverVolume.searching : t.receiverVolume.findHint,
          trailingIcon: _searching ? Symbols.hourglass_top_rounded : Symbols.chevron_right_rounded,
          onTap: _find,
        ),
        if (_address.isNotEmpty)
          SettingNavigationTile(
            icon: Symbols.network_check_rounded,
            title: t.receiverVolume.test,
            subtitle: t.receiverVolume.testHint,
            trailingIcon: _testing ? Symbols.hourglass_top_rounded : Symbols.chevron_right_rounded,
            onTap: _test,
          ),
      ],
    );
  }
}
