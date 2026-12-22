import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../utils/app_logger.dart';

/// Delivers `plezy://` links to Dart on Windows (PLAN_SHA_98 pick #22).
///
/// The runner keeps the link Plezy was started with until Dart asks for it
/// ([takeInitialLink]); a link opened while Plezy runs reaches the running
/// copy (the second copy forwards it and exits) and arrives on [links].
/// Android links come through the launcher-shelf channel instead.
class DeepLinkService {
  DeepLinkService._(this._channel);

  static DeepLinkService? _instance;
  static DeepLinkService get instance => _instance ??= DeepLinkService._(const MethodChannel('com.plezy/deep_link'));

  @visibleForTesting
  static DeepLinkService forTesting(MethodChannel channel) => DeepLinkService._(channel);

  final MethodChannel _channel;
  final StreamController<String> _links = StreamController<String>.broadcast();
  bool _listening = false;

  /// Links opened while Plezy is running.
  Stream<String> get links {
    _listen();
    return _links.stream;
  }

  void _listen() {
    if (_listening) return;
    _listening = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onLink' && call.arguments is String) {
        _links.add(call.arguments as String);
      }
      return null;
    });
  }

  /// The link Plezy was started with, once; null when none or not Windows.
  Future<String?> takeInitialLink({bool? isWindows}) async {
    if (!(isWindows ?? Platform.isWindows)) return null;
    _listen();
    try {
      final link = await _channel.invokeMethod<String>('takeInitialLink');
      return (link == null || link.isEmpty) ? null : link;
    } on MissingPluginException {
      return null;
    } catch (e) {
      appLogger.w('Deep link: could not read the start link', error: e);
      return null;
    }
  }
}
