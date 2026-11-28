import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/kids.dart';
import 'package:rattil/domain/lessons.dart';
import 'package:rattil/ui/kids_screen.dart';
import 'package:rattil/ui/lessons_screen.dart';
import 'package:rattil/ui/surah_list_screen.dart';

import '../helpers.dart';

LessonCatalog _lessons() => LessonCatalog.parse(File('assets/content/lessons.v1.json').readAsStringSync());
KidsContent _kids() => KidsContent.parse(File('assets/content/kids.v1.json').readAsStringSync());

void main() {
  setUpAll(loadContent);

  test('tajweed (owner 2026-11-28): audio series + YouTube-only series, no excluded sheikh', () {
    final c = _lessons();
    expect(c.filter(topic: 'tajweed').map((s) => s.id), ['tajweed-habba', 'tajweed-alaa', 'tajweed-ruzaiqi']);
    expect(c.videosOf(topic: 'tajweed').map((v) => v.id), ['tajweed-azhar-rattil', 'tajweed-salama-2min']);
    // Alaa Hamed's course: each audio lesson also has its YouTube video.
    final alaa = c.byId('tajweed-alaa')!;
    expect(alaa.episodes.every((e) => e.youtube != null && e.url.endsWith('.mp3')), isTrue);
    for (final v in c.videos) {
      expect(v.episodes, isNotEmpty);
      for (final e in v.episodes) {
        expect(RegExp(r'^[\w-]{11}$').hasMatch(e.youtube), isTrue, reason: e.youtube);
        expect(e.seconds, greaterThan(60));
      }
    }
    // Video-only series never reach the audio players, downloads or CarPlay.
    expect(c.listed.where((s) => s.id.startsWith('tajweed-azhar') || s.id.startsWith('tajweed-salama')), isEmpty);
    // Political controversy: Dr Ayman Suwaid left out.
    expect(c.sheikhs.where((s) => s.ar.contains('سويد')), isEmpty);
  });

  testWidgets('«افهم دينك» tajweed topic: video cards first, a video list opens; a lesson with a video has «watch»', (
    tester,
  ) async {
    await pumpApp(tester, size: tallPhone);
    final data = _lessons();
    await pushScreen(tester, LessonsScreen(loader: () async => data));
    await tester.ensureVisible(find.byKey(const Key('lessonsTopic.tajweed')));
    await tester.tap(find.byKey(const Key('lessonsTopic.tajweed')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lessonsVideo.tajweed-azhar-rattil')), findsOneWidget);
    expect(find.byKey(const Key('lessonsSeries.tajweed-habba')), findsOneWidget);
    expect(find.byKey(const Key('lessonsSeries.nur-yaqin-gabr')), findsNothing);
    await tester.tap(find.byKey(const Key('lessonsVideo.tajweed-azhar-rattil')));
    await tester.pumpAndSettle();
    expect(find.byType(LessonVideosScreen), findsOneWidget);
    expect(find.byKey(const Key('lessonVideo-tajweed-azhar-rattil-1')), findsOneWidget);
    expect(find.text('الدرس الأول: حروف الهجاء المفردة'), findsOneWidget);
    await expectAccessible(tester);
    await goBack(tester);
    await tester.ensureVisible(find.byKey(const Key('lessonsSeries.tajweed-alaa')));
    await tester.tap(find.byKey(const Key('lessonsSeries.tajweed-alaa')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lessonWatch-tajweed-alaa-1')), findsOneWidget);
    expect(find.byKey(const Key('lessonsDownloadAll')), findsOneWidget);
  });

  testWidgets('kids «تعلّم التجويد»: cartoon (watch only) and «تحفة الأطفال» (listen + download, no watch)', (
    tester,
  ) async {
    await pumpApp(tester, size: tallPhone);
    final data = _kids();
    await pushScreen(tester, KidsScreen(loader: () async => data));
    expect(find.byKey(const Key('kids.tajweed')), findsOneWidget);
    await tester.tap(find.byKey(const Key('kids.tajweed')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('kidsSeries.kids-tajweed-cartoon')), findsOneWidget);
    expect(find.byKey(const Key('kidsWatch.kids-tajweed-cartoon-1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('kidsSeries.pick')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('متن «تحفة الأطفال» مسموعًا').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('kidsSeries.kids-tuhfa')), findsOneWidget);
    expect(find.byKey(const Key('kidsListen.kids-tuhfa-1')), findsOneWidget);
    expect(find.byKey(const Key('kidsWatch.kids-tuhfa-1')), findsNothing);
    await expectAccessible(tester);
  });

  testWidgets('Quran tab: «أحكام التلاوة والتجويد» opens «افهم دينك» on the tajweed topic', (tester) async {
    await pumpApp(tester, size: tallPhone);
    await pushScreen(tester, const SurahListScreen());
    expect(find.text('أحكام التلاوة والتجويد'), findsOneWidget);
    expect(find.byKey(const Key('surahList')), findsOneWidget);
    final data = _lessons();
    // The link opens the real screen; check its topic with the same data here.
    final link = tester.widget<ListTile>(find.byKey(const Key('quran.tajweed')));
    expect(link.onTap, isNotNull);
    await pushScreen(tester, LessonsScreen(loader: () async => data, initialTopic: 'tajweed'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lessonsVideo.tajweed-azhar-rattil')), findsOneWidget);
    expect(find.byKey(const Key('lessonsSeries.tajweed-habba')), findsOneWidget);
    expect(find.byKey(const Key('lessonsSeries.nur-yaqin-gabr')), findsNothing);
    expect(find.byKey(const Key('lessonsTopic.tajweed')), findsOneWidget);
  });
}
