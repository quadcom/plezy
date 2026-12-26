import 'package:flutter/widgets.dart';

import '../services/settings_service.dart';
import 'settings_builder.dart';

/// Converts the whole interface from sRGB/BT.709 to BT.2020 primaries when the
/// screen is set to BT.2020 colour (PLAN_SHA_110, the theater's Sony). Without
/// it every menu colour is stretched by the projector: "highly saturated and
/// contrasty".
///
/// Only Flutter's own layer is filtered. On Windows the mpv picture is a
/// separate DirectComposition visual under it, so films are never converted
/// twice; the player targets bt.2020 itself (see
/// [SettingsService.wideColorDisplay]). Alpha is untouched, so the hole the
/// video shows through stays clear.
///
/// The exact conversion is linear-light; this matrix is applied to the
/// gamma-encoded values, which is close for menus (the goal is no
/// oversaturation, not a grade).
class WideColorDisplayFilter extends StatefulWidget {
  const WideColorDisplayFilter({super.key, required this.child});

  final Widget child;

  /// BT.709 -> BT.2020 primaries (ITU-R BT.2087), rows R, G, B.
  static const List<double> bt709ToBt2020 = [
    0.6274, 0.3293, 0.0433, 0, 0, //
    0.0691, 0.9195, 0.0114, 0, 0, //
    0.0164, 0.0880, 0.8956, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  State<WideColorDisplayFilter> createState() => _WideColorDisplayFilterState();
}

class _WideColorDisplayFilterState extends State<WideColorDisplayFilter> {
  // Keeps the app's state when the switch adds or removes the filter layer.
  final GlobalKey _subtree = GlobalKey(debugLabel: 'wide-color-subtree');

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _subtree, child: widget.child);
    return SettingValueBuilder<bool>(
      pref: SettingsService.wideColorDisplay,
      child: child,
      builder: (context, wide, child) => wide
          ? ColorFiltered(colorFilter: const ColorFilter.matrix(WideColorDisplayFilter.bt709ToBt2020), child: child)
          : child!,
    );
  }
}
