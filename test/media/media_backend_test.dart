import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/media_backend.dart';

/// Contract tests for the persisted backend id. Jellyfin (PlezyFin) is the
/// only backend left; legacy Plex and Emby ids must be rejected cleanly.
void main() {
  group('MediaBackend ids', () {
    test('jellyfin round-trips through the persisted id helpers', () {
      expect(MediaBackend.jellyfin.id, 'jellyfin');
      expect(MediaBackend.fromId('jellyfin'), MediaBackend.jellyfin);
      expect(MediaBackend.tryParse('jellyfin'), MediaBackend.jellyfin);
    });

    test('fromId throws on a removed or unknown id', () {
      expect(() => MediaBackend.fromId('emby'), throwsA(isA<ArgumentError>()));
      expect(() => MediaBackend.fromId('plex'), throwsA(isA<ArgumentError>()));
      expect(() => MediaBackend.fromId('nonsense'), throwsA(isA<ArgumentError>()));
    });

    test('a missing, legacy Plex or Emby, or unknown id parses to null so old cache rows are dropped', () {
      expect(MediaBackend.tryParse(null), isNull);
      expect(MediaBackend.tryParse('plex'), isNull);
      expect(MediaBackend.tryParse('emby'), isNull);
      expect(MediaBackend.tryParse('nonsense'), isNull);
    });

    test('usesMediaBrowserApi covers Jellyfin', () {
      expect(MediaBackend.jellyfin.usesMediaBrowserApi, isTrue);
    });
  });
}
