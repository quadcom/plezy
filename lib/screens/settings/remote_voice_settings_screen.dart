import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../i18n/strings.g.dart';
import '../../services/settings_service.dart';
import '../../services/voice/speech_download.dart';
import '../../services/voice/speech_engine.dart';
import '../../utils/dialogs.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/setting_tile.dart';
import '../../widgets/settings_page.dart';
import 'settings_utils.dart';

/// Windows: speech for the Google TV remote's mic (PLAN_SHA_94 option B).
/// Plezy's own speech engine (download, remove, model) and an optional
/// address of another whisper.cpp server.
class RemoteVoiceSettingsScreen extends StatefulWidget {
  /// Tests swap in an engine with fake downloads.
  final ManagedSpeechEngine? engine;

  const RemoteVoiceSettingsScreen({super.key, this.engine});

  @override
  State<RemoteVoiceSettingsScreen> createState() => _RemoteVoiceSettingsScreenState();
}

class _RemoteVoiceSettingsScreenState extends State<RemoteVoiceSettingsScreen> {
  ManagedSpeechEngine get _engine => widget.engine ?? ManagedSpeechEngine.instance;
  SettingsService get _settings => SettingsService.instance;
  int _toDownload = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final model = _settings.read(SettingsService.voiceSpeechModel);
    await _engine.refresh(model);
    final toDownload = await _engine.bytesToDownload(model);
    if (mounted) setState(() => _toDownload = toDownload);
  }

  bool get _customServer => _settings.read(SettingsService.voiceSpeechServer).trim().isNotEmpty;

  String _engineSubtitle(SpeechEngineStatus status) {
    if (_customServer) return t.remoteVoice.engineNotUsed;
    return switch (status.state) {
      SpeechEngineState.notInstalled => t.remoteVoice.engineNotDownloaded(size: (_toDownload / 1000000).round()),
      SpeechEngineState.downloading => t.remoteVoice.engineDownloading(percent: (status.progress * 100).floor()),
      SpeechEngineState.installed => t.remoteVoice.engineReady,
      SpeechEngineState.starting => t.remoteVoice.engineStarting,
      SpeechEngineState.running => t.remoteVoice.engineRunning,
      SpeechEngineState.failed => switch (status.problem) {
        SpeechEngineProblem.certificates => t.remoteVoice.engineCertificates,
        SpeechEngineProblem.vcRuntime => t.remoteVoice.engineNeedsRuntime,
        null => t.remoteVoice.engineFailed,
      },
    };
  }

  Future<void> _onEngineTap(SpeechEngineStatus status) async {
    final model = _settings.read(SettingsService.voiceSpeechModel);
    switch (status.state) {
      case SpeechEngineState.downloading || SpeechEngineState.starting:
        return;
      case SpeechEngineState.notInstalled || SpeechEngineState.failed:
        try {
          await _engine.install(model);
        } on SpeechEngineException {
          if (mounted) {
            final certificates = _engine.status.value.problem == SpeechEngineProblem.certificates;
            showErrorSnackBar(context, certificates ? t.remoteVoice.engineCertificates : t.remoteVoice.downloadFailed);
          }
        }
        await _refresh();
      case SpeechEngineState.installed || SpeechEngineState.running:
        final confirmed = await showConfirmDialog(
          context,
          title: t.remoteVoice.removeTitle,
          message: t.remoteVoice.removeMessage,
          confirmText: t.common.delete,
          isDestructive: true,
        );
        if (!confirmed) return;
        await _engine.remove();
        await _refresh();
    }
  }

  Future<void> _editServer() async {
    final value = await showTextInputDialog(
      context,
      title: t.remoteVoice.server,
      labelText: t.common.url,
      hintText: t.remoteVoice.serverHint,
      initialValue: _settings.read(SettingsService.voiceSpeechServer),
      keyboardType: TextInputType.url,
      allowEmpty: true,
      validator: (text) {
        final trimmed = text.trim();
        if (trimmed.isEmpty) return null;
        final uri = Uri.tryParse(trimmed);
        final ok = uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
        return ok ? null : t.remoteVoice.serverInvalid;
      },
    );
    if (value == null) return;
    await _settings.write(SettingsService.voiceSpeechServer, value.trim());
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: Text(t.remoteVoice.title),
      children: [
        ValueListenableBuilder<SpeechEngineStatus>(
          valueListenable: _engine.status,
          builder: (context, status, _) => SettingNavigationTile(
            icon: Symbols.graphic_eq_rounded,
            title: t.remoteVoice.engine,
            subtitle: _engineSubtitle(status),
            trailingIcon: switch (status.state) {
              SpeechEngineState.notInstalled || SpeechEngineState.failed => Symbols.download_rounded,
              SpeechEngineState.installed || SpeechEngineState.running => Symbols.delete_rounded,
              _ => Symbols.hourglass_top_rounded,
            },
            onTap: () => _onEngineTap(status),
          ),
        ),
        SettingSelectionTile<SpeechModel>(
          pref: SettingsService.voiceSpeechModel,
          icon: Symbols.tune_rounded,
          title: t.remoteVoice.model,
          subtitleBuilder: _modelLabel,
          options: [
            for (final model in SpeechModel.values)
              DialogOption(value: model, title: _modelLabel(model), subtitle: _modelHint(model)),
          ],
          onAfterWrite: (_) async {
            // The next press loads the new model; drop the old one now.
            await _engine.stop();
            await _refresh();
          },
        ),
        SettingNavigationTile(
          icon: Symbols.dns_rounded,
          title: t.remoteVoice.server,
          subtitle: _customServer ? _settings.read(SettingsService.voiceSpeechServer) : t.remoteVoice.serverAutomatic,
          onTap: _editServer,
        ),
      ],
    );
  }

  String _modelLabel(SpeechModel model) => switch (model) {
    SpeechModel.standard => t.remoteVoice.modelStandard(size: model.download.megabytes),
    SpeechModel.accurate => t.remoteVoice.modelAccurate(size: model.download.megabytes),
  };

  String _modelHint(SpeechModel model) => switch (model) {
    SpeechModel.standard => t.remoteVoice.modelStandardHint,
    SpeechModel.accurate => t.remoteVoice.modelAccurateHint,
  };
}
