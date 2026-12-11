/// Where downloads go (local/plans/download-quality-and-folder.md, plan 85).
///
/// - Android: pick a storage root (phone storage, SD card); downloads go into a `Plezy`
///   folder there. Needs "All files access"; without it they stay inside the app.
/// - Windows, Mac, Linux: the first download asks for a folder with the system picker,
///   and that answer is kept.
/// - iPhone/iPad/Apple TV: unchanged (app storage only).
///
/// Changing the folder moves the downloads already on the device into it.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../i18n/strings.g.dart';
import '../../providers/download_provider.dart';
import '../../services/download_manager_service.dart' show DownloadMoveResult;
import '../../services/download_storage_service.dart';
import '../../services/file_picker_service.dart';
import '../../services/saf_storage_service.dart';
import '../../services/settings_service.dart';
import '../../services/storage_roots_service.dart';
import '../../utils/app_logger.dart';
import '../../utils/dialogs.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/background_download_warning_banner.dart';

bool get _isDesktop => Platform.isWindows || Platform.isMacOS || Platform.isLinux;

/// Call before starting a download from the UI. Asks where downloads go the first time
/// only. Returns false when the user backed out of a required choice (desktop picker
/// cancelled), and the download should not start.
Future<bool> ensureDownloadFolderChosen(BuildContext context) async {
  if (!Platform.isAndroid && !_isDesktop) return true;
  final settings = await SettingsService.getInstance();
  if (settings.read(SettingsService.downloadFolderAsked)) return true;
  if (settings.read(SettingsService.customDownloadPath) != null) {
    // Chosen before this prompt existed: keep it, never ask.
    await settings.write(SettingsService.downloadFolderAsked, true);
    return true;
  }
  if (!context.mounted) return false;

  if (_isDesktop) {
    // Adrian 2026-12-11: Windows and Mac ask where to save before the first download starts.
    final chosen = await chooseDesktopDownloadFolder(context);
    if (chosen) await settings.write(SettingsService.downloadFolderAsked, true);
    return chosen;
  }

  final roots = await StorageRootsService.instance.roots();
  if (roots.isEmpty) {
    // Android 10 or older: no Plezy folder possible, keep app storage.
    await settings.write(SettingsService.downloadFolderAsked, true);
    return true;
  }
  if (!context.mounted) return false;
  await chooseAndroidDownloadFolder(context, roots: roots, includeOtherFolder: false);
  // Whatever was picked (or nothing), the download goes ahead and the question is not repeated;
  // Settings > Downloads > Download location changes it later.
  await settings.write(SettingsService.downloadFolderAsked, true);
  return true;
}

sealed class _AndroidChoice {
  const _AndroidChoice();
}

class _RootChoice extends _AndroidChoice {
  final StorageRoot root;
  const _RootChoice(this.root);
}

class _InsideAppChoice extends _AndroidChoice {
  const _InsideAppChoice();
}

class _OtherFolderChoice extends _AndroidChoice {
  const _OtherFolderChoice();
}

/// Android chooser: one row per storage root ("Plezy folder on SD card"), plus
/// "Inside the app" and, from Settings, "Choose another folder" (the system picker).
/// Returns true when the location changed.
Future<bool> chooseAndroidDownloadFolder(
  BuildContext context, {
  List<StorageRoot>? roots,
  bool includeOtherFolder = true,
}) async {
  final available = roots ?? await StorageRootsService.instance.roots();
  if (!context.mounted) return false;
  final choice = await showOptionPickerDialog<_AndroidChoice>(
    context,
    title: t.settings.downloadFolderTitle,
    options: [
      for (final root in available)
        (
          icon: root.removable ? Symbols.sd_card_rounded : Symbols.smartphone_rounded,
          label: t.settings.downloadFolderPlezyOn(name: root.label),
          value: _RootChoice(root),
        ),
      (icon: Symbols.lock_rounded, label: t.settings.downloadFolderInsideApp, value: const _InsideAppChoice()),
      if (includeOtherFolder && SafStorageService.instance.supportsDirectoryPicker)
        (
          icon: Symbols.folder_open_rounded,
          label: t.settings.downloadFolderChooseOther,
          value: const _OtherFolderChoice(),
        ),
    ],
  );
  if (choice == null || !context.mounted) return false;

  switch (choice) {
    case _InsideAppChoice():
      if (DownloadStorageService.instance.isUsingCustomPath()) {
        return _moveTo(context, null);
      }
      return false;
    case _OtherFolderChoice():
      final uri = await SafStorageService.instance.pickDirectory();
      if (uri == null || !context.mounted) return false;
      await context.read<DownloadProvider>().setDownloadLocation(path: uri, pathType: 'saf');
      if (context.mounted) showSuccessSnackBar(context, t.settings.downloadLocationChanged);
      return true;
    case _RootChoice(:final root):
      final target = await _resolveRootFolder(context, root);
      if (target == null || !context.mounted) return false;
      return _moveTo(context, target);
  }
}

/// The folder to use on [root]: `<root>/Plezy` with All files access, else that storage's
/// app folder (`Android/data/<app>/files/Plezy`) when the root cannot be written, else null
/// (downloads stay where they are).
Future<String?> _resolveRootFolder(BuildContext context, StorageRoot root) async {
  final service = StorageRootsService.instance;
  if (!await service.hasAllFilesAccess()) {
    if (!context.mounted) return null;
    final go = await showConfirmDialog(
      context,
      title: t.settings.downloadFolderNeedsAccessTitle,
      message: t.settings.downloadFolderNeedsAccess,
      confirmText: t.settings.downloadFolderOpenSettings,
    );
    if (!go) return null;
    final resumed = _nextResume();
    final opened = await service.openAllFilesAccessSettings();
    if (opened) await resumed;
    if (!await service.hasAllFilesAccess()) {
      if (context.mounted) showErrorSnackBar(context, t.settings.downloadFolderNoAccess);
      return null;
    }
  }

  final storage = DownloadStorageService.instance;
  final plezy = Directory(root.plezyFolder);
  if (await storage.isDirectoryWritable(plezy)) {
    await _hideFromGallery(plezy);
    return plezy.path;
  }
  // Some SD cards stay read-only to apps even with All files access.
  final appFolder = await service.appFolderOnRoot(root.path);
  if (appFolder == null) {
    if (context.mounted) showErrorSnackBar(context, t.settings.downloadLocationInvalid);
    return null;
  }
  final fallback = Directory(p.join(appFolder, StorageRootsService.plezyFolderName));
  if (!await storage.isDirectoryWritable(fallback)) {
    if (context.mounted) showErrorSnackBar(context, t.settings.downloadLocationInvalid);
    return null;
  }
  if (context.mounted) showAppSnackBar(context, t.settings.downloadFolderAppFolder);
  return fallback.path;
}

/// A `.nomedia` file keeps the downloaded films out of the phone's gallery and photo apps;
/// the Files app still shows them.
Future<void> _hideFromGallery(Directory folder) async {
  try {
    final marker = File(p.join(folder.path, '.nomedia'));
    if (!await marker.exists()) await marker.create();
  } catch (e) {
    appLogger.w('Could not write .nomedia in ${folder.path}', error: e);
  }
}

Future<void> _nextResume() {
  final completer = Completer<void>();
  late final AppLifecycleListener listener;
  listener = AppLifecycleListener(
    onResume: () {
      listener.dispose();
      if (!completer.isCompleted) completer.complete();
    },
  );
  return completer.future.timeout(
    const Duration(minutes: 10),
    onTimeout: () {
      listener.dispose();
    },
  );
}

/// Desktop: the system folder picker. Returns true when a folder was chosen and set.
///
/// [writableChecker] replaces the real write test (settings screen test hook). Its errors
/// propagate, so the caller's settings feedback reports them.
Future<bool> chooseDesktopDownloadFolder(
  BuildContext context, {
  Future<bool> Function(Directory directory)? writableChecker,
}) async {
  final selected = await FilePickerService.instance.getDirectoryPath(dialogTitle: t.settings.downloadFolderPickTitle);
  if (selected == null || !context.mounted) return false;
  final checker = writableChecker ?? DownloadStorageService.instance.isDirectoryWritable;
  if (!await checker(Directory(selected))) {
    if (context.mounted) showErrorSnackBar(context, t.settings.downloadLocationInvalid);
    return false;
  }
  if (!context.mounted) return false;
  return _moveTo(context, selected);
}

/// Set the folder and move existing downloads, with a "moving" note while it runs.
Future<bool> _moveTo(BuildContext context, String? folder) async {
  final provider = context.read<DownloadProvider>();
  showAppSnackBar(context, t.settings.downloadFolderMoving);
  final DownloadMoveResult result;
  try {
    result = await provider.changeDownloadFolder(folder);
  } catch (e, st) {
    appLogger.e('Changing the download folder failed', error: e, stackTrace: st);
    if (context.mounted) showErrorSnackBar(context, t.settings.downloadLocationInvalid);
    return false;
  }
  if (!context.mounted) return true;
  final shown = folder ?? (await DownloadStorageService.instance.getDownloadsDirectory()).path;
  if (!context.mounted) return true;
  if (result.failed > 0) {
    showErrorSnackBar(context, t.settings.downloadFolderMoveFailed(count: result.failed));
  } else if (result.leftBehind > 0) {
    showAppSnackBar(context, t.settings.downloadFolderLeftBehind(count: result.leftBehind));
  } else {
    showSuccessSnackBar(context, t.settings.downloadFolderMoved(path: shown));
  }
  return true;
}

/// The gate every Download button goes through: where downloads go (first time only),
/// then the background-download warning.
Future<bool> confirmDownloadStart(BuildContext context) async {
  if (!await ensureDownloadFolderChosen(context) || !context.mounted) return false;
  return confirmBackgroundDownloadRestrictions(context);
}
