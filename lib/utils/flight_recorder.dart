import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_logger.dart';

/// The log's flight recorder (local/plans/flight-recorder.md, PLAN_SHA_89; Adrian, 2026-12-17:
/// "skip the log normally but if something causes an error we automatically kick in debug to
/// catch log data").
///
/// Every log call is kept here for [keep], detail included, even when the log's level drops it.
/// Nothing is formatted or written while things go well. When an error is logged,
/// [MemoryAwareLogPrinter] asks [takeUnlogged] for the detail the log skipped, and it goes into
/// the log just before the error.
///
/// A freeze cannot log anything (Android closes the app), so while a video opens ([armFor]) the
/// recent lines are also written to a file, at most every [persistEvery], as new lines come in
/// (no timer: nothing runs while nothing is logged). The window's end, or the player closing
/// normally ([disarm]), deletes the file; one still there at the next start ([importLeftover])
/// means the app was closed mid-open, and its lines go into the new log.
class FlightRecorder {
  FlightRecorder._();

  static const keep = Duration(minutes: 2);
  static const maxEntries = 3000;
  static const persistEvery = Duration(seconds: 3);
  static const fileName = 'flight-recorder.log';

  static final ListQueue<_Recorded> _recent = ListQueue<_Recorded>();

  static DateTime? _armedUntil;
  static DateTime? _lastWrite;
  static bool _writing = false;

  /// Test hook: where the file goes instead of the app's support folder.
  @visibleForTesting
  static Directory? debugDirectory;

  /// Called by the log's filter for every event; [logged] says whether the log keeps it.
  static void record(LogEvent event, {required bool logged}) {
    final now = DateTime.now();
    _recent.add(_Recorded(now, event.level, event.message, event.error, event.stackTrace, logged));
    while (_recent.length > maxEntries) {
      _recent.removeFirst();
    }
    final cutoff = now.subtract(keep);
    while (_recent.isNotEmpty && _recent.first.time.isBefore(cutoff)) {
      _recent.removeFirst();
    }
    final until = _armedUntil;
    if (until == null) return;
    if (now.isAfter(until)) {
      disarm();
    } else {
      final last = _lastWrite;
      if (last == null || now.difference(last) >= persistEvery) {
        _lastWrite = now;
        unawaited(persistNow());
      }
    }
  }

  /// The detail the log skipped in the last [keep], oldest first, as log entries; each is
  /// handed out once.
  static List<LogEntry> takeUnlogged() {
    final cutoff = DateTime.now().subtract(keep);
    final out = <LogEntry>[];
    for (final r in _recent) {
      if (r.logged || r.time.isBefore(cutoff)) continue;
      r.logged = true;
      out.add(r.toEntry());
    }
    return out;
  }

  /// Keep the recent lines on disk for [window] (a video is opening).
  static void armFor(Duration window) {
    final now = DateTime.now();
    final until = now.add(window);
    final current = _armedUntil;
    if (current == null || until.isAfter(current)) _armedUntil = until;
    _lastWrite = now;
    unawaited(persistNow());
  }

  /// The video opened and the player closed normally: no file is needed.
  static void disarm() {
    if (_armedUntil == null) return;
    _armedUntil = null;
    _lastWrite = null;
    unawaited(_deleteFile());
  }

  /// Write the recent lines to the file now.
  static Future<void> persistNow() async {
    if (_writing) return;
    _writing = true;
    try {
      final file = await _file();
      if (file == null) return;
      final text = _recent.map((r) => r.line()).join('\n');
      await file.parent.create(recursive: true);
      await file.writeAsString(text, flush: true);
    } catch (_) {
      // Best effort: the recorder never breaks the app.
    } finally {
      _writing = false;
    }
  }

  /// At start-up: a file left by a run that was closed while a video opened goes into the log.
  static Future<void> importLeftover() async {
    try {
      final file = await _file();
      if (file == null || !await file.exists()) return;
      final text = await file.readAsString();
      await file.delete();
      if (text.trim().isEmpty) return;
      appLogger.w(
        'Flight recorder: the last run was closed while a video was opening (a freeze or a crash). '
        'Its last log lines, detail included:\n$text',
      );
    } catch (_) {
      // Best effort.
    }
  }

  static Future<void> _deleteFile() async {
    try {
      final file = await _file();
      if (file != null && await file.exists()) await file.delete();
    } catch (_) {
      // Best effort.
    }
  }

  static Future<File?> _file() async {
    try {
      final dir = debugDirectory ?? Directory(p.join((await getApplicationSupportDirectory()).path, 'logs'));
      return File(p.join(dir.path, fileName));
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  static void resetForTesting() {
    _recent.clear();
    _armedUntil = null;
    _lastWrite = null;
    _writing = false;
  }
}

class _Recorded {
  final DateTime time;
  final Level level;
  final Object? message;
  final Object? error;
  final StackTrace? stackTrace;
  bool logged;

  _Recorded(this.time, this.level, this.message, this.error, this.stackTrace, this.logged);

  LogEntry toEntry() => LogEntry(
    timestamp: time,
    level: level,
    message: '[recorded] $message',
    error: error?.toString(),
    stackTrace: stackTrace,
  );

  String line() {
    final t = time.toIso8601String();
    final head = '$t ${level.name.toUpperCase()} $message';
    return error == null ? head : '$head | $error';
  }
}
