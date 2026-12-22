import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/mpv/font_loader.dart';

/// Makes player start-up skip the real subtitle-font unpack for this test.
///
/// Start-up runs `configureSubtitleFonts()`, which in a test with a fresh
/// [FakePathProvider] folder reads two font assets (about 17 MB) and writes
/// them to disk. That is real file work, not driven by the fake clock, so when
/// several test processes unpack at once it can outlast `pumpUntil`'s frame
/// budget and the test fails with nothing started (PLAN_SHA_96). The loader
/// still answers with a font folder, so start-up sets `sub-fonts-dir` and
/// `sub-font` as in the app; only the file work is skipped. The real unpack
/// keeps its own coverage in test/mpv/font_loader_test.dart.
void installFakeSubtitleFonts({String fontDir = '/fake/subtitle_fonts'}) {
  SubtitleFontLoader.debugLoadOverride = () async => fontDir;
  addTearDown(SubtitleFontLoader.resetForTesting);
}
