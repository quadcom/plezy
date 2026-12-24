import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../focus/focusable_button.dart';
import '../i18n/strings.g.dart';
import '../navigation/main_screen_scope.dart';
import '../providers/offline_mode_provider.dart';
import '../services/settings_service.dart';
import '../utils/media_image_helper.dart';
import 'app_icon.dart';

/// The plain-words reason under "Can't reach the server" (PLAN_SHA_101).
String offlineReasonText(OfflineModeReason? reason) => switch (reason) {
  OfflineModeReason.noNetworkConnection => t.serverRetry.reasonNoNetwork,
  OfflineModeReason.onlyAuthErrorServers => t.serverRetry.reasonSignIn,
  _ => t.serverRetry.reasonNoServer,
};

/// "Trying again in 12 s" or "Trying now…", with the seconds rolling like an
/// odometer (a NumberFlow look rebuilt in Flutter: each digit slides when it
/// changes).
class ServerRetryCountdown extends StatelessWidget {
  const ServerRetryCountdown({super.key, required this.secondsLeft, required this.isRetrying, this.style});

  final int secondsLeft;
  final bool isRetrying;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? Theme.of(context).textTheme.bodyLarge;
    if (isRetrying || secondsLeft <= 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: textStyle?.color)),
          const SizedBox(width: 10),
          Text(t.serverRetry.tryingNow, style: textStyle),
        ],
      );
    }
    final digits = '$secondsLeft'.split('');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${t.serverRetry.tryingAgainIn} ', style: textStyle),
        for (var i = 0; i < digits.length; i++)
          _RollingDigit(key: ValueKey('d${digits.length - i}'), digit: digits[i], style: textStyle),
        Text(' ${t.serverRetry.secondsUnit}', style: textStyle),
      ],
    );
  }
}

class _RollingDigit extends StatelessWidget {
  const _RollingDigit({super.key, required this.digit, this.style});

  final String digit;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(digit);
          final offset = Tween<Offset>(
            begin: incoming ? const Offset(0, -0.6) : const Offset(0, 0.6),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: Text(
          digit,
          key: ValueKey(digit),
          style: style?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ),
    );
  }
}

/// The offline shell's full-screen card when there is nothing else to show
/// (Downloads hidden): logo, "Can't reach the server", why, the countdown, and
/// Try now (focused first) + Settings, over the last Discover banner art,
/// blurred and dimmed (PLAN_SHA_101 Stage 2).
class OfflineServerCard extends StatelessWidget {
  const OfflineServerCard({
    super.key,
    required this.serverName,
    required this.reason,
    required this.secondsLeft,
    required this.isRetrying,
    required this.onTryNow,
    required this.onOpenSettings,
    this.backdropUrl,
    this.tryNowFocusNode,
  });

  final String? serverName;
  final OfflineModeReason? reason;
  final int secondsLeft;
  final bool isRetrying;
  final VoidCallback onTryNow;
  final VoidCallback onOpenSettings;
  final String? backdropUrl;
  final FocusNode? tryNowFocusNode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = (serverName == null || serverName!.isEmpty) ? t.serverRetry.yourServer : serverName!;
    final focusSidebar = MainScreenFocusScope.of(context, listen: false)?.focusSidebar;
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 560;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: theme.scaffoldBackgroundColor),
        if (backdropUrl != null && backdropUrl!.isNotEmpty)
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24, tileMode: TileMode.decal),
              child: Image(
                image: MediaImageHelper.serverArtworkProvider(imageUrl: backdropUrl!, memWidth: 640, memHeight: 360),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 1.1,
                colors: [
                  theme.scaffoldBackgroundColor.withValues(alpha: 0.55),
                  theme.scaffoldBackgroundColor.withValues(alpha: 0.9),
                ],
              ),
            ),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/plezy_adaptive_foreground.svg',
                    width: compact ? 96 : 160,
                    height: compact ? 96 : 160,
                  ),
                  SizedBox(height: compact ? 8 : 16),
                  Text(
                    t.serverRetry.cantReach(name: name),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    offlineReasonText(reason),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 20),
                  ServerRetryCountdown(
                    secondsLeft: secondsLeft,
                    isRetrying: isRetrying,
                    style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      FocusableButton(
                        key: const ValueKey('offline_try_now'),
                        focusNode: tryNowFocusNode,
                        autofocus: true,
                        onPressed: isRetrying ? null : onTryNow,
                        onNavigateLeft: focusSidebar,
                        child: FilledButton.icon(
                          onPressed: isRetrying ? null : onTryNow,
                          icon: const AppIcon(Symbols.refresh_rounded, fill: 1),
                          label: Text(t.serverRetry.tryNow),
                        ),
                      ),
                      FocusableButton(
                        key: const ValueKey('offline_open_settings'),
                        onPressed: onOpenSettings,
                        child: OutlinedButton.icon(
                          onPressed: onOpenSettings,
                          icon: const AppIcon(Symbols.settings_rounded, fill: 1),
                          label: Text(t.common.settings),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A slim "Can't reach the server · Trying again in 12 s · Try now" bar on top
/// of the offline shell when it has something else to show (PLAN_SHA_101).
class OfflineServerBar extends StatelessWidget {
  const OfflineServerBar({
    super.key,
    required this.serverName,
    required this.secondsLeft,
    required this.isRetrying,
    required this.onTryNow,
  });

  final String? serverName;
  final int secondsLeft;
  final bool isRetrying;
  final VoidCallback onTryNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = (serverName == null || serverName!.isEmpty) ? t.serverRetry.yourServer : serverName!;
    final style = theme.textTheme.bodyMedium;
    return Material(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            AppIcon(Symbols.cloud_off_rounded, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                t.serverRetry.cantReach(name: name),
                overflow: TextOverflow.ellipsis,
                style: style?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 16),
            ServerRetryCountdown(
              secondsLeft: secondsLeft,
              isRetrying: isRetrying,
              style: style?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const Spacer(),
            TextButton(onPressed: isRetrying ? null : onTryNow, child: Text(t.serverRetry.tryNow)),
          ],
        ),
      ),
    );
  }
}

/// Remembers one piece of Discover banner art for the offline card's
/// background, and warms the image cache so it shows with no server.
/// Device-local (a URL of this device's server).
class OfflineBackdropStore {
  OfflineBackdropStore._();

  static String? _lastRemembered;

  static bool get rememberedThisRun => _lastRemembered != null;

  static String? read() => SettingsService.instanceOrNull?.read(SettingsService.offlineBackdropUrl);

  /// Keeps the first banner art of each app run (the banner rotates every
  /// few seconds; one write per run is plenty).
  static void remember(BuildContext context, String url) {
    if (url.isEmpty || _lastRemembered != null) return;
    _lastRemembered = url;
    final settings = SettingsService.instanceOrNull;
    if (settings == null) return;
    if (settings.read(SettingsService.offlineBackdropUrl) != url) {
      unawaited(settings.write(SettingsService.offlineBackdropUrl, url));
    }
    precacheImage(
      MediaImageHelper.serverArtworkProvider(imageUrl: url, memWidth: 640, memHeight: 360),
      context,
      onError: (_, _) {},
    );
  }
}
