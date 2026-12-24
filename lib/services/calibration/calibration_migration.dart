import '../../utils/app_logger.dart';
import '../settings_service.dart';
import 'calibration_store.dart';

/// Moves a calibration written into the presets before PLAN_SHA_105 into the
/// per-mode store (as the unnamed mode, which applies only while no picture
/// mode is known). Safe to call often: it does nothing once moved.
Future<void> ensureCalibrationMigrated(SettingsService settings) async {
  final moved = migrateLegacyCalibration(
    presets: settings.read(SettingsService.pictureTuningPresets),
    calibrations: settings.read(SettingsService.calibrationsByMode),
    last: settings.read(SettingsService.lastCalibration),
  );
  if (moved == null) return;
  await settings.write(SettingsService.calibrationsByMode, moved.calibrations);
  await settings.write(SettingsService.pictureTuningPresets, moved.presets);
  appLogger.i('Calibration: moved the preset calibration to the per-mode store (unnamed mode)');
}
