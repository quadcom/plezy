part of '../../jellyfin_client.dart';

/// PlezyFin's sharp 1080p screensaver stills (PLAN_SHA_106 step 2; server side
/// PLAN_PFN_150). Plain Jellyfin and older PlezyFin servers don't list the
/// feature, so nothing is asked of them.
abstract final class PlezyFinStills {
  /// The entry in `/System/Info/Public` `PlezyFinFeatures`.
  static const feature = 'screensaver-stills';

  /// A film's still list.
  static String listPath(String itemId) => '/PlezyFin/Stills/${Uri.encodeComponent(itemId)}';

  /// One still; with its tag the server lets it be cached for good.
  static String imagePath(String itemId, ScreensaverStill still) =>
      '${listPath(itemId)}/${still.index}?tag=${Uri.encodeQueryComponent(still.tag)}';

  /// A film whose stills are still being made is asked again after this.
  static const pendingRecheck = Duration(minutes: 10);

  static const _cacheLimit = 256;
}

/// Whether a film's stills exist.
enum ScreensaverStillsStatus {
  /// Made: the list holds them.
  ready,

  /// Not made yet (the server makes them overnight).
  pending,

  /// Not a film that gets stills (or unknown to the server).
  none,
}

/// One still: its place in the film (the real decoded frame time) and size.
class ScreensaverStill {
  const ScreensaverStill({
    required this.index,
    required this.position,
    required this.width,
    required this.height,
    required this.tag,
  });

  final int index;
  final Duration position;
  final int width;
  final int height;
  final String tag;

  static ScreensaverStill? tryParse(Object? json) {
    if (json is! Map) return null;
    final index = json['Index'];
    final position = json['PositionMs'];
    final tag = json['Tag'];
    if (index is! int || position is! num || tag is! String || tag.isEmpty) return null;
    final width = json['Width'];
    final height = json['Height'];
    return ScreensaverStill(
      index: index,
      position: Duration(milliseconds: position.round()),
      width: width is int ? width : 0,
      height: height is int ? height : 0,
      tag: tag,
    );
  }
}

/// A film's stills answer: its status and, when ready, the stills in film
/// order.
class ScreensaverStills {
  const ScreensaverStills(this.status, this.stills);

  final ScreensaverStillsStatus status;
  final List<ScreensaverStill> stills;

  static const none = ScreensaverStills(ScreensaverStillsStatus.none, []);

  static ScreensaverStills fromJson(Object? data) {
    if (data is! Map) return none;
    final status = switch (data['Status']) {
      'ready' => ScreensaverStillsStatus.ready,
      'pending' => ScreensaverStillsStatus.pending,
      _ => ScreensaverStillsStatus.none,
    };
    if (status != ScreensaverStillsStatus.ready) return ScreensaverStills(status, const []);
    final items = data['Items'];
    final stills =
        (items is List
              ? items.map(ScreensaverStill.tryParse).whereType<ScreensaverStill>().toList()
              : <ScreensaverStill>[])
          ..sort((a, b) => a.position.compareTo(b.position));
    return ScreensaverStills(status, List.unmodifiable(stills));
  }
}

mixin _JellyfinScreensaverStillsMethods on _JellyfinClientInternals, _JellyfinLibraryLayoutMethods {
  final Map<String, (ScreensaverStills, DateTime)> _stillsCache = {};
  final Map<String, Future<ScreensaverStills?>> _stillsInFlight = {};

  /// A film's stills, or null when the server doesn't make them (or the ask
  /// failed). Ready and "none" answers are kept for the session and pending
  /// ones for [PlezyFinStills.pendingRecheck], so each film costs at most one
  /// request per screensaver no matter how often it comes round.
  Future<ScreensaverStills?> fetchScreensaverStills(String itemId) {
    final cached = _stillsCache[itemId];
    if (cached != null &&
        (cached.$1.status != ScreensaverStillsStatus.pending ||
            DateTime.now().difference(cached.$2) < PlezyFinStills.pendingRecheck)) {
      return Future.value(cached.$1);
    }
    return _stillsInFlight[itemId] ??= _loadScreensaverStills(itemId).whenComplete(() {
      _stillsInFlight.remove(itemId);
    });
  }

  Future<ScreensaverStills?> _loadScreensaverStills(String itemId) async {
    if (!(await plezyFinFeatures()).contains(PlezyFinStills.feature)) return null;
    ScreensaverStills result;
    try {
      final response = await _http.get(PlezyFinStills.listPath(itemId));
      throwIfHttpError(response);
      result = ScreensaverStills.fromJson(response.data);
    } on MediaServerHttpException catch (e) {
      if (e.statusCode != 404) {
        appLogger.d('JellyfinClient: screensaver stills unavailable: $e');
        return null;
      }
      result = ScreensaverStills.none;
    } catch (e) {
      appLogger.d('JellyfinClient: screensaver stills unavailable: $e');
      return null;
    }
    if (_stillsCache.length >= PlezyFinStills._cacheLimit) _stillsCache.remove(_stillsCache.keys.first);
    _stillsCache[itemId] = (result, DateTime.now());
    return result;
  }

  /// The image path for [still] (relative; the image cache adds the server
  /// and sign-in).
  String screensaverStillPath(String itemId, ScreensaverStill still) => PlezyFinStills.imagePath(itemId, still);
}
