// Preview pictures of the bottom player slid down (owner 2026-11-30), iPhone 6.9" size at 2x.
// Output: $RATTIL_SCREENSHOT_DIR/docked-player-min, or build/screenshots/docked-player-min.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/sharawi.dart';
import 'package:rattil/ui/sharawi_screen.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadContent);
  final outDir = Directory(
    '${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/docked-player-min',
  );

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

  testWidgets('preview: home with a lesson playing, player open then slid down', (tester) async {
    tester.view.devicePixelRatio = 1;
    final backend = FakeNarrationBackend();
    await pumpApp(tester, size: const Size(440, 956), prefs: const {'theme': 'light'}, narration: backend);
    final data = SharawiTafsir.parse(File('assets/content/sharawi.v1.json').readAsStringSync());
    final fatiha = data.bySurah(1)!;
    await pushScreen(tester, SharawiSurahScreen(surah: fatiha));
    await tester.tap(find.byKey(Key('sharawi-${fatiha.lessons[1].id}')));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    backend.emit(const Duration(minutes: 7, seconds: 48));
    await tester.pumpAndSettle();
    await shot(tester, 'app-1-open');
    await tester.tap(find.byKey(const Key('narrationHandle')));
    await tester.pumpAndSettle();
    await shot(tester, 'app-2-slid-down');
  });
}
