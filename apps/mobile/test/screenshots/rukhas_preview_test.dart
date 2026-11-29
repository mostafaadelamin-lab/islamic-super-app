// Preview pictures (owner 2026-11-29): «الرُّخَص الشرعية» hub, the travel list and a topic with Ibn Baz's
// fatwas. iPhone 6.9" at 2x. Output: $RATTIL_SCREENSHOT_DIR/rukhas, or build/screenshots/rukhas.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rattil/domain/rukhas.dart';
import 'package:rattil/ui/rukhas_screen.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadContent);
  final outDir = Directory('${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/rukhas');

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

  testWidgets('preview: hub, travel, «قصر الصلاة»', (tester) async {
    tester.view.devicePixelRatio = 1;
    await pumpApp(tester, size: const Size(440, 956));
    final data = Rukhas.parse(File('assets/content/rukhas.v1.json').readAsStringSync());
    await pushScreen(tester, RukhasScreen(loader: () async => data));
    await tester.pumpAndSettle();
    await shot(tester, '01-hub');
    await tester.tap(find.byKey(const Key('rukhas.section-travel')));
    await tester.pumpAndSettle();
    await shot(tester, '02-travel');
    await tester.tap(find.byKey(const Key('rukhas.topic-qasr')));
    await tester.pumpAndSettle();
    await shot(tester, '03-qasr');
    final withAudio = data.topic('qasr')!.withAudio.first;
    await tester.scrollUntilVisible(find.byKey(Key('fatwa-${withAudio.id}-play')), 300);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -250));
    await tester.pumpAndSettle();
    await shot(tester, '04-qasr-audio');
  });
}
