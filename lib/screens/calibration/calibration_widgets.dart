import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../focus/dpad_navigator.dart';
import '../../focus/key_event_utils.dart';
import '../../services/calibration/calibration_math.dart';
import '../../services/calibration/calibration_report.dart';

/// Colours of the calibration screens (the 2026-12-21 mock-up, which Adrian has
/// not reviewed yet).
const calText = Color(0xFFEDEEF2);
const calDim = Color(0xFF9AA0AA);
const calPanel = Color(0xFF14161B);
const calLine = Color(0xFF2A2E37);
const calAmber = Color(0xFFF2B33D);
const calGood = Color(0xFF5BC27A);
const calBefore = Color(0xFFE5685C);

/// A set-up row: left/right (or OK) steps its value.
class CalibrationRow extends StatefulWidget {
  const CalibrationRow({super.key, required this.label, required this.value, this.onStep, this.autofocus = false});

  final String label;
  final String value;
  final ValueChanged<int>? onStep;
  final bool autofocus;

  @override
  State<CalibrationRow> createState() => _CalibrationRowState();
}

class _CalibrationRowState extends State<CalibrationRow> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final onStep = widget.onStep;
    final key = event.logicalKey;
    if (onStep != null && (key.isLeftKey || key.isRightKey)) {
      onStep(key.isLeftKey ? -1 : 1);
      return KeyEventResult.handled;
    }
    if (onStep != null && key.isSelectKey) {
      if (event is KeyDownEvent) onStep(1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final stepable = widget.onStep != null;
    return Focus(
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: stepable ? () => widget.onStep!(1) : null,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: _focused ? 16 : 0, vertical: 14),
          decoration: BoxDecoration(
            color: _focused ? const Color(0x1FFFFFFF) : null,
            border: Border(
              left: BorderSide(color: _focused ? Colors.white : Colors.transparent, width: 4),
              bottom: const BorderSide(color: calLine),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(widget.label, style: const TextStyle(fontSize: 22, color: calText)),
              ),
              Flexible(
                child: Text(
                  stepable ? '${widget.value}  ›' : widget.value,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 22, color: _focused ? Colors.white : calDim),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A button: white when focused, as in the tuner panel.
class CalibrationButton extends StatefulWidget {
  const CalibrationButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.autofocus = false,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool autofocus;

  /// Lets the owner move the focus here (the checklist's Continue).
  final FocusNode? focusNode;

  @override
  State<CalibrationButton> createState() => _CalibrationButtonState();
}

class _CalibrationButtonState extends State<CalibrationButton> {
  bool _focused = false;

  void _press() => widget.onPressed?.call();

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      canRequestFocus: enabled,
      onKeyEvent: (_, event) => handleOneShotSelect(event, _press),
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: GestureDetector(
        onTap: enabled ? _press : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
            color: _focused ? Colors.white : const Color(0xFF262A32),
            child: Text(widget.label, style: TextStyle(fontSize: 20, color: _focused ? Colors.black : calText)),
          ),
        ),
      ),
    );
  }
}

/// A line of the "Before you start" list.
class CalibrationTip extends StatelessWidget {
  const CalibrationTip({super.key, required this.text, this.warn = false});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Text(
              warn ? '!' : '✓',
              style: TextStyle(fontSize: 19, color: warn ? calAmber : calGood, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 19, color: calDim, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

/// Grey-scale error bars, before (red) and after (green), with a line at ΔE 1.
class GreyErrorChart extends StatelessWidget {
  const GreyErrorChart({super.key, required this.levels, required this.before, required this.after});

  final List<int> levels;
  final List<double?> before;
  final List<double?> after;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(double.infinity, 220), painter: _GreyPainter(levels, before, after));
}

class _GreyPainter extends CustomPainter {
  _GreyPainter(this.levels, this.before, this.after);

  final List<int> levels;
  final List<double?> before;
  final List<double?> after;

  @override
  void paint(Canvas canvas, Size size) {
    const bottom = 24.0;
    final h = size.height - bottom;
    final top = math.max(3.0, [...before, ...after].whereType<double>().fold<double>(0, math.max) * 1.15);
    double y(double v) => h - (v / top) * h;
    final axis = Paint()..color = const Color(0xFF333333);
    canvas.drawLine(Offset(0, h), Offset(size.width, h), axis);
    final one = Paint()
      ..color = const Color(0xFF3A3F4A)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, y(1)), Offset(x + 4, y(1)), one);
    }
    final slot = size.width / math.max(1, levels.length);
    final bar = math.min(22.0, slot / 3);
    for (var i = 0; i < levels.length; i++) {
      final x = i * slot + slot / 2 - bar;
      final b = before[i];
      final a = after[i];
      if (b != null) canvas.drawRect(Rect.fromLTRB(x, y(b), x + bar, h), Paint()..color = calBefore);
      if (a != null) canvas.drawRect(Rect.fromLTRB(x + bar + 2, y(a), x + 2 * bar + 2, h), Paint()..color = calGood);
      final label = TextPainter(
        text: TextSpan(
          text: '${levels[i]}%',
          style: const TextStyle(fontSize: 12, color: calDim),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(i * slot + slot / 2 - label.width / 2, h + 6));
    }
  }

  @override
  bool shouldRepaint(_GreyPainter old) => old.before != before || old.after != after || old.levels != levels;
}

/// Gamma per grey step, before and after, with the target as a dashed line.
class GammaChart extends StatelessWidget {
  const GammaChart({super.key, required this.target, required this.before, required this.after});

  final double target;
  final Map<int, double> before;
  final Map<int, double> after;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(double.infinity, 220), painter: _GammaPainter(target, before, after));
}

class _GammaPainter extends CustomPainter {
  _GammaPainter(this.target, this.before, this.after);

  final double target;
  final Map<int, double> before;
  final Map<int, double> after;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 36.0;
    const bottom = 22.0;
    final w = size.width - left;
    final h = size.height - bottom;
    final lo = target - 0.5;
    final hi = target + 0.3;
    double y(double g) => h - ((g.clamp(lo, hi) - lo) / (hi - lo)) * h;
    double x(int percent) => left + percent / 100 * w;
    final grid = Paint()..color = calLine;
    for (var g = (lo * 10).ceil() / 10; g <= hi + 1e-9; g += 0.2) {
      canvas.drawLine(Offset(left, y(g)), Offset(size.width, y(g)), grid);
      final label = TextPainter(
        text: TextSpan(
          text: g.toStringAsFixed(1),
          style: const TextStyle(fontSize: 12, color: calDim),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(0, y(g) - label.height / 2));
    }
    final dash = Paint()
      ..color = const Color(0xFF777777)
      ..strokeWidth = 1.5;
    for (var px = left; px < size.width; px += 10) {
      canvas.drawLine(Offset(px, y(target)), Offset(math.min(px + 5, size.width), y(target)), dash);
    }
    void line(Map<int, double> points, Color colour) {
      if (points.length < 2) return;
      final keys = points.keys.toList()..sort();
      final path = Path()..moveTo(x(keys.first), y(points[keys.first]!));
      for (final k in keys.skip(1)) {
        path.lineTo(x(k), y(points[k]!));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colour
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke,
      );
    }

    line(before, calBefore);
    line(after, calGood);
    for (final p in const [10, 30, 50, 70, 90]) {
      final label = TextPainter(
        text: TextSpan(
          text: '$p%',
          style: const TextStyle(fontSize: 12, color: calDim),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(x(p) - label.width / 2, h + 5));
    }
  }

  @override
  bool shouldRepaint(_GammaPainter old) => old.before != before || old.after != after || old.target != target;
}

/// The colour each standard is drawn in on the gamut chart.
Color gamutChartColour(GamutStandard standard) => switch (standard) {
  GamutStandard.bt709 => const Color(0xFFE6E6E6),
  GamutStandard.dciP3 => const Color(0xFFF0B44C),
  GamutStandard.bt2020 => const Color(0xFF6AA8FF),
};

/// The CIE 1931 chart: the visible colours, BT.709 / DCI-P3 / BT.2020 and the
/// screen's measured triangle (plan 95 Amendment 7).
class GamutChart extends StatelessWidget {
  const GamutChart({super.key, required this.measured, this.white, this.size = 300});

  final List<Xy>? measured;
  final Xy? white;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _GamutPainter(measured, white)),
  );
}

class _GamutPainter extends CustomPainter {
  _GamutPainter(this.measured, this.white);

  final List<Xy>? measured;
  final Xy? white;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 16.0;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;
    Offset at(Xy p) => Offset(pad + p.x / 0.8 * w, pad + (0.9 - p.y) / 0.9 * h);
    Path path(List<Xy> points) {
      final out = Path()..moveTo(at(points.first).dx, at(points.first).dy);
      for (final p in points.skip(1)) {
        out.lineTo(at(p).dx, at(p).dy);
      }
      return out..close();
    }

    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF15171C));
    canvas.drawPath(path(spectralLocus), Paint()..color = const Color(0xFF22252C));
    canvas.drawPath(
      path(spectralLocus),
      Paint()
        ..color = const Color(0xFF8A8F99)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    for (final standard in GamutStandard.values) {
      canvas.drawPath(
        path(standard.primaries),
        Paint()
          ..color = gamutChartColour(standard)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    final m = measured;
    if (m != null) {
      canvas.drawPath(path(m), Paint()..color = calGood.withValues(alpha: 0.18));
      canvas.drawPath(
        path(m),
        Paint()
          ..color = calGood
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
    canvas.drawCircle(at((x: d65x, y: d65y)), 3, Paint()..color = Colors.white);
    final wp = white;
    if (wp != null) {
      canvas.drawCircle(
        at(wp),
        4.5,
        Paint()
          ..color = calGood
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_GamutPainter old) => old.measured != measured || old.white != white;
}
