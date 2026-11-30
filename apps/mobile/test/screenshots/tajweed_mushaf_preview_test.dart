// Preview pictures of «المصحف المجوّد» (owner 2026-11-30): Mushaf pages in the QCF v4 tajweed page fonts, light and
// dark theme, and «تغيير الخط» with the colour key.
// Output: $RATTIL_SCREENSHOT_DIR/tajweed-mushaf, or build/screenshots/tajweed-mushaf.
// Needs the page fonts: set RATTIL_TAJWEED_FONT_DIR to a folder with p2.ttf, p50.ttf and p562.ttf (v4 colrv1 ttf).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/data/printed_mushaf.dart';
import 'package:rattil/ui/page_reader_screen.dart';

import '../helpers.dart';

void main() {
  setUpAll(() async {
    await loadContent();
    PrintedMushaf.tajweedEnabled = true;
  });
  final outDir = Directory('${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/tajweed-mushaf');
  final fontDir = Platform.environment['RATTIL_TAJWEED_FONT_DIR'];
  const pages = [2, 50, 562];

  Future<void> shot(WidgetTester tester, String name) async {
    final view = tester.binding.renderViews.first;
    void repaint(RenderObject o) {
      o.markNeedsPaint();
      o.visitChildren(repaint);
    }

    debugDisableShadows = false;
    repaint(view);
    await tester.pump();
    final layer = view.debugLayer! as OffsetLayer;
    final bytes = await tester.runAsync(() async {
      final ui.Image image = await layer.toImage(Offset.zero & view.size, pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data!.buffer.asUint8List();
    });
    debugDisableShadows = true;
    repaint(view);
    await tester.pump();
    outDir.createSync(recursive: true);
    File('${outDir.path}/$name.png').writeAsBytesSync(bytes!);
  }

  Future<void> loadFonts(WidgetTester tester) async {
    for (final p in pages) {
      final bytes = File('$fontDir/p$p.ttf').readAsBytesSync();
      await tester.runAsync(() async {
        await (FontLoader(
          PrintedMushaf.family(p, tajweed: true),
        )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      });
    }
    final layout = PrintedLayout.parse(File('assets/content/mushaf-printed.v1.json').readAsStringSync());
    PrintedMushaf.tajweed.debugMarkReady(layout, pages);
  }

  for (final theme in ['light', 'dark']) {
    for (final page in pages) {
      testWidgets('preview: tajweed page $page, $theme', (tester) async {
        if (fontDir == null) return;
        await loadFonts(tester);
        tester.view.devicePixelRatio = 1;
        PageReaderScreen.startFullScreen = true;
        addTearDown(() => PageReaderScreen.startFullScreen = false);
        await pumpApp(
          tester,
          size: const Size(390, 844),
          prefs: {'theme': theme, 'reader.hintShown': 9, 'mushaf.printed.v3': true, 'mushaf.tajweed': true},
          audio: FakeAudioBackend(),
        );
        await pushScreen(tester, PageReaderScreen(initialPage: page));
        await tester.pumpAndSettle();
        await shot(tester, 'page-$page-$theme');
      });
    }
  }

  testWidgets('preview: «تغيير الخط» with the colour key', (tester) async {
    if (fontDir == null) return;
    await loadFonts(tester);
    tester.view.devicePixelRatio = 1;
    await pumpApp(
      tester,
      size: const Size(390, 844),
      prefs: {
        'theme': 'light',
        'reader.hintShown': 9,
        'reader.guideDone': true,
        'mushaf.printed.v3': true,
        'mushaf.tajweed': true,
      },
      audio: FakeAudioBackend(),
    );
    await pushScreen(tester, const PageReaderScreen(initialPage: 50));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('readerPrinted')));
    await tester.pumpAndSettle();
    await shot(tester, 'font-menu');
  });
}
