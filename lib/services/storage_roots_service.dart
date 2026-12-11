import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../utils/app_logger.dart';

/// One mounted storage on an Android device: phone storage, an SD card, an adopted USB drive.
class StorageRoot {
  final String path;
  final String label;
  final bool primary;
  final bool removable;
  final int? freeBytes;

  const StorageRoot({
    required this.path,
    required this.label,
    required this.primary,
    required this.removable,
    this.freeBytes,
  });

  /// Where downloads go on this root (local/plans/download-quality-and-folder.md).
  String get plezyFolder => p.join(path, StorageRootsService.plezyFolderName);
}

/// Android storage roots and the "All files access" switch behind the Plezy download folder.
/// Every call answers "nothing" off Android or below Android 11.
class StorageRootsService {
  StorageRootsService._();

  static final StorageRootsService instance = StorageRootsService._();

  static const plezyFolderName = 'Plezy';
  static const _channel = MethodChannel('com.plezy/storage_roots');

  Future<List<StorageRoot>> roots() async {
    if (!Platform.isAndroid) return const [];
    try {
      final raw = await _channel.invokeListMethod<Object?>('getRoots') ?? const [];
      return [
        for (final entry in raw)
          if (entry is Map && entry['path'] is String)
            StorageRoot(
              path: entry['path'] as String,
              label: (entry['label'] as String?) ?? p.basename(entry['path'] as String),
              primary: entry['primary'] == true,
              removable: entry['removable'] == true,
              freeBytes: (entry['freeBytes'] as num?)?.toInt(),
            ),
      ];
    } on PlatformException catch (e) {
      appLogger.w('Storage roots unavailable', error: e);
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  Future<bool> hasAllFilesAccess() => _bool('hasAllFilesAccess');

  /// Opens Android's "All files access" page for Plezy. False when the device has none.
  Future<bool> openAllFilesAccessSettings() => _bool('openAllFilesAccessSettings');

  /// Plezy's own folder on [root] (`Android/data/<app>/files`), writable without permission.
  Future<String?> appFolderOnRoot(String root) async {
    if (!Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('appFolderOnRoot', {'root': root});
    } on PlatformException catch (e) {
      appLogger.w('App folder on $root unavailable', error: e);
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> _bool(String method) async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } on PlatformException catch (e) {
      appLogger.w('$method failed', error: e);
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
