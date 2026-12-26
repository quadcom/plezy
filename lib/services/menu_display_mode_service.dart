import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/app_logger.dart';
import 'settings_service.dart';

/// A Windows screen mode as Windows reports it: whole hertz, with the
/// 1000/1001 rates one below nominal (23 = 23.976, 59 = 59.94).
@immutable
class MenuDisplayMode {
  const MenuDisplayMode(this.width, this.height, this.refreshRate);

  final int width;
  final int height;
  final int refreshRate;

  /// "3840x2160@23"; null for anything else (including "", which means keep
  /// Windows' own mode).
  static MenuDisplayMode? parse(String value) {
    final m = RegExp(r'^(\d{3,5})x(\d{3,5})@(\d{2,3})$').firstMatch(value.trim());
    if (m == null) return null;
    final mode = MenuDisplayMode(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    return mode.refreshRate > 0 ? mode : null;
  }

  String get encoded => '${width}x$height@$refreshRate';

  /// 23 -> "23.976 Hz", 59 -> "59.94 Hz", 60 -> "60 Hz".
  static String rateLabel(int rate) {
    final nominal = rate + 1;
    if (nominal % 24 == 0 || nominal % 30 == 0) {
      final exact = nominal * 1000 / 1001;
      var text = exact.toStringAsFixed(3);
      while (text.endsWith('0')) {
        text = text.substring(0, text.length - 1);
      }
      return '$text Hz';
    }
    return '$rate Hz';
  }

  String get label => '$width × $height · ${rateLabel(refreshRate)}';

  @override
  bool operator ==(Object other) =>
      other is MenuDisplayMode && other.width == width && other.height == height && other.refreshRate == refreshRate;

  @override
  int get hashCode => Object.hash(width, height, refreshRate);
}

/// Keeps the Windows screen in the chosen menu mode while no film plays
/// (PLAN_SHA_112). Film rate matching snapshots the mode at film start and
/// restores that snapshot, so once the menu mode is Windows' saved mode, films
/// at its rate need no switch and others come back to it.
class MenuDisplayModeService {
  MenuDisplayModeService._();

  static MethodChannel channel = const MethodChannel('com.plezy/mpv_player');

  @visibleForTesting
  static bool? isWindowsOverride;

  static bool get _isWindows => isWindowsOverride ?? Platform.isWindows;

  static MenuDisplayMode? get chosen =>
      MenuDisplayMode.parse(SettingsService.instance.read(SettingsService.menuDisplayMode));

  /// The refresh rates the screen offers at its current resolution, lowest first.
  static Future<List<MenuDisplayMode>> availableModes() async {
    if (!_isWindows) return const [];
    try {
      final current = await channel.invokeMapMethod<String, dynamic>('getCurrentDisplayMode');
      final modes = await channel.invokeListMethod<Map>('getDisplayModes');
      if (current == null || modes == null) return const [];
      final w = current['width'] as int;
      final h = current['height'] as int;
      final rates = <int>{
        for (final m in modes)
          if (m['width'] == w && m['height'] == h && (m['refreshRate'] as num) > 0) (m['refreshRate'] as num).toInt(),
      }.toList()..sort();
      return [for (final r in rates) MenuDisplayMode(w, h, r)];
    } catch (e) {
      appLogger.w('Menu screen mode: could not list modes', error: e);
      return const [];
    }
  }

  /// Puts the screen in the chosen menu mode unless a film's override is live
  /// or it is already there. Safe to call often.
  static Future<bool> apply() async {
    if (!_isWindows) return false;
    final mode = chosen;
    if (mode == null) return false;
    try {
      if (await channel.invokeMethod<bool>('isModeChanged') == true) return false;
      final current = await channel.invokeMapMethod<String, dynamic>('getCurrentDisplayMode');
      if (current != null &&
          current['width'] == mode.width &&
          current['height'] == mode.height &&
          (current['refreshRate'] as num?)?.toInt() == mode.refreshRate) {
        return false;
      }
      final ok = await channel.invokeMethod<bool>('setMenuDisplayMode', {
        'width': mode.width,
        'height': mode.height,
        'refreshRate': mode.refreshRate,
      });
      appLogger.i('Menu screen mode ${mode.encoded}: ${ok == true ? 'set' : 'refused'}');
      return ok == true;
    } catch (e) {
      appLogger.w('Menu screen mode: could not set ${mode.encoded}', error: e);
      return false;
    }
  }
}
