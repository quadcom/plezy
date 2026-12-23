import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../i18n/strings.g.dart';
import '../services/receiver/eiscp.dart';
import '../services/receiver/receiver_volume_service.dart';
import 'app_icon.dart';

/// The receiver's volume, for a moment after the remote's volume buttons
/// (PLAN_SHA_100): the number the receiver reported, or "Muted". Over every
/// screen, the player included. Windows only.
class ReceiverVolumeBadgeHost extends StatelessWidget {
  final Widget child;

  /// Tests set these; the app uses the shared service on Windows.
  final ReceiverVolumeService? service;
  final bool? enabled;

  const ReceiverVolumeBadgeHost({super.key, required this.child, this.service, this.enabled});

  @override
  Widget build(BuildContext context) {
    if (!(enabled ?? Platform.isWindows)) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned(
          top: 32,
          right: 32,
          child: IgnorePointer(child: ReceiverVolumeBadgeView(service: service ?? ReceiverVolumeService.instance)),
        ),
      ],
    );
  }
}

class ReceiverVolumeBadgeView extends StatefulWidget {
  final ReceiverVolumeService service;
  const ReceiverVolumeBadgeView({super.key, required this.service});

  /// How long the badge stays after the receiver's last report.
  static const showFor = Duration(milliseconds: 1500);

  @override
  State<ReceiverVolumeBadgeView> createState() => _ReceiverVolumeBadgeViewState();
}

class _ReceiverVolumeBadgeViewState extends State<ReceiverVolumeBadgeView> {
  ReceiverVolumeBadge? _shown;
  bool _visible = false;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    widget.service.badge.addListener(_onBadge);
  }

  @override
  void dispose() {
    widget.service.badge.removeListener(_onBadge);
    _hide?.cancel();
    super.dispose();
  }

  void _onBadge() {
    final badge = widget.service.badge.value;
    if (badge == null) return;
    setState(() {
      _shown = badge;
      _visible = true;
    });
    _hide?.cancel();
    _hide = Timer(ReceiverVolumeBadgeView.showFor, () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final badge = _shown;
    if (badge == null) return const SizedBox.shrink();
    final volume = badge.volume;
    final percent = badge.percent;
    final level = percent != null ? '$percent%' : (volume == null ? '-' : Eiscp.displayVolume(volume));
    final label = badge.receiverControls
        ? t.receiverVolume.receiverControls
        : badge.muted
        ? t.receiverVolume.muted
        : (badge.atMax ? t.receiverVolume.atMax(volume: level) : level);
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: Semantics(
        liveRegion: true,
        label: percent != null
            ? t.receiverVolume.windowsBadgeLabel(volume: label)
            : t.receiverVolume.badgeLabel(volume: label),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(
                  badge.muted ? Symbols.volume_off_rounded : Symbols.volume_up_rounded,
                  fill: 1,
                  color: Colors.white,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
