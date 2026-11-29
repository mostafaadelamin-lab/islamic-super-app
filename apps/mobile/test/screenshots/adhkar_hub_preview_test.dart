// Preview pictures (owner 2026-11-29): the reorganized adhkar tab (a clean index) and Hisn al-Muslim with
// its two groups of categories. iPhone 6.9" at 2x. Output: $RATTIL_SCREENSHOT_DIR/adhkar-hub, or
// build/screenshots/adhkar-hub.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rattil/ui/hisn_screen.dart';
import 'package:rattil/ui/adhkar_screen.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadContent);
  final outDir = Directory('${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/adhkar-hub');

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

  testWidgets('preview: adhkar tab and Hisn al-Muslim', (tester) async {
    tester.view.devicePixelRatio = 1;
    await pumpApp(tester, size: size);
    await pushScreen(tester, const AdhkarScreen());
    expect(find.byKey(const Key('adhkarHub.sessions')), findsOneWidget);
    expect(find.byKey(const Key('adhkarHub.now')), findsOneWidget);
    expect(find.byKey(const Key('adhkarHub.sleep')), findsNothing, reason: 'the daily adhkar live in Hisn al-Muslim');
    await shot(tester, '01-app-adhkar-tab');
    await tester.tap(find.byKey(const Key('adhkarHub.hisn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hisnSection-sleep')), findsOneWidget);
    await shot(tester, '02-app-hisn');
    await tester.tap(find.byKey(const Key('hisnSection-sleep')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('hisnSection-all')),
      200,
      scrollable: find.descendant(of: find.byKey(const Key('hisnList')), matching: find.byType(Scrollable)).first,
    );
    await shot(tester, '03-app-hisn-sleep');
    expect(find.byType(HisnScreen), findsOneWidget);
  });
}
