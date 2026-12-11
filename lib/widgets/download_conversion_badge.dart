import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/download_provider.dart';
import '../utils/quality_preset_labels.dart';

/// Puts a small "720p 3 Mbps · Stereo" tag on the top-left of a Downloads card when that
/// download is a converted copy (plan 85, local/plans/download-quality-and-folder.md).
/// Originals show the card unchanged.
class DownloadConversionBadge extends StatelessWidget {
  final String globalKey;
  final Widget child;

  const DownloadConversionBadge({super.key, required this.globalKey, required this.child});

  @override
  Widget build(BuildContext context) {
    final label = downloadConversionLabel(
      context.select<DownloadProvider, String?>((provider) => provider.conversionTag(globalKey)),
    );
    if (label == null) return child;
    return Stack(
      children: [
        child,
        PositionedDirectional(
          top: 6,
          start: 6,
          child: IgnorePointer(
            child: DecoratedBox(
              // Square, dark band like the app's other overlays.
              decoration: const BoxDecoration(color: Color(0xCC000000)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, height: 1.3),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
