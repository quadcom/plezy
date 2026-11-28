import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/screens/media_detail/poster_cover.dart';

/// local/plans/cast-row-cutoff.md: a row only fades where the big poster really
/// hangs over it.
void main() {
  const window = Size(1000, 800);
  const posterLeft = 700.0;

  Future<RenderPosterCover> pumpRow(WidgetTester tester, {required double posterBottom, required double rowTop}) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final posterKey = GlobalKey();
    final insets = <double>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned(
              left: 50,
              right: 16,
              top: rowTop,
              height: 200,
              child: PosterCover(
                posterKey: posterKey,
                posterLeft: posterLeft,
                windowRight: window.width,
                fadeWidth: 100,
                color: Colors.black,
                onTrailingInsetChanged: insets.add,
                child: const SizedBox.expand(key: Key('row')),
              ),
            ),
            Positioned(
              left: posterLeft,
              top: 0,
              width: 280,
              height: posterBottom,
              child: SizedBox.expand(key: posterKey),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    return tester.renderObject<RenderPosterCover>(find.byType(PosterCover));
  }

  testWidgets('no cover when the poster ends above the row', (tester) async {
    final cover = await pumpRow(tester, posterBottom: 300, rowTop: 400);
    expect(cover.covered, isFalse);
  });

  testWidgets('no cover when the poster only grazes the top of the row', (tester) async {
    // Covers 50 of 200: a quarter.
    final cover = await pumpRow(tester, posterBottom: 450, rowTop: 400);
    expect(cover.covered, isFalse);
  });

  testWidgets('a cover when the poster hangs over most of the row, starting before its edge', (tester) async {
    final cover = await pumpRow(tester, posterBottom: 560, rowTop: 400);
    expect(cover.covered, isTrue);
  });
}
