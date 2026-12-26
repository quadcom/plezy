/// Clearing saved display calibrations (PLAN_SHA_109: "some kind of way to clear
/// display calibration with a confirmation prompt"). The confirmation lives in
/// the calibration screen; this does the work.
library;

import 'dart:io';

import '../../utils/app_logger.dart';
import '../settings_service.dart';
import 'calibration_migration.dart';
import 'calibration_store.dart';

/// Whether there is anything to clear: a per-mode calibration or the summary
/// of an older one.
bool hasStoredCalibration(SettingsService settings) =>
    !settings.read(SettingsService.calibrationsByMode).isEmpty ||
    settings.read(SettingsService.lastCalibration) != null;

/// Removes the calibration for [mode] (a picture mode name, '' for the unnamed
/// one), or every calibration when [mode] is null: the per-mode entries, the
/// "last calibration" summary when it belongs to what was removed, and the
/// correction LUT and report files they point at. Returns how many files were
/// deleted.
Future<int> clearCalibrations(SettingsService settings, {String? mode}) async {
  // A calibration still inside the presets (written before PLAN_SHA_105) is
  // moved into the per-mode store first, so it is cleared too.
  await ensureCalibrationMigrated(settings);

  final stored = settings.read(SettingsService.calibrationsByMode);
  final last = settings.read(SettingsService.lastCalibration);
  final removed = <ModeCalibration>[
    for (final c in stored.ordered)
      if (mode == null || c.mode == mode) c,
  ];

  final paths = <String>{
    for (final c in removed) ...[c.summary.lutPath, ?c.reportPath],
  };
  final clearLast = last != null && (mode == null || removed.any((c) => c.summary.lutPath == last.lutPath));
  if (clearLast) paths.add(last.lutPath);
  // Never delete a file another kept calibration still uses.
  final kept = mode == null ? const ModeCalibrations() : stored.without(mode);
  for (final c in kept.ordered) {
    paths.remove(c.summary.lutPath);
    if (c.reportPath != null) paths.remove(c.reportPath);
  }

  var next = stored;
  for (final c in removed) {
    next = next.without(c.mode);
  }
  await settings.write(SettingsService.calibrationsByMode, mode == null ? ModeCalibrations.empty : next);
  if (clearLast) await settings.write(SettingsService.lastCalibration, null);

  var deleted = 0;
  for (final path in paths) {
    if (path.isEmpty) continue;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        deleted++;
      }
    } catch (e) {
      appLogger.w('Calibration: could not delete $path', error: e);
    }
  }
  appLogger.i(
    'Calibration: cleared ${mode == null ? 'all' : 'mode "$mode"'} '
    '(${removed.length} saved, summary ${clearLast ? 'cleared' : 'kept'}, $deleted files)',
  );
  return deleted;
}
