// Preview pictures of tajweed (owner 2026-11-28): «أحكام التلاوة والتجويد» in «افهم دينك» and «تعلّم التجويد» for kids.
// Output: $RATTIL_SCREENSHOT_DIR/tajweed, or build/screenshots/tajweed.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/app_services.dart';
import 'package:rattil/domain/lessons.dart';
import 'package:rattil/domain/kids.dart';
import 'package:rattil/ui/lessons_screen.dart';
import 'package:rattil/ui/kids_screen.dart';
import 'package:rattil/ui/surah_list_screen.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadContent);
  final outDir = Directory('${Platform.environment['RATTIL_SCREENSHOT_DIR'] ?? 'build/screenshots'}/tajweed');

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

  LessonCatalog lessons() => LessonCatalog.parse(File('assets/content/lessons.v1.json').readAsStringSync());
  KidsContent kids() => KidsContent.parse(File('assets/content/kids.v1.json').readAsStringSync());
  const size = Size(440, 956);

  Future<void> openTopic(WidgetTester tester) async {
    final data = lessons();
    await pushScreen(tester, LessonsScreen(loader: () async => data));
    await tester.ensureVisible(find.byKey(const Key('lessonsTopic.tajweed')));
    await tester.tap(find.byKey(const Key('lessonsTopic.tajweed')));
    await tester.pumpAndSettle();
  }

  testWidgets('adults: the tajweed topic in «افهم دينك»', (tester) async {
    tester.view.devicePixelRatio = 1;
    await pumpApp(tester, size: size);
    await openTopic(tester);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -10000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 10000));
    await tester.pumpAndSettle();
    await shot(tester, '01-afham-tajweed-top');
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await shot(tester, '02-afham-tajweed-more');
  });

  testWidgets('adults: a video-only series and a lesson series with «watch»', (tester) async {
    tester.view.devicePixelRatio = 1;
    await pumpApp(tester, size: size);
    await openTopic(tester);
    await tester.tap(find.byKey(const Key('lessonsVideo.tajweed-azhar-rattil')));
    await tester.pumpAndSettle();
    await shot(tester, '03-afham-azhar-videos');
    await goBack(tester);
    await tester.ensureVisible(find.byKey(const Key('lessonsSeries.tajweed-alaa')));
    await tester.tap(find.byKey(const Key('lessonsSeries.tajweed-alaa')));
    await tester.pumpAndSettle();
    await shot(tester, '04-afham-alaa-listen-watch-download');
  });

  testWidgets('kids: the hub tile, the cartoon and «تحفة الأطفال»', (tester) async {
    tester.view.devicePixelRatio = 1;
    await pumpApp(tester, size: size);
    final data = kids();
    await pushScreen(tester, KidsScreen(loader: () async => data));
    await tester.ensureVisible(find.byKey(const Key('kids.tajweed')));
    await tester.pumpAndSettle();
    await shot(tester, '05-kids-hub-tajweed-tile');
    await tester.tap(find.byKey(const Key('kids.tajweed')));
    await tester.pumpAndSettle();
    await shot(tester, '06-kids-tajweed-cartoon');
    await tester.tap(find.byKey(const Key('kidsSeries.pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متن «تحفة الأطفال» مسموعًا').last);
    await tester.pumpAndSettle();
    await shot(tester, '07-kids-tuhfa-listen-download');
  });

  testWidgets('Quran tab: the tajweed link above the index', (tester) async {
    tester.view.devicePixelRatio = 1;
    await pumpApp(tester, size: size);
    await pushScreen(tester, const SurahListScreen());
    await tester.pumpAndSettle();
    await shot(tester, '08-quran-tab-tajweed-link');
    final data = lessons();
    await pushScreen(tester, LessonsScreen(loader: () async => data, initialTopic: 'tajweed'));
    await tester.pumpAndSettle();
    await shot(tester, '09-quran-tab-opens-tajweed');
  });
}
