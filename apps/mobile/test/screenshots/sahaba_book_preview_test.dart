// Preview pictures of «الصحابة والقصص» as books (owner 2026-11-30): the shelf, a door's contents, pages.
// Output: $RATTIL_SCREENSHOT_DIR/sahaba-book, or build/screenshots/sahaba-book.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/sahaba.dart';
import 'package:rattil/ui/sahaba_screen.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadContent);
  final cat = SahabaCatalog.parse(File('assets/content/sahaba.v1.json').readAsStringSync());
  final outDir = Directory('${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/sahaba-book');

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

  for (final theme in ['light', 'dark']) {
    testWidgets('preview: shelf, contents and pages ($theme)', (tester) async {
      tester.view.devicePixelRatio = 1;
      await pumpApp(
        tester,
        size: const Size(390, 820),
        prefs: {'theme': theme, 'sahabaRead.abu-bakr': true, 'sahabaRead.umar': true, 'sahabaRead.ammar': true},
      );
      debugSetSahaba(cat);
      await pushScreen(tester, const SahabaHubScreen());
      await tester.pumpAndSettle();
      await shot(tester, '1-library-$theme');
      await tester.tap(find.byKey(const Key('sahaba.door.ten')));
      await tester.pumpAndSettle();
      await shot(tester, '2-contents-$theme');
      await tester.ensureVisible(find.byKey(const Key('sahaba.item.abu-ubayda')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sahaba.item.abu-ubayda')));
      await tester.pumpAndSettle();
      await shot(tester, '3-page1-$theme');
      await tester.tap(find.byKey(const Key('sahaba.pageNext')).last);
      await tester.pumpAndSettle();
      await shot(tester, '4-page2-$theme');
      var turns = 0;
      while (find.byKey(const Key('sahaba.end')).evaluate().isEmpty && turns < 60) {
        await tester.tap(find.byKey(const Key('sahaba.pageNext')).last);
        await tester.pumpAndSettle();
        turns++;
      }
      await shot(tester, '5-end-$theme');
    });
  }
}
