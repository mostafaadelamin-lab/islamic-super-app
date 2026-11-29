import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/kids.dart';
import 'package:rattil/domain/ruqyah_section.dart';
import 'package:rattil/ui/ruqyah_hub_screen.dart';
import 'package:rattil/ui/ruqyah_screen.dart';

import '../helpers.dart';

RuqyahSection _sec() => RuqyahSection.parse(
  File('assets/content/ruqyah.v1.json').readAsStringSync(),
  KidsContent.parse(File('assets/content/kids.v1.json').readAsStringSync()),
);

void main() {
  setUpAll(loadContent);

  test('ruqyah section: 37 kinds of the sheikh, valid verse ranges, every recording on rattilwasalli.com', () async {
    final sec = _sec();
    final q = (await loadContent()).quran;
    expect(sec.habashiTypes.length, 37);
    expect(sec.habashiTypes.where((p) => p.audio != null).length, 35);
    for (final id in ['short', 'full', 'ibn-baz', 'jamia', 'sihr-steps', 'kids-short', 'kids-full']) {
      expect(sec.byId(id), isNotNull, reason: id);
    }
    for (final p in sec.pages) {
      if (p.audio != null) expect(p.audio!.url, startsWith('https://rattilwasalli.com/ruqyah-audio/'), reason: p.id);
      for (final i in p.ruqyah.items) {
        switch (i) {
          case RuqyahQuran(:final range):
            expect(range.from <= range.to && range.to <= q.surah(range.surah).ayahCount, isTrue, reason: p.id);
          case RuqyahDua(:final text, :final source):
            expect(text, isNotEmpty, reason: p.id);
            expect(source, isNotEmpty, reason: '${p.id}: $text');
          case RuqyahNote(:final text):
            expect(text, isNotEmpty);
        }
      }
    }
    // The Mu'awwidhat are read three times in al-Qahtani's «الرقية الجامعة».
    final jamia = sec.byId('jamia')!.ruqyah.items;
    expect(jamia.whereType<RuqyahQuran>().where((x) => x.range.surah == 114 && x.repeat == 3), isNotEmpty);
  });

  testWidgets('hub: evidence, the short and full cards, all kinds, books and kids', (tester) async {
    await pumpApp(tester, size: tallPhone);
    final sec = _sec();
    await pushScreen(tester, RuqyahHubScreen(loader: () async => sec));
    for (final k in ['evidence', 'main.short', 'main.full', 'types', 'ibn-baz']) {
      expect(find.byKey(Key('ruqyahHub.$k')), findsOneWidget, reason: k);
    }
    await tester.scrollUntilVisible(find.byKey(const Key('ruqyahHub.kids-full')), 300);
    await tester.tap(find.byKey(const Key('ruqyahHub.main.short')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ruqyahPage.short')), findsOneWidget);
    expect(find.byKey(const Key('ruqyah.audio')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a repeated passage has its counter: three taps and it is done', (tester) async {
    await pumpApp(tester, size: tallPhone);
    final p = _sec().byId('kids-short')!;
    await pushScreen(tester, RuqyahPageScreen(page: p));
    final i = p.ruqyah.items.indexWhere((x) => x is RuqyahQuran && x.repeat == 3);
    expect(i, greaterThanOrEqualTo(0));
    final counter = find.descendant(of: find.byKey(Key('ruqyah.count.$i')), matching: find.byKey(const Key('ruqyah.counter')));
    await tester.scrollUntilVisible(counter, 300);
    for (var n = 0; n < 3; n++) {
      await tester.tap(counter);
      await tester.pump();
    }
    expect(find.descendant(of: find.byKey(Key('ruqyah.count.$i')), matching: find.text('تمّ')), findsWidgets);
  });

  testWidgets('an audio-only kind says so and offers its recording', (tester) async {
    await pumpApp(tester, size: tallPhone);
    final sec = _sec();
    await pushScreen(tester, RuqyahTypesScreen(sec: sec));
    await tester.tap(find.byKey(const Key('ruqyahTypes.ayn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ruqyah.audio')), findsOneWidget);
    expect(find.byKey(const Key('ruqyah.play')), findsNothing);
  });
}
