import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart' hide ProductionFilter;
import 'package:plezy/utils/app_logger.dart';
import 'package:plezy/utils/flight_recorder.dart';

// local/plans/flight-recorder.md (PLAN_SHA_89): detail is skipped normally and brought in when
// an error happens.
void main() {
  late Logger logger;
  late Directory tmp;

  setUp(() {
    MemoryLogOutput.clearLogs();
    FlightRecorder.resetForTesting();
    tmp = Directory.systemTemp.createTempSync('flight_recorder_');
    FlightRecorder.debugDirectory = tmp;
    logger = Logger(printer: MemoryAwareLogPrinter(SimplePrinter()), filter: ProductionFilter()..setLevel(Level.info));
  });

  tearDown(() {
    FlightRecorder.resetForTesting();
    FlightRecorder.debugDirectory = null;
    MemoryLogOutput.clearLogs();
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  List<String> messages() => MemoryLogOutput.getLogs().reversed.map((e) => e.message).toList();

  test('detail stays out of the log while nothing goes wrong', () {
    logger.d('opening file at 7170 s');
    logger.i('tuned Kaboom');
    expect(messages(), ['tuned Kaboom']);
  });

  test('an error brings in the skipped detail, just before it', () {
    logger.d('opening file at 7170 s');
    logger.i('tuned Kaboom');
    logger.d('decoder: hevc main10');
    logger.e('playback failed');

    expect(messages(), [
      'tuned Kaboom',
      'Flight recorder: 2 detail line(s) from before this error',
      '[recorded] opening file at 7170 s',
      '[recorded] decoder: hevc main10',
      'playback failed',
    ]);
  });

  test('each detail line is brought in once', () {
    logger.d('first detail');
    logger.e('error one');
    logger.e('error two');
    expect(messages().where((m) => m.contains('first detail')), hasLength(1));
    expect(messages().last, 'error two');
  });

  test('a file left by a run closed mid-open is read into the next log, then removed', () async {
    logger.d('seek to 7170 s');
    await FlightRecorder.persistNow();
    final file = File('${tmp.path}/${FlightRecorder.fileName}');
    expect(file.existsSync(), isTrue);

    // Next start: appLogger is the app's logger; swap in this test's.
    final previous = appLogger;
    appLogger = logger;
    addTearDown(() => appLogger = previous);
    await FlightRecorder.importLeftover();

    expect(file.existsSync(), isFalse);
    expect(messages().last, contains('the last run was closed while a video was opening'));
    expect(messages().last, contains('seek to 7170 s'));
  });

  test('no file, nothing imported', () async {
    await FlightRecorder.importLeftover();
    expect(messages(), isEmpty);
  });
}
