import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/kids_learn.dart';
import 'package:rattil/domain/lessons.dart';
import 'package:rattil/domain/sahaba.dart';
import 'package:rattil/ui/lessons_screen.dart';
import 'package:rattil/ui/sahaba_kids_screen.dart';
import 'package:rattil/ui/sahaba_screen.dart';

import '../helpers.dart';

SahabaCatalog _read() => SahabaCatalog.parse(File('assets/content/sahaba.v1.json').readAsStringSync());

String _plain(String s) => s.replaceAll(RegExp('[ً-ْٰـ]'), '');

void main() {
  setUpAll(loadContent);
  final cat = _read();

  test('catalog: seven doors, the Ten in order, every story has text, a book and a page', () {
    expect(cat.groups.map((g) => g.id), ['ten', 'sahaba', 'women', 'tabiin', 'prophets', 'seerah', 'sunnah']);
    expect(cat.inGroup('ten').map((s) => s.id), [
      'abu-bakr', 'umar', 'uthman', 'ali', 'talha', 'zubayr', 'abdurrahman-awf', 'saad', 'said-zayd', 'abu-ubayda', //
    ]);
    expect(cat.stories.length, greaterThanOrEqualTo(160));
    expect(cat.sunnah.length, 15);
    expect(cat.prophets.length, 15);
    expect(cat.stories.map((s) => s.id).toSet().length, cat.stories.length);
    for (final s in cat.stories) {
      expect(s.paras.length, greaterThanOrEqualTo(2), reason: s.id);
      expect(cat.books[s.book], isNotNull, reason: s.id);
      expect(s.page, isNotNull, reason: s.id);
      // Every word-meaning marker has its meaning from the book's footnotes.
      for (final p in s.paras) {
        for (final m in SahabaPara.marker.allMatches(p.text)) {
          expect(s.notes[m.group(1)], isNotNull, reason: '${s.id} ${m.group(1)}');
        }
      }
    }
    // Al-Huwaini is never a source of audio (owner 2026-11-29).
    for (final x in [...cat.stories, ...cat.sunnah, ...cat.prophets]) {
      for (final a in x.audio) {
        expect(a.sheikh, isNot(contains('الحويني')));
        expect(a.url, startsWith('https://'));
      }
    }
    expect(cat.listenable.length, greaterThanOrEqualTo(45));
  });

  test('every quiz answer is proved by a sentence copied from the story itself', () {
    var n = 0;
    for (final x in [...cat.stories, ...cat.sunnah]) {
      final q = x.quiz;
      if (q == null) continue;
      expect(q.items.length, 3, reason: x.id);
      expect(q.approved, isTrue, reason: '${x.id}: owner approved all quizzes 2026-11-30');
      final text = _plain(switch (x) {
        final SahabaStory s => s.paras.map((p) => p.plain).join('\n'),
        final SunnahStory s => s.hadith,
        _ => '',
      });
      for (final i in q.items) {
        n++;
        expect(i.options.length, 3);
        expect(i.answer, inInclusiveRange(0, 2));
        var proof = _plain(i.proof);
        if (proof.startsWith('… ')) proof = proof.substring(2);
        if (proof.endsWith(' …')) proof = proof.substring(0, proof.length - 2);
        expect(text.contains(proof.trim()), isTrue, reason: '${x.id}: ${i.proof}');
      }
    }
    expect(n, greaterThanOrEqualTo(75));
  });

  test('«قصة اليوم» changes every day and is the same all day', () {
    final a = cat.ofDay(DateTime(2026, 12, 1, 6));
    expect(cat.ofDay(DateTime(2026, 12, 1, 23))!.id, a!.id);
    final week = {for (var d = 1; d <= 7; d++) cat.ofDay(DateTime(2026, 12, d))!.id};
    expect(week.length, 7);
  });

  testWidgets('«افهم دينك» → the section: doors, a story with its source, word meaning, ✓ when read, quiz', (
    tester,
  ) async {
    final app = await pumpApp(tester, size: tallPhone);
    debugSetSahaba(cat);
    final lessons = LessonCatalog.parse(File('assets/content/lessons.v1.json').readAsStringSync());
    await pushScreen(tester, LessonsScreen(loader: () async => lessons));
    expect(find.byKey(const Key('sahaba.entry')), findsOneWidget);
    await tester.tap(find.byKey(const Key('sahaba.entry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sahaba.ofDay')), findsOneWidget);
    for (final g in ['ten', 'sahaba', 'women', 'tabiin', 'prophets', 'seerah', 'sunnah']) {
      expect(find.byKey(Key('sahaba.door.$g')), findsOneWidget, reason: g);
    }
    await tester.tap(find.byKey(const Key('sahaba.door.ten')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sahaba.tenHadith')), findsOneWidget);
    expect(find.text('مقروءة'), findsWidgets);
    expect(find.text('مسموعة'), findsWidgets);
    await tester.tap(find.byKey(const Key('sahaba.item.abu-ubayda')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sahaba.listen')), findsOneWidget);
    expect(find.textContaining('صور من حياة الصحابة'), findsWidgets);
    // A dotted word opens its meaning from the book's footnotes.
    final story = cat.byId('abu-ubayda')! as SahabaStory;
    expect(story.notes, isNotEmpty);
    await tester.drag(find.byKey(const Key('sahaba.read')), const Offset(0, -40000));
    await tester.pumpAndSettle();
    expect(app.services.settings.storyRead('abu-ubayda'), isTrue);
    expect(find.byKey(const Key('sahaba.next')), findsNothing, reason: 'last of the Ten');
    // Quiz (approved by the owner 2026-11-30: shown everywhere, no «pending» mark).
    await tester.drag(find.byKey(const Key('sahaba.read')), const Offset(0, 40000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختبر نفسك'));
    await tester.pumpAndSettle();
    expect(story.quiz!.approved, isTrue);
    expect(find.byKey(const Key('quiz.pending')), findsNothing);
    for (var i = 0; i < 3; i++) {
      final q = story.quiz!.items[i];
      await tester.tap(find.byKey(Key('quiz.option.${q.answer}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('quiz.proof')), findsOneWidget);
      await tester.tap(find.byKey(const Key('quiz.next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('quiz.result')), findsOneWidget);
    expect(app.services.settings.quizBest('abu-ubayda'), 3);
  });

  testWidgets('a story from the Sunnah shows the hadith, its grade and explanation', (tester) async {
    await pumpApp(tester, size: tallPhone);
    await pushScreen(tester, SahabaListScreen(catalog: cat, group: cat.groups.last));
    await tester.tap(find.byKey(const Key('sahaba.item.ghar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sunnah.hadith')), findsOneWidget);
    expect(find.text('الشرح الميسّر'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('sahaba.next')), 400, scrollable: find.byType(Scrollable).last);
    expect(find.byKey(const Key('sahaba.next')), findsOneWidget);
  });

  testWidgets('kids «ركن الأبطال»: books, quiz stars, a card won with three stars', (tester) async {
    await pumpApp(tester, size: tallPhone, prefs: {'sahabaQuiz.abu-bakr': 3, 'sahabaQuiz.umar': 1});
    debugSetSahaba(cat);
    final learn = KidsLearnContent.parse(File('assets/content/kids-learn.v1.json').readAsStringSync());
    await pushScreen(tester, KidsHeroesScreen(books: () async => learn));
    expect(find.byKey(const Key('heroes.books')), findsOneWidget);
    await tester.tap(find.byKey(const Key('heroes.tab.quiz')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('heroes.totalStars')), findsOneWidget);
    await tester.tap(find.byKey(const Key('heroes.tab.cards')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('heroes.card.abu-bakr')), findsOneWidget);
    expect(find.byKey(const Key('heroes.locked.umar')), findsOneWidget);
  });
}
