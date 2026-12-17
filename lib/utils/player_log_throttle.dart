/// Keeps a flood of player (mpv) error lines from tying up the UI thread
/// (local/plans/player-log-flood.md, PLAN_SHA_88): on 2026-12-17 the Greatroom
/// streamer froze twice (Android "not responding") while logging hundreds of
/// error lines opening a 4K HEVC film two hours in.
///
/// [add] returns what to log for one line: the line itself, nothing (a repeat
/// of the line before, or over the per-second cap), and summaries for what was
/// held back. Each repeated line's text stays in its summary, as a sample of
/// what the player complained about.
class PlayerLogThrottle {
  PlayerLogThrottle({
    this.repeatWindow = const Duration(seconds: 2),
    this.maxPerSecond = 20,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// A line equal (numbers aside) to the one before within this time counts as a repeat.
  final Duration repeatWindow;

  /// The most distinct lines logged in one second.
  final int maxPerSecond;

  final DateTime Function() _clock;

  String? _lastKey;
  String? _lastLine;
  DateTime? _lastAt;
  int _repeats = 0;

  DateTime? _secondStart;
  int _loggedThisSecond = 0;
  int _dropped = 0;

  static final _digits = RegExp(r'\d+');

  List<String> add(String line) {
    final now = _clock();
    final out = <String>[];

    final secondStart = _secondStart;
    if (secondStart == null || now.difference(secondStart) >= const Duration(seconds: 1)) {
      if (_dropped > 0) out.add(_droppedNote(_dropped));
      _secondStart = now;
      _loggedThisSecond = 0;
      _dropped = 0;
    }

    final key = line.replaceAll(_digits, '#');
    final lastAt = _lastAt;
    if (key == _lastKey && lastAt != null && now.difference(lastAt) < repeatWindow) {
      _repeats++;
      _lastAt = now;
      return out;
    }

    if (_repeats > 0) out.add(_repeatNote(_repeats, _lastLine!));
    _repeats = 0;
    _lastKey = key;
    _lastLine = line;
    _lastAt = now;

    if (_loggedThisSecond < maxPerSecond) {
      _loggedThisSecond++;
      out.add(line);
    } else {
      _dropped++;
    }
    return out;
  }

  /// Summaries still held back (call when the player closes).
  List<String> flush() {
    final out = <String>[
      if (_repeats > 0 && _lastLine != null) _repeatNote(_repeats, _lastLine!),
      if (_dropped > 0) _droppedNote(_dropped),
    ];
    _repeats = 0;
    _dropped = 0;
    _lastKey = null;
    _lastLine = null;
    _lastAt = null;
    return out;
  }

  static String _repeatNote(int count, String line) => 'repeated $count more time${count == 1 ? '' : 's'}: $line';

  static String _droppedNote(int count) => '$count more player error line${count == 1 ? '' : 's'} not logged (flood)';
}
