/// Which trick-play moments a screensaver slideshow shows (PLAN_SHA_102).
///
/// Pure maths so it is unit-tested and shared by the paused screensaver
/// (frames only from what was already watched, no spoilers) and the idle
/// screensaver of PLAN_SHA_103 (a whole film).
///
/// Returns up to [count] times between [from] and [to], evenly spread, never
/// past [to]. [first], when given, leads the list (the paused moment) and is
/// clamped into the span. The opening [skipStart] (studio logos, black) is left
/// out when the span is long enough to spare it, and frames sit at least
/// [minSpacing] apart so a short span doesn't repeat the same tile.
List<Duration> screensaverFrameTimes({
  required Duration from,
  required Duration to,
  Duration? first,
  int count = 24,
  Duration skipStart = const Duration(seconds: 30),
  Duration minSpacing = const Duration(seconds: 10),
}) {
  final out = <Duration>[];
  if (first != null) {
    final clamped = first < from ? from : (first > to ? to : first);
    out.add(clamped);
  }
  if (to <= from || count <= 0) return out;

  var start = from;
  if (to - from > skipStart * 2) start = from + skipStart;
  final span = to - start;
  final spacingMs = minSpacing.inMilliseconds <= 0 ? 1 : minSpacing.inMilliseconds;
  final fit = span.inMilliseconds ~/ spacingMs;
  final n = fit < 1 ? 1 : (fit < count ? fit : count);
  for (var i = 0; i < n; i++) {
    // Evenly spread, starting at `start` and stopping short of `to` (the paused
    // moment itself is `first`).
    final at = start + Duration(milliseconds: span.inMilliseconds * i ~/ n);
    if (out.any((d) => (d - at).abs() < minSpacing ~/ 2)) continue;
    out.add(at);
  }
  return out;
}

/// The three times under the progress bar: played, left, and the clock time
/// it ends at if play resumed now ([rate] is the playing speed).
class ScreensaverProgress {
  const ScreensaverProgress({required this.position, required this.duration, this.rate = 1.0});

  final Duration position;
  final Duration duration;
  final double rate;

  bool get hasDuration => duration > Duration.zero;

  Duration get played => position < Duration.zero ? Duration.zero : (position > duration ? duration : position);

  Duration get left {
    if (!hasDuration) return Duration.zero;
    final l = duration - played;
    return l < Duration.zero ? Duration.zero : l;
  }

  /// 0..1 along the bar.
  double get fraction => hasDuration ? played.inMilliseconds / duration.inMilliseconds : 0;

  /// When it ends if play resumed at [now]: what's left at the playing speed.
  DateTime endsAt(DateTime now) {
    final r = rate <= 0 ? 1.0 : rate;
    return now.add(Duration(milliseconds: (left.inMilliseconds / r).round()));
  }
}
