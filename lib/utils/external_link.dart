import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';
import '../services/fullscreen_state_manager.dart';
import 'app_logger.dart';
import 'dialogs.dart';

/// Opens [uri] in the system browser, except on a dedicated player (pinned full
/// screen: TV mode on a PC, or the "Dedicated player" setting, PLAN_SHA_111).
/// There a browser would open behind or over Plezy on a PC with no mouse and no
/// desktop, and the remote would be lost; the link is shown as a QR code to
/// open on a phone instead. Returns whether the link was opened or shown.
Future<bool> openExternalLink(BuildContext? context, Uri uri) async {
  if (FullscreenStateManager.pinnedFullscreen) {
    if (context == null || !context.mounted) {
      appLogger.i('External link not opened on a dedicated player: $uri');
      return false;
    }
    await showExternalLinkQr(context, uri);
    return true;
  }
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    appLogger.d('External link failed to open: $uri', error: e);
    return false;
  }
}

/// The link as a QR code with its address, closed with Back or the button.
Future<void> showExternalLinkQr(BuildContext context, Uri uri) {
  return showScopedDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(t.dedicatedPlayer.openOnPhone),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: 280,
            child: QrImageView(data: uri.toString(), size: 280, backgroundColor: Colors.white),
          ),
          const SizedBox(height: 16),
          SelectableText(uri.toString(), textAlign: TextAlign.center),
        ],
      ),
      actions: [
        TextButton(autofocus: true, onPressed: () => Navigator.of(dialogContext).pop(), child: Text(t.common.close)),
      ],
    ),
  );
}
