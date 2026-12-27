import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plezy/i18n/strings.g.dart';
import 'package:plezy/services/calibration/calibration_math.dart';
import 'package:plezy/services/calibration/calibration_meter.dart';
import 'package:plezy/services/calibration/calibration_patches.dart';
import 'package:plezy/services/calibration/calibration_run.dart';
import 'package:plezy/services/calibration/calibration_store.dart';
import 'package:plezy/services/picture_tuning/picture_tuning_presets.dart';

/// A meter that returns [reads] in order, then repeats the last one.
class _SequenceMeter extends CalibrationMeter {
  _SequenceMeter(this.reads);

  final List<Xyz> reads;
  int count = 0;

  @override
  String get name => 'sequence';

  @override
  Future<Xyz> read() async => reads[math.min(count++, reads.length - 1)];
}

class _RecordingDisplay implements PatchDisplay {
  final shown = <(String, double)>[];

  @override
  Future<void> show(CalibrationPatch patch, double windowPercent) async => shown.add((patch.id, windowPercent));
}

/// Reads the pixel at (x, y) back out of an 8-bit RGB PNG written by
/// [encodePatchPng].
List<int> _pixel(Uint8List png, int x, int y) {
  final data = ByteData.sublistView(png);
  var offset = 8;
  late int width;
  final idat = BytesBuilder();
  while (offset < png.length) {
    final length = data.getUint32(offset);
    final type = String.fromCharCodes(png.sublist(offset + 4, offset + 8));
    final body = png.sublist(offset + 8, offset + 8 + length);
    if (type == 'IHDR') width = ByteData.sublistView(body).getUint32(0);
    if (type == 'IDAT') idat.add(body);
    offset += 12 + length;
  }
  final raw = ZLibCodec().decode(idat.toBytes());
  final stride = width * 3 + 1;
  final o = y * stride + 1 + x * 3;
  return raw.sublist(o, o + 3);
}

void main() {
  group('patches', () {
    test('every set has white, black and the three primaries, with unique ids', () {
      for (final set in PatchSet.values) {
        final ids = set.patches.map((p) => p.id).toList();
        expect(ids.toSet(), hasLength(ids.length), reason: set.name);
        expect(ids, containsAll(['grey100', 'grey0', 'red', 'green', 'blue']), reason: set.name);
      }
      expect(PatchSet.full.patches.length, greaterThan(PatchSet.quick.patches.length));
    });

    test('the PNG is black around a centred window of the patch colour', () {
      final png = encodePatchPng(codes: const [200, 100, 50], windowPercent: 25, width: 64, height: 36);
      expect(png.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      expect(_pixel(png, 32, 18), [200, 100, 50]);
      expect(_pixel(png, 1, 1), [0, 0, 0]);
      expect(_pixel(png, 63, 35), [0, 0, 0]);
      final full = encodePatchPng(codes: const [9, 9, 9], windowPercent: 100, width: 16, height: 9);
      expect(_pixel(full, 0, 0), [9, 9, 9]);
    });

    test('the surround keeps the frame at the same average light for every patch', () {
      double lin(int code) => math.pow(code / 255, 2.4).toDouble();
      double frameAverage(List<int> codes, double window, int surround) {
        final w = window / 100;
        final lp = rec709Luma[0] * lin(codes[0]) + rec709Luma[1] * lin(codes[1]) + rec709Luma[2] * lin(codes[2]);
        return w * lp + (1 - w) * lin(surround);
      }

      // Black window: all the light comes from the surround.
      expect(constantLightSurround(codes: const [0, 0, 0], windowPercent: 25, gamma: 2.4), 147);
      // A mid grey and the colours stay balanced at 20%.
      for (final codes in const [
        [0, 0, 0],
        [128, 128, 128],
        [255, 0, 0],
        [0, 0, 255],
        [90, 140, 60],
      ]) {
        final grey = constantLightSurround(codes: codes, windowPercent: 25, gamma: 2.4);
        expect(frameAverage(codes, 25, grey), closeTo(patchAverageLight, 0.005), reason: '$codes');
      }
      // Brighter than the average: the surround goes black and stays there.
      expect(constantLightSurround(codes: const [255, 255, 255], windowPercent: 25, gamma: 2.4), 0);
      // A full-screen patch has no surround.
      expect(constantLightSurround(codes: const [0, 0, 0], windowPercent: 100, gamma: 2.4), 0);
      // BT.2020 weights a pure green less than BT.709 does, so its surround is brighter.
      final g709 = constantLightSurround(codes: const [0, 255, 0], windowPercent: 10, gamma: 2.4);
      final g2020 = constantLightSurround(
        codes: const [0, 255, 0],
        windowPercent: 10,
        gamma: 2.4,
        lumaWeights: rec2020Luma,
      );
      expect(g2020, greaterThan(g709));
    });

    test('the PNG surround is the given grey', () {
      final png = encodePatchPng(codes: const [200, 100, 50], windowPercent: 25, surround: 147, width: 64, height: 36);
      expect(_pixel(png, 32, 18), [200, 100, 50]);
      expect(_pixel(png, 1, 1), [147, 147, 147]);
      expect(_pixel(png, 63, 35), [147, 147, 147]);
    });
  });

  group('spotread', () {
    test('reads XYZ from a result line', () {
      final xyz = parseSpotreadXyz(
        ' Result is XYZ: 95.142347 100.000000 108.723491, Yxy: 100.000000 0.312700 0.329000',
      );
      expect(xyz!.y, 100);
      expect(xyz.x, closeTo(95.142347, 1e-9));
      expect(parseSpotreadXyz('Instrument initialisation failed'), isNull);
    });

    test('lists the meters from the usage text', () {
      const usage = '''
 -c listno            Set communication port from the following list (default 1)
    1 = 'usb:/bus2/dev3 (X-Rite i1 DisplayPro, ColorMunki Display)'
    2 = 'COM1'
 -t                   Use transmission measurement mode''';
      // COM1 is a bare serial port with no instrument; the meter keeps its own port number.
      expect(parseSpotreadMeters(usage), [const SpotreadPort(1, 'X-Rite i1 DisplayPro, ColorMunki Display')]);
      expect(parseSpotreadMeters("    1 = 'COM1'\n    2 = 'usb:/bus0/dev1 (i1 Display)'"), [
        const SpotreadPort(2, 'i1 Display'),
      ]);
    });

    test('a meter runs spotread once per reading and fails with its last line', () async {
      final calls = <List<String>>[];
      var answer = 'Result is XYZ: 1 2 3, Yxy: 2 0.1 0.2';
      final tools = ArgyllTools(
        rootDirectory: () async => Directory.systemTemp,
        run: (exe, args) async {
          calls.add(args);
          return ProcessResult(1, 0, answer, '');
        },
      );
      final meter = tools.meter(const SpotreadPort(2, 'i1'));
      expect((await meter.read()).y, 2);
      expect(calls.single, containsAllInOrder(['-e', '-x', '-O', '-c', '2']));
      answer = 'Diagnostic: Unknown, inappropriate or no instrument detected\nusage: spotread [-options] [logfile]\n';
      await expectLater(
        meter.read(),
        throwsA(
          isA<MeterException>().having((e) => e.message, 'message', 'Unknown, inappropriate or no instrument detected'),
        ),
      );
    });

    test('a download that does not match the pinned checksum is refused and removed', () async {
      final root = await Directory.systemTemp.createTemp('argyll-test-');
      addTearDown(() => root.delete(recursive: true));
      final tools = ArgyllTools(
        rootDirectory: () async => root,
        clientFactory: () => MockClient((_) async => http.Response.bytes(utf8.encode('not argyll'), 200)),
      );
      await expectLater(tools.install(), throwsA(isA<MeterException>()));
      expect(await tools.isInstalled(), isFalse);
      final left = root.listSync(recursive: true).whereType<File>().toList();
      expect(left, isEmpty);
    });

    test('a download refused by the certificate check says Windows needs updating', () async {
      final root = await Directory.systemTemp.createTemp('argyll-test-');
      addTearDown(() => root.delete(recursive: true));
      final tools = ArgyllTools(
        rootDirectory: () async => root,
        clientFactory: () => MockClient((_) async => throw const HandshakeException('CERTIFICATE_VERIFY_FAILED')),
      );
      await expectLater(
        tools.install(),
        throwsA(isA<MeterException>().having((e) => e.message, 'message', t.calibration.certificates)),
      );
      expect(await tools.isInstalled(), isFalse);
    });
  });

  group('runner', () {
    test('the aim check picks the smallest window that fills the meter', () {
      expect(pickWindow({10: 90, 18: 95, 25: 99, 50: 100, 100: 100}), 25);
      expect(pickWindow({10: 100, 100: 100}), 10);
      expect(readingsSteady([100, 101, 99.5]), isTrue);
      expect(readingsSteady([100, 110, 95]), isFalse);
    });

    test('a quick run, then a verify with the correction, brings the greys to target', () async {
      final meter = SimulatedMeter(delay: Duration.zero);
      final display = _RecordingDisplay();
      final runner = CalibrationRunner(meter: meter, display: display, settle: Duration.zero);
      final aim = await runner.aimCheck();
      expect(aim.windowPercent, 25);
      expect(aim.passed, isTrue);

      const target = CalibrationTarget();
      final patches = PatchSet.quick.patches;
      final progress = <int>[];
      final readings = await runner.measure(patches, 25, onProgress: (p) => progress.add(p.index));
      expect(progress, List.generate(patches.length, (i) => i));
      expect(display.shown.last, ('yellow', 25.0));

      final model = fitDisplay(patches, readings)!;
      final before = CalibrationReport.evaluate(patches, readings, target)!;
      expect(before.averageGreyError, greaterThan(1.5));

      final white = model.maxD65White;
      final verify = CalibrationRunner(meter: meter, display: display, settle: Duration.zero)
        ..appliedCorrection = (rgb) => correctSignal(model, target, rgb, white: white);
      final after = CalibrationReport.evaluate(
        PatchSet.verify.patches,
        await verify.measure(PatchSet.verify.patches, 25),
        target,
      )!;
      expect(after.averageGreyError, lessThan(1.0));
      expect(after.averageGreyError, lessThan(before.averageGreyError));
      expect(after.greys.map((g) => g.percent), containsAll([10, 50, 90]));
    });

    test('the full set fits each channel from its own ramp', () async {
      final runner = CalibrationRunner(
        meter: SimulatedMeter(delay: Duration.zero),
        display: _RecordingDisplay(),
        settle: Duration.zero,
      );
      final patches = PatchSet.full.patches;
      final readings = await runner.measure(patches, 25);
      final model = fitDisplay(patches, readings)!;
      // The simulated screen's red channel runs at gamma 2.15.
      expect(model.curves[0].forward(0.5), closeTo(0.225, 0.01));
    });

    test('cancel stops the run before the next reading', () async {
      final display = _RecordingDisplay();
      final runner = CalibrationRunner(
        meter: SimulatedMeter(delay: Duration.zero),
        display: display,
        settle: Duration.zero,
      );
      final run = runner.measure(
        PatchSet.full.patches,
        25,
        onProgress: (p) {
          if (p.index == 3) runner.cancel();
        },
      );
      await expectLater(run, throwsA(isA<CalibrationCancelled>()));
      expect(display.shown.length, lessThan(5));
    });
  });

  test('grid patches are read once when asked, every other patch still twice (Amendment 13)', () async {
    final meter = _SequenceMeter([Xyz.fromxyY(d65x, d65y, 50)]);
    final runner = CalibrationRunner(
      meter: meter,
      display: _RecordingDisplay(),
      settle: Duration.zero,
      singleReadGrid: true,
    );
    final grid = gridPatches(5).take(3).toList();
    await runner.measure([...grid, PatchSet.quick.patches.first], 25);
    expect(meter.count, 3 + 2);
    expect(CalibrationRunner.projectorSettle, const Duration(seconds: 1));
    expect(PatchSet.map7.estimate, lessThan(const Duration(minutes: 70)));
    expect(PatchSet.map6.estimate, lessThan(const Duration(minutes: 45)));
  });

  test('a run read in two parts counts its progress through the whole run (Amendment 18)', () async {
    final runner = CalibrationRunner(
      meter: _SequenceMeter([Xyz.fromxyY(d65x, d65y, 50)]),
      display: _RecordingDisplay(),
      settle: Duration.zero,
      singleReadGrid: true,
    );
    final seen = <(int, int)>[];
    final grid = gridPatches(5).take(3).toList();
    await runner.measure(grid, 25, done: 10, total: 13, onProgress: (p) => seen.add((p.index, p.count)));
    expect(seen, [(10, 13), (11, 13), (12, 13)]);
  });

  group('two readings per patch (Amendment 5)', () {
    final white = Xyz.fromxyY(d65x, d65y, 100);
    test('readings agree within 2% luminance and 0.003 in x and y', () {
      expect(readingsAgree(white, Xyz.fromxyY(d65x, d65y, 101.5)), isTrue);
      expect(readingsAgree(white, Xyz.fromxyY(d65x, d65y, 103)), isFalse);
      expect(readingsAgree(white, Xyz.fromxyY(d65x + 0.004, d65y, 100)), isFalse);
      // Dark patches: 0.05 cd/m² slack and no chromaticity check.
      expect(readingsAgree(Xyz.fromxyY(0.3, 0.3, 0.10), Xyz.fromxyY(0.4, 0.4, 0.14)), isTrue);
    });

    test('two agreeing reads stop there and keep their mean', () async {
      final meter = _SequenceMeter([white, Xyz.fromxyY(d65x, d65y, 101)]);
      final logs = <String>[];
      final runner = CalibrationRunner(
        meter: meter,
        display: _RecordingDisplay(),
        settle: Duration.zero,
        log: logs.add,
      );
      final out = await runner.measure([PatchSet.quick.patches.first], 25);
      expect(meter.count, 2);
      expect(out.values.single.y, closeTo(100.5, 1e-9));
      expect(logs, hasLength(2));
      expect(logs.first, contains('grey100'));
    });

    test('a stray first read is replaced by two that agree', () async {
      final meter = _SequenceMeter([Xyz.fromxyY(d65x, d65y, 20), white, Xyz.fromxyY(d65x, d65y, 100.5)]);
      final runner = CalibrationRunner(meter: meter, display: _RecordingDisplay(), settle: Duration.zero);
      final out = await runner.measure([PatchSet.quick.patches.first], 25);
      expect(meter.count, 3);
      expect(out.values.single.y, closeTo(100.25, 1e-9));
    });

    test('after a mode change the white patch is read until three readings agree within 1% (PLAN_SHA_105)', () async {
      final meter = _SequenceMeter([
        for (final y in [60.0, 80.0, 95.0, 100.0, 100.4, 99.8]) Xyz.fromxyY(d65x, d65y, y),
      ]);
      var now = DateTime.utc(2026, 12, 23);
      final runner = CalibrationRunner(meter: meter, display: _RecordingDisplay(), settle: Duration.zero);
      final settle = await runner.waitUntilSteady(
        25,
        interval: Duration.zero,
        clock: () => now = now.add(const Duration(seconds: 3)),
      );
      expect(settle.settled, isTrue);
      expect(meter.count, 6);
      expect(settle.luminance, closeTo(100.07, 0.01));
    });

    test('a picture that never settles stops at the time limit, measured anyway', () async {
      var y = 10.0;
      final meter = _SequenceMeter([for (var i = 0; i < 100; i++) Xyz.fromxyY(d65x, d65y, y += 5)]);
      var now = DateTime.utc(2026, 12, 23);
      final runner = CalibrationRunner(meter: meter, display: _RecordingDisplay(), settle: Duration.zero);
      final settle = await runner.waitUntilSteady(
        25,
        interval: Duration.zero,
        maxWait: const Duration(seconds: 30),
        clock: () => now = now.add(const Duration(seconds: 3)),
      );
      expect(settle.settled, isFalse);
      expect(settle.elapsed, greaterThanOrEqualTo(const Duration(seconds: 30)));
    });

    test('readings that never agree keep the median, logged', () async {
      final meter = _SequenceMeter([
        Xyz.fromxyY(d65x, d65y, 20),
        Xyz.fromxyY(d65x, d65y, 100),
        Xyz.fromxyY(d65x, d65y, 60),
      ]);
      final logs = <String>[];
      final runner = CalibrationRunner(
        meter: meter,
        display: _RecordingDisplay(),
        settle: Duration.zero,
        log: logs.add,
      );
      final out = await runner.measure([PatchSet.quick.patches.first], 25);
      expect(meter.count, 3);
      expect(out.values.single.y, closeTo(60, 1e-9));
      expect(logs.last, contains('never agreed'));
    });
  });

  group('store', () {
    test('a calibration gives peak, contrast, colours, gamma and the LUT', () {
      final values = calibrationValues(
        target: const CalibrationTarget(primaries: CalibrationPrimaries.bt2020),
        white: 108.4,
        black: 0.026,
        lutPath: r'C:\lut.cube',
      );
      expect(values['target-peak'], '108');
      expect(values['target-contrast'], '4169');
      expect(values['target-prim'], 'bt.2020');
      expect(values['target-trc'], 'gamma2.4');
      expect(values['target-lut'], r'C:\lut.cube');
    });

    test('contrast is inf when black reads as nothing', () {
      expect(contrastValue(100, 0), 'inf');
      expect(contrastValue(100, 0.05), '2000');
    });

    test('the summary survives JSON', () {
      final summary = CalibrationSummary(
        date: DateTime.utc(2026, 12, 22, 1),
        meter: 'i1',
        target: 'bt709|gamma24',
        white: 101.2,
        black: 0.05,
        averageError: 0.4,
        lutPath: 'x.cube',
        preset: 'Theater',
      );
      final back = CalibrationSummary.fromJson(jsonDecode(jsonEncode(summary.toJson())))!;
      expect(back.date, summary.date);
      expect(back.white, 101.2);
      expect(back.preset, 'Theater');
      expect(CalibrationSummary.fromJson('nope'), isNull);
    });
  });

  test('"Save for this film" keeps only what differs from the preset, never a LUT (Amendment 6)', () {
    final preset = {
      'target-peak': '141',
      'target-lut': 'C:/luts/a.cube',
      'target-prim': 'bt.709',
      'tone-mapping': 'spline',
    };
    final edits = {...preset, 'target-peak': '50', 'target-lut': 'C:/luts/b.cube', 'hdr-contrast-recovery': '0.3'};
    expect(filmValuesToKeep(edits, preset), {'target-peak': '50', 'hdr-contrast-recovery': '0.3'});
    expect(filmValuesToKeep(preset, preset), isEmpty);
  });
}
