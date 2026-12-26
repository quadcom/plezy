import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/services/calibration/calibration_clear.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_store.dart';
import 'package:plezy/services/settings_service.dart';

import '../../test_helpers/prefs.dart';

/// PLAN_SHA_109: clearing saved display calibrations.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late SettingsService settings;

  String lut(String name) {
    final f = File('${dir.path}/$name')..writeAsStringSync('LUT');
    return f.path;
  }

  CalibrationSummary summary(String lutPath) => CalibrationSummary(
    date: DateTime.utc(2026, 12, 26),
    meter: 'i1',
    target: 'bt709|gamma24',
    white: 100,
    black: 0.05,
    averageError: 0.8,
    lutPath: lutPath,
    preset: 'Theater',
  );

  ModeCalibration calibration(String mode, String lutPath) => ModeCalibration(
    mode: mode,
    summary: summary(lutPath),
    values: calibrationValues(target: const CalibrationTarget(), white: 100, black: 0.05, lutPath: lutPath),
  );

  setUp(() async {
    resetSharedPreferencesForTest();
    SettingsService.resetForTesting();
    settings = await SettingsService.getInstance();
    dir = Directory.systemTemp.createTempSync('calclear');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('nothing stored: nothing to clear', () {
    expect(hasStoredCalibration(settings), isFalse);
  });

  test('clear one mode keeps the others and their files', () async {
    final ref = lut('ref.cube');
    final bright = lut('bright.cube');
    await settings.write(
      SettingsService.calibrationsByMode,
      ModeCalibrations.empty.withMode(calibration('Reference', ref)).withMode(calibration('Bright Cinema', bright)),
    );
    await settings.write(SettingsService.lastCalibration, summary(bright));

    final deleted = await clearCalibrations(settings, mode: 'Reference');

    expect(deleted, 1);
    expect(File(ref).existsSync(), isFalse);
    expect(File(bright).existsSync(), isTrue);
    final left = settings.read(SettingsService.calibrationsByMode);
    expect(left.forMode('Reference'), isNull);
    expect(left.forMode('Bright Cinema'), isNotNull);
    expect(settings.read(SettingsService.lastCalibration), isNotNull, reason: 'the summary belongs to the kept mode');
  });

  test('clear all empties the store, the summary and the files', () async {
    final ref = lut('ref.cube');
    final old = lut('old-desk.cube');
    await settings.write(
      SettingsService.calibrationsByMode,
      ModeCalibrations.empty.withMode(calibration('Reference', ref)),
    );
    await settings.write(SettingsService.lastCalibration, summary(old));
    expect(hasStoredCalibration(settings), isTrue);

    await clearCalibrations(settings);

    expect(settings.read(SettingsService.calibrationsByMode).isEmpty, isTrue);
    expect(settings.read(SettingsService.lastCalibration), isNull);
    expect(File(ref).existsSync(), isFalse);
    expect(File(old).existsSync(), isFalse);
    expect(hasStoredCalibration(settings), isFalse);
  });

  test('a summary alone (the theater PC\'s 12-22 desk-monitor run) can be cleared', () async {
    final old = lut('desk.cube');
    await settings.write(SettingsService.lastCalibration, summary(old));
    await clearCalibrations(settings);
    expect(settings.read(SettingsService.lastCalibration), isNull);
    expect(File(old).existsSync(), isFalse);
  });
}
