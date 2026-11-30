import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/data/printed_mushaf.dart';
import 'package:rattil/ui/page_reader_screen.dart';

import '../helpers.dart';

/// Owner 2026-11-27: the Madina font is the default; «تغيير الخط» opens three choices (switch the font, download
/// this surah, download the whole Mushaf once), and a download shows its progress at the top of the reader.
void main() {
  setUpAll(() async {
    await loadContent();
    PrintedMushaf.tajweedEnabled = true;
  });
  tearDown(() {
    PrintedMushaf.instance.debugSetProgress();
    PrintedMushaf.tajweed.debugSetProgress();
  });

  testWidgets('«تغيير الخط» opens the three choices and switches the font', (tester) async {
    PrintedMushaf.instance.debugSetProgress(saved: 0);
    final app = await pumpApp(
      tester,
      size: const Size(390, 844),
      prefs: {'reader.hintShown': 9, 'reader.guideDone': true, 'mushaf.printed.v3': true},
    );
    await pushScreen(tester, const PageReaderScreen(initialPage: 50));
    await tester.tap(find.byKey(const Key('readerPrinted')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mushafFontMenu')), findsOneWidget);
    expect(find.text('التبديل إلى الخط العثماني'), findsOneWidget);
    expect(find.text('تحميل سورة آل عمران كاملة'), findsOneWidget);
    expect(find.text('تحميل المصحف كامل مرة واحدة'), findsOneWidget);
    expect(find.textContaining('ميجا'), findsNothing); // no file size (owner)
    await tester.tap(find.byKey(const Key('fontOptSwitch')));
    await tester.pumpAndSettle();
    expect(app.services.settings.mushafPrinted, isFalse);
  });

  testWidgets('a running download shows its progress at the top', (tester) async {
    final pm = PrintedMushaf.instance;
    await pumpApp(
      tester,
      size: const Size(390, 844),
      prefs: {'reader.hintShown': 9, 'reader.guideDone': true, 'mushaf.printed.v3': true},
    );
    await pushScreen(tester, const PageReaderScreen(initialPage: 3));
    expect(find.byKey(const Key('printedDownloadBar')), findsNothing);
    pm.debugSetProgress(saved: 0, done: 250);
    await tester.pump();
    expect(find.byKey(const Key('printedDownloadBar')), findsOneWidget);
    expect(find.textContaining('٢٥٠'), findsOneWidget);
    pm.debugSetProgress(saved: PrintedMushaf.pages);
    await tester.pump();
    expect(find.text('محفوظ على الجهاز'), findsOneWidget);
  });

  // Owner 2026-11-30: «المصحف المجوّد», a fourth choice; the colour key shows while it is the font in use.
  testWidgets('«المصحف المجوّد» switches to the tajweed fonts and back', (tester) async {
    final app = await pumpApp(
      tester,
      size: const Size(390, 844),
      prefs: {'reader.hintShown': 9, 'reader.guideDone': true, 'mushaf.printed.v3': false},
    );
    await pushScreen(tester, const PageReaderScreen(initialPage: 50));
    await tester.tap(find.byKey(const Key('readerPrinted')));
    await tester.pumpAndSettle();
    expect(find.text('المصحف المجوّد (ملوّن بأحكام التجويد)'), findsOneWidget);
    expect(find.byKey(const Key('tajweedLegend')), findsNothing);
    await tester.tap(find.byKey(const Key('fontOptTajweed')));
    await tester.pumpAndSettle();
    expect(app.services.settings.mushafPrinted, isTrue);
    expect(app.services.settings.mushafTajweed, isTrue);
    expect(PrintedMushaf.of(tajweed: true).familyOf(50), 'QCF4P50');

    await tester.tap(find.byKey(const Key('readerPrinted')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tajweedLegend')), findsOneWidget);
    expect(find.text('مدّ لازم ٦ حركات'), findsOneWidget);
    expect(find.text('المستخدم الآن: المصحف المجوّد'), findsOneWidget);
    await tester.tap(find.byKey(const Key('fontOptTajweed')));
    await tester.pumpAndSettle();
    expect(app.services.settings.mushafTajweed, isFalse);
    expect(app.services.settings.mushafPrinted, isTrue);
  });

  // Hidden until a sheikh has reviewed the tajweed fonts (owner 2026-11-30).
  testWidgets('«المصحف المجوّد» stays hidden while it is switched off', (tester) async {
    PrintedMushaf.tajweedEnabled = false;
    addTearDown(() => PrintedMushaf.tajweedEnabled = true);
    final app = await pumpApp(
      tester,
      size: const Size(390, 844),
      prefs: {'reader.hintShown': 9, 'reader.guideDone': true, 'mushaf.printed.v3': true, 'mushaf.tajweed': true},
    );
    await pushScreen(tester, const PageReaderScreen(initialPage: 50));
    await tester.tap(find.byKey(const Key('readerPrinted')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fontOptTajweed')), findsNothing);
    expect(PrintedMushaf.of(tajweed: app.services.settings.mushafTajweed), same(PrintedMushaf.instance));
  });
}
