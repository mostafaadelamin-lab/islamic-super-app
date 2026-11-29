import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/data/home_widget_sync.dart';
import 'package:rattil/data/shortcuts.dart';
import 'package:rattil/domain/khatma.dart';
import 'package:rattil/domain/quran.dart';
import 'package:rattil/ui/prayer_widget_card.dart';

import '../helpers.dart';

/// The seven home-screen widgets of 2026-11-29: their data in the widget JSON and the tap routing.
void main() {
  setUpAll(loadContent);

  Map<String, dynamic> data(TestApp app) => jsonDecode(HomeWidgetSync(app.services).build()) as Map<String, dynamic>;

  testWidgets('Hijri day, month and year apart for the Hijri date widget', (tester) async {
    final app = await pumpApp(tester);
    for (final d in (data(app)['days'] as List).cast<Map<String, dynamic>>()) {
      expect(d['hn'], inInclusiveRange(1, 30));
      expect(d['hy'], greaterThan(1440));
      expect(d['h'], contains(d['hm'] as String));
    }
  });

  testWidgets('ayahs: the exact Mushaf text, whole ayahs, short ones for the small widget', (tester) async {
    final app = await pumpApp(tester);
    final q = app.services.content.quran;
    final j = data(app);
    final small = (j['ays'] as List).cast<List<dynamic>>();
    final medium = (j['aym'] as List).cast<List<dynamic>>();
    expect(small, hasLength(HomeWidgetSync.shortAyahs.length));
    expect(medium, hasLength(HomeWidgetSync.shortAyahs.length + HomeWidgetSync.longAyahs.length));
    for (final a in [...small, ...medium]) {
      final s = a[3] as int, n = a[2] as int;
      expect(a[0], q.surah(s).ayahs[n - 1], reason: 'text must be the bundled KFGQPC text');
      expect(a[1], q.surah(s).nameAr);
    }
    for (final a in small) {
      expect((a[0] as String).length, lessThanOrEqualTo(64));
    }
    // From the user's bookmarks when that setting is on.
    await app.services.bookmarks.add(const AyahRef(2, 255));
    await app.services.bookmarks.add(const AyahRef(112, 1));
    await app.services.settings.setWidgetAyahFromBookmarks(true);
    final marked = (data(app)['aym'] as List).cast<List<dynamic>>();
    // Ayat al-Kursi is too long for the widget, so only al-Ikhlas.
    expect([for (final a in marked) '${a[3]}:${a[2]}'], ['112:1']);
  });

  testWidgets('dhikr: the app texts with their counts', (tester) async {
    final app = await pumpApp(tester);
    final dk = (data(app)['dk'] as List).cast<List<dynamic>>();
    final items = app.services.content.adhkar.items;
    expect(dk, isNotEmpty);
    for (final d in dk) {
      expect(items.any((i) => i.text == d[0] && i.meta.count == d[1]), isTrue);
    }
  });

  testWidgets('Mushaf: last page read and the khatma plan', (tester) async {
    final app = await pumpApp(tester);
    expect(data(app)['mu'], isNull);
    expect(data(app)['kh'], isNull);
    await app.services.settings.setLastRead(const AyahRef(2, 255));
    await app.services.khatma.start(Khatma.byDays('x', app.services.khatma.today, 30));
    final j = data(app);
    final mu = j['mu'] as Map<String, dynamic>;
    expect(mu['pg'], app.services.content.quran.pageOf(const AyahRef(2, 255)));
    expect(mu['sn'], 'البقرة');
    expect(mu['j'], 3);
    final kh = j['kh'] as Map<String, dynamic>;
    expect(kh['w'], 30);
    expect(kh['d'], 0);
    expect(kh['day'], 1);
    expect(kh['f'], 1);
    expect(kh['t'], greaterThan(1));
  });

  testWidgets('Ramadan and the Eids: upcoming dates in order', (tester) async {
    final app = await pumpApp(tester);
    final ss = (data(app)['ss'] as List).cast<List<dynamic>>();
    expect([for (final s in ss) s[0]], ['ramadan', 'fitr', 'adha']);
    final today = DateTime(fixedNow.year, fixedNow.month, fixedNow.day);
    DateTime first(List<dynamic> s) => DateTime.parse(s[2] as String);
    for (final s in ss) {
      expect(s.length, 4, reason: 'this year and the next');
      expect(first(s).isBefore(today), isFalse);
      expect(DateTime.parse(s[3] as String).difference(first(s)).inDays, inInclusiveRange(350, 360));
    }
    // 15 Jan 2026 (Rajab 1447): Ramadan in about a month, then Eid al-Fitr, then Eid al-Adha.
    expect(first(ss[0]).difference(today).inDays, inInclusiveRange(25, 40));
    expect(first(ss[1]).difference(first(ss[0])).inDays, inInclusiveRange(28, 30));
    expect(first(ss[2]).difference(first(ss[1])).inDays, inInclusiveRange(65, 71));
  });

  test('a widget tap opens the matching page', () {
    Uri u(String q) => Uri.parse('rattil://widget?homeWidget=1&$q');
    expect(widgetRequest(u('to=ayah&s=2&a=255')), 'ayah:2:255');
    expect(widgetRequest(u('to=mushaf&s=1&a=1')), 'ayah:1:1');
    expect(widgetRequest(u('to=adhkar&session=evening')), 'adhkar:evening');
    expect(widgetRequest(u('to=adhkar&session=morning')), 'adhkar:morning');
    expect(widgetRequest(u('to=hisn&id=sleep')), 'hisn:sleep');
    expect(widgetRequest(u('to=hisn&id=../x')), 'adhkar');
    expect(widgetRequest(u('to=tasbih')), 'tasbih');
    expect(widgetRequest(u('to=khatma')), 'khatma');
    expect(widgetRequest(u('to=home')), isNull);
    expect(widgetRequest(null), isNull);
  });

  testWidgets('settings card lists the seven widgets and the bookmarks switch', (tester) async {
    final app = await pumpApp(
      tester,
      size: tallPhone,
      deviceSetup: FakeDeviceSetup(isAndroid: false, isIos: true, exact: false),
    );
    await pushScreen(tester, const Scaffold(body: SingleChildScrollView(child: PrayerWidgetCard())));
    await tester.pumpAndSettle();
    for (var i = 0; i < 7; i++) {
      expect(find.byKey(Key('widgetName$i')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('widgetAyahBookmarks')));
    await tester.pumpAndSettle();
    expect(app.services.settings.widgetAyahFromBookmarks, isTrue);
  });
}
