// Preview of «التطبيق» as its own entry in «المزيد» under the settings (owner 2026-11-28).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadContent);
  final outDir = Directory('${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/app-info');

  Future<void> shot(WidgetTester tester, String name) async {
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    final bytes = await tester.runAsync(() async {
      final ui.Image image = await layer.toImage(Offset.zero & view.size, pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    });
    outDir.createSync(recursive: true);
    File('${outDir.path}/$name.png').writeAsBytesSync(bytes!);
  }

  testWidgets('preview: more → settings + app, the app list, end of settings', (tester) async {
    tester.view.devicePixelRatio = 1;
    await pumpApp(tester, size: const Size(390, 844), prefs: {'theme': 'light'});
    await goToTab(tester, 5);
    await tester.scrollUntilVisible(find.byKey(const Key('more.app')), 200, scrollable: find.byType(Scrollable).first);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await shot(tester, '1-more');
    await tester.tap(find.byKey(const Key('more.app')));
    await tester.pumpAndSettle();
    await shot(tester, '2-app');
    await goBack(tester);
    await tester.tap(find.byKey(const Key('more.settings')));
    await tester.pumpAndSettle();
    await tester.drag(settingsScroll, const Offset(0, -6000));
    await tester.pumpAndSettle();
    await shot(tester, '3-settings-end');
  });
}
