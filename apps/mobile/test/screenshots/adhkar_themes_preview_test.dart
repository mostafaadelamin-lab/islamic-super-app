// Preview pictures (owner 2026-11-29): the five ornamented adhkar themes, the settings sheet that picks them,
// and the list view. iPhone 6.9" at 2x. Output: $RATTIL_SCREENSHOT_DIR/adhkar-themes, or
// build/screenshots/adhkar-themes.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rattil/domain/adhkar.dart';
import 'package:rattil/ui/adhkar_ornaments.dart';
import 'package:rattil/ui/adhkar_screen.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadContent);
  final outDir = Directory('${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/adhkar-themes');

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

  const size = Size(440, 956);

  testWidgets('preview: the five ornamented themes', (tester) async {
    tester.view.devicePixelRatio = 1;
    final app = await pumpApp(tester, size: size);
    final s = app.services;
    await s.settings.setAdhkarCards(true);
    expect(s.settings.adhkarBg, 'gold');
    await pushScreen(tester, const AdhkarSessionScreen(initial: AdhkarSession.morning));
    var n = 1;
    for (final id in adhkarOrnaments.keys) {
      await s.settings.setAdhkarBg(id);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adhkarOrnamentRing')), findsWidgets);
      await shot(tester, '0${n++}-app-$id');
    }
    await s.settings.setAdhkarBg('gold');
    await tester.tap(find.byKey(const Key('adhkarSettings')));
    await tester.pumpAndSettle();
    await shot(tester, '06-app-settings-sheet');
    // Owner 2026-11-29: the five ornamented pictures share one row, and «تم» closes the sheet.
    final ys = adhkarOrnaments.keys
        .map((id) => tester.getTopLeft(find.byKey(Key('adhkarBgPick-$id'))).dy.round())
        .toSet();
    expect(ys, hasLength(1));
    expect(find.byKey(const Key('adhkarSettingsDone')), findsOneWidget);
    await tester.tap(find.byKey(const Key('adhkarSettingsDone')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('adhkarSettingsSheet')), findsNothing);
    await s.settings.setAdhkarCards(false);
    await s.settings.setAdhkarBg('indigo');
    await tester.pumpAndSettle();
    await shot(tester, '07-app-list-indigo');
    await s.settings.setAdhkarCards(true);
  });
}
