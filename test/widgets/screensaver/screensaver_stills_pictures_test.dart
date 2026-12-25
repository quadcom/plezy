import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:plezy/media/media_item.dart';
import 'package:plezy/media/media_kind.dart';
import 'package:plezy/screens/video_player/widgets/paused_screensaver.dart';
import 'package:plezy/services/jellyfin_client.dart' show ScreensaverStill, ScreensaverStills, ScreensaverStillsStatus;
import 'package:plezy/services/scrub_preview_source.dart';
import 'package:plezy/widgets/screensaver/idle_screensaver.dart';
import 'package:plezy/widgets/screensaver/screensaver_frames.dart';
import 'package:plezy/widgets/screensaver/screensaver_pictures.dart';
import 'package:plezy/widgets/screensaver/screensaver_slideshow.dart';

/// PlezyFin's stills as the screensavers' first picture source (PLAN_SHA_106
/// step 2): spoiler-safe, with trick-play frames mixed in when few are allowed.
class _Frames implements ScrubPreviewSource {
  @override
  bool get isAvailable => true;

  @override
  ScrubFrame? getFrame(Duration time) => null;

  @override
  Duration? get firstSheetSpan => null;

  @override
  void dispose() {}
}

ScreensaverStill _still(int index, int minutes) => ScreensaverStill(
  index: index,
  position: Duration(minutes: minutes),
  width: 1920,
  height: 804,
  tag: 't$index',
);

MediaItem _film() => MediaItem.jellyfin(
  id: 'm1',
  kind: MediaKind.movie,
  title: 'The Electric State',
  year: 2025,
  durationMs: const Duration(minutes: 120).inMilliseconds,
);

MediaItem _filmWithArt() => MediaItem.jellyfin(
  id: 'm1',
  kind: MediaKind.movie,
  title: 'The Electric State',
  year: 2025,
  durationMs: const Duration(minutes: 120).inMilliseconds,
  backdropPaths: const ['/b/0', '/b/1', '/b/2', '/b/3'],
);

String _path(ScreensaverStill s) => '/PlezyFin/Stills/m1/${s.index}?tag=${s.tag}';

List<Duration> _times(ScreensaverPictures p) => (p as MixedScreensaverPictures).slides.map((s) => s.at).toList();

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  final stills = [for (var i = 0; i < 10; i++) _still(i, 5 + i * 10)]; // 5, 15, ... 95 min

  test('paused: only stills before the pause point, the nearest first', () {
    final p = stillsScreensaverPictures(
      item: _film(),
      stills: stills,
      pathFor: _path,
      before: const Duration(minutes: 40),
      paused: true,
    )!;

    expect(_times(p), [
      const Duration(minutes: 35),
      const Duration(minutes: 5),
      const Duration(minutes: 15),
      const Duration(minutes: 25),
    ]);
    expect(p.blur, 0);
  });

  test('idle: film order, nothing past the allowed window', () {
    final p = stillsScreensaverPictures(
      item: _film(),
      stills: stills,
      pathFor: _path,
      before: const Duration(minutes: 30),
    )!;

    expect(_times(p), [const Duration(minutes: 5), const Duration(minutes: 15), const Duration(minutes: 25)]);
  });

  test('no allowed stills -> null, so the next source is used', () {
    expect(
      stillsScreensaverPictures(item: _film(), stills: stills, pathFor: _path, before: const Duration(minutes: 4)),
      isNull,
    );
    expect(
      stillsScreensaverPictures(item: _film(), stills: const [], pathFor: _path, before: const Duration(hours: 2)),
      isNull,
    );
  });

  test('fewer than three stills: trick-play frames are mixed in by time, never past the window', () {
    final p =
        stillsScreensaverPictures(
              item: _film(),
              stills: stills,
              pathFor: _path,
              before: const Duration(minutes: 20),
              frames: _Frames(),
              frameTimes: const [
                Duration(minutes: 1),
                Duration(minutes: 5, seconds: 10), // within 30 s of a still: skipped
                Duration(minutes: 10),
                Duration(minutes: 25), // past the window: skipped
              ],
            )!
            as MixedScreensaverPictures;

    expect(p.slides.map((s) => s.at), [
      const Duration(minutes: 1),
      const Duration(minutes: 5),
      const Duration(minutes: 10),
      const Duration(minutes: 15),
    ]);
    expect(p.slides.map((s) => s.blur), [1.5, 0, 1.5, 0]);
  });

  test('three or more stills: no trick-play frames mixed in', () {
    final p = stillsScreensaverPictures(
      item: _film(),
      stills: stills,
      pathFor: _path,
      before: const Duration(minutes: 30),
      frames: _Frames(),
      frameTimes: const [Duration(minutes: 1), Duration(minutes: 10)],
    )!;

    expect(p.count, 3);
  });

  testWidgets('the idle screensaver shows the stills from the first quarter', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              IdleScreensaver(
                film: IdleScreensaverFilm(item: _film(), stills: stills, stillPath: _path),
                clock: () => DateTime(2026, 12, 24, 21),
                onDismiss: () {},
                onOpen: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1800));

    final show = tester.widget<ScreensaverSlideshow>(find.byType(ScreensaverSlideshow));
    // 120 min film: first quarter = 30 min -> stills at 5, 15, 25.
    expect(show.slideCount, 3);
    expect(show.blur, 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the paused screensaver switches to stills from before the pause point', (tester) async {
    var asked = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              PausedScreensaver(
                item: _film(),
                progress: const ScreensaverProgress(position: Duration(minutes: 40), duration: Duration(minutes: 120)),
                clock: () => DateTime(2026, 12, 24, 21),
                onDismiss: () {},
                onResume: (_) {},
                loadStills: () async {
                  asked++;
                  return ScreensaverStills(ScreensaverStillsStatus.ready, stills);
                },
                stillPath: _path,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    final show = tester.widget<ScreensaverSlideshow>(find.byType(ScreensaverSlideshow));
    expect(show.slideCount, 4); // 5, 15, 25, 35 min
    expect(show.blur, 0);
    expect(asked, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('pending stills leave the paused screensaver on its other pictures', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              PausedScreensaver(
                item: _film(),
                progress: const ScreensaverProgress(position: Duration(minutes: 40), duration: Duration(minutes: 120)),
                clock: () => DateTime(2026, 12, 24, 21),
                onDismiss: () {},
                onResume: (_) {},
                loadStills: () async => const ScreensaverStills(ScreensaverStillsStatus.pending, []),
                stillPath: _path,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    // No frames and no art in this test: plain black, never the stills.
    expect(tester.widget<ScreensaverSlideshow>(find.byType(ScreensaverSlideshow)).slideCount, 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  // PLAN_SHA_106 step 3: the idle screensaver starts with the film's fan art.
  test('backdrops source: every backdrop the item has; none -> null', () {
    final p = backdropScreensaverPictures(_filmWithArt());
    expect(p, isA<ArtScreensaverPictures>());
    expect(p!.count, 4);
    expect((p as ArtScreensaverPictures).paths, ['/b/0', '/b/1', '/b/2', '/b/3']);
    expect(p.blur, 0);
    expect(backdropScreensaverPictures(_film()), isNull);
  });

  testWidgets('the idle screensaver shows fan art before the stills', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              IdleScreensaver(
                film: IdleScreensaverFilm(item: _filmWithArt(), stills: stills, stillPath: _path),
                clock: () => DateTime(2026, 12, 24, 21),
                onDismiss: () {},
                onOpen: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1800));

    final show = tester.widget<ScreensaverSlideshow>(find.byType(ScreensaverSlideshow));
    expect(show.slideCount, 4, reason: 'the 4 backdrops, not the 3 stills');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the paused screensaver keeps stills first even when fan art exists', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              PausedScreensaver(
                item: _filmWithArt(),
                progress: const ScreensaverProgress(position: Duration(minutes: 20), duration: Duration(minutes: 120)),
                clock: () => DateTime(2026, 12, 24, 21),
                onDismiss: () {},
                onResume: (_) {},
                loadStills: () async => ScreensaverStills(ScreensaverStillsStatus.ready, stills),
                stillPath: _path,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    final show = tester.widget<ScreensaverSlideshow>(find.byType(ScreensaverSlideshow));
    expect(show.slideCount, 2, reason: 'stills at 5 and 15 min, before the 20 min pause point');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
