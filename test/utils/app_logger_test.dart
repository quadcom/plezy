import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:plezy/utils/app_logger.dart';
import 'package:plezy/utils/log_redaction_manager.dart';

void main() {
  late MemoryAwareLogPrinter printer;

  setUp(() {
    MemoryLogOutput.clearLogs();
    LogRedactionManager.clearTrackedValues();
    printer = MemoryAwareLogPrinter(SimplePrinter());
  });

  tearDown(() {
    MemoryLogOutput.clearLogs();
    LogRedactionManager.clearTrackedValues();
  });

  // Adrian, 2026-12-17: "Log files don't need to be sanitized." Logs keep every field as
  // written (local/plans/player-log-flood.md, PLAN_SHA_88); redacting each line froze the
  // Greatroom streamer during a player error flood.
  test('stores and renders message, error and stack trace as written', () {
    const token = 'message.value-_/+~==';
    final stackTrace = StackTrace.fromString('#0 connect (Authorization: Bearer stack.value)\n#1 retry');

    final rendered = printer
        .log(
          LogEvent(
            Level.error,
            'connect operation Authorization: Bearer $token status=pending',
            error: 'request failed {"password":"password.value","status":401}',
            stackTrace: stackTrace,
          ),
        )
        .join('\n');
    final stored = MemoryLogOutput.getLogs().single;

    expect(rendered, contains('Authorization: Bearer $token'));
    expect(stored.message, 'connect operation Authorization: Bearer $token status=pending');
    expect(stored.error, 'request failed {"password":"password.value","status":401}');
    expect(stored.stackTrace.toString(), contains('Bearer stack.value'));
  });

  test('registered tokens are not redacted in logs either', () {
    const registeredToken = 'registered-token-sentinel';
    LogRedactionManager.registerToken(registeredToken);

    final rendered = MemoryAwareLogPrinter(
      _FieldRenderingPrinter(),
    ).log(LogEvent(Level.warning, 'operation=refresh credential=$registeredToken status=starting')).join('\n');

    expect(rendered, contains(registeredToken));
    expect(MemoryLogOutput.getLogs().single.message, contains(registeredToken));
    // The redaction itself still works for the text that leaves the log (on-screen errors).
    expect(LogRedactionManager.redact('credential=$registeredToken'), isNot(contains(registeredToken)));
  });
}

class _FieldRenderingPrinter extends LogPrinter {
  @override
  List<String> log(LogEvent event) {
    return ['${event.message}\n${event.error}\n${event.stackTrace}'];
  }
}
