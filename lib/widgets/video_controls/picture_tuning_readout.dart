import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/picture_tuning/picture_tuning_remote.dart';

const _background = Color(0xDB0E0F12);
const _line = Color(0x33FFFFFF);
const _text = Color(0xFFEDEEF2);
const _dim = Color(0xFF9AA0AC);
const _amber = Color(0xFFF2B33D);

/// The small card in the bottom-right corner that shows the picture setting a
/// remote (Home Assistant) is changing (PLAN_SHA_104): group, name, value, a
/// thin bar with a tick at the default, and the preset or "this film" note.
///
/// It updates in place on every change and fades 3 s after the last one. It
/// never takes focus, never catches a pointer and never brings up the player
/// controls, so the picture stays clear while tuning from a phone.
class PictureTuningReadoutOverlay extends StatefulWidget {
  const PictureTuningReadoutOverlay({super.key, this.readout, this.holdFor = const Duration(seconds: 3)});

  /// Defaults to [PictureTuningRemote.instance]'s readout.
  final ValueListenable<PictureTuningReadout?>? readout;
  final Duration holdFor;

  @override
  State<PictureTuningReadoutOverlay> createState() => _PictureTuningReadoutOverlayState();
}

class _PictureTuningReadoutOverlayState extends State<PictureTuningReadoutOverlay> {
  late ValueListenable<PictureTuningReadout?> _source;
  PictureTuningReadout? _shown;
  int? _seenSerial;
  bool _visible = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _source = widget.readout ?? PictureTuningRemote.instance.readout;
    // A change made before this player opened is old news: show only new ones.
    _seenSerial = _source.value?.serial;
    _source.addListener(_onReadout);
  }

  @override
  void didUpdateWidget(PictureTuningReadoutOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.readout ?? PictureTuningRemote.instance.readout;
    if (!identical(next, _source)) {
      _source.removeListener(_onReadout);
      _source = next;
      _seenSerial = _source.value?.serial;
      _source.addListener(_onReadout);
    }
  }

  void _onReadout() {
    final readout = _source.value;
    if (!mounted || readout == null || readout.serial == _seenSerial) return;
    _seenSerial = readout.serial;
    _hideTimer?.cancel();
    _hideTimer = Timer(widget.holdFor, () {
      if (mounted) setState(() => _visible = false);
    });
    setState(() {
      _shown = readout;
      _visible = true;
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _source.removeListener(_onReadout);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final readout = _shown;
    return Positioned(
      right: 40,
      bottom: 40,
      child: ExcludeFocus(
        child: IgnorePointer(
          child: AnimatedOpacity(
            opacity: _visible && readout != null ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            child: readout == null ? const SizedBox.shrink() : _Card(readout: readout),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.readout});

  final PictureTuningReadout readout;

  @override
  Widget build(BuildContext context) {
    final group = readout.group;
    final note = readout.note;
    final fraction = readout.fraction;
    return Container(
      key: const ValueKey('picture_tuning_readout'),
      width: 340,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: _background,
        border: Border.fromBorderSide(BorderSide(color: _line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (group != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                group.toUpperCase(),
                style: const TextStyle(color: _dim, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  readout.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                readout.value,
                style: const TextStyle(color: _amber, fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          if (fraction != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _RangeBar(fraction: fraction, defaultFraction: readout.defaultFraction),
            ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(note, style: const TextStyle(color: _dim, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

/// A thin track filled to [fraction], with a tick where the default sits.
class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.fraction, this.defaultFraction});

  final double fraction;
  final double? defaultFraction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 10,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final tick = defaultFraction;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: 0, right: 0, top: 3, height: 4, child: const ColoredBox(color: _line)),
              Positioned(
                left: 0,
                top: 3,
                height: 4,
                width: width * fraction.clamp(0.0, 1.0),
                child: const ColoredBox(color: _amber),
              ),
              if (tick != null)
                Positioned(
                  left: (width * tick.clamp(0.0, 1.0) - 1).clamp(0.0, width - 2),
                  top: 0,
                  width: 2,
                  height: 10,
                  child: const ColoredBox(color: _text),
                ),
            ],
          );
        },
      ),
    );
  }
}
