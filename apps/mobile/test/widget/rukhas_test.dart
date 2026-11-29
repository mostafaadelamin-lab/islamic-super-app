import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/rukhas.dart';
import 'package:rattil/ui/rukhas_screen.dart';

import '../helpers.dart';

Rukhas _read() => Rukhas.parse(File('assets/content/rukhas.v1.json').readAsStringSync());

void main() {
  setUpAll(loadContent);

  test('content: travel, prayer, fasting and the general page; every fatwa is Ibn Baz\'s from binbaz.org.sa', () {
    final r = _read();
    expect(r.sections.map((s) => s.id), ['travel', 'prayer', 'fasting', 'general']);
    expect(r.sourceUrl, 'https://binbaz.org.sa');
    final topics = [for (final s in r.sections) ...s.topics];
    expect(topics.map((t) => t.id).toSet().length, topics.length);
    final ids = <int>{};
    for (final t in topics) {
      expect(t.fatwas, isNotEmpty, reason: t.id);
      for (final f in t.fatwas) {
        expect(ids.add(f.id), isTrue, reason: 'fatwa ${f.id} listed twice');
        expect(f.url, startsWith('https://binbaz.org.sa/fatwas/${f.id}/'));
        expect(runsText(f.question).trim(), isNotEmpty, reason: '${f.id}');
        expect(f.answer.map(runsText).join().trim().length, greaterThan(20), reason: '${f.id}');
        if (f.audio != null) expect(f.audio, startsWith('https://files.zadapps.info/binbaz.org.sa/'));
        final all = [runsText(f.question), ...f.answer.map(runsText), ...f.notes].join();
        // Honorific glyphs of the site's font were turned into words; no private-use characters left.
        expect(RegExp('[-]').hasMatch(all), isFalse, reason: '${f.id}');
        // The page's labels are not part of the text.
        expect(runsText(f.question).startsWith('السؤال:'), isFalse);
        expect(runsText(f.answer.first).startsWith('الجواب:'), isFalse);
        // Every footnote marker has its footnote.
        for (final p in [f.question, ...f.answer]) {
          for (final run in p.where((x) => x.kind == RunKind.footnote)) {
            expect(run.footnote, inInclusiveRange(1, f.notes.length), reason: '${f.id}');
          }
        }
      }
    }
    // Owner's outline (2026-11-29).
    for (final id in [
      'qasr', 'jam', 'distance', 'khuff', 'travel-fast', 'vehicle', 'jumuah', //
      'sick', 'tayammum', 'rain', 'jabira', 'khawf', 'excuses',
      'fast-sick', 'fast-travel', 'pregnant', 'elderly', 'taking',
    ]) {
      expect(r.topic(id), isNotNull, reason: id);
    }
    expect(topics.expand((t) => t.withAudio).length, greaterThanOrEqualTo(30));
  });

  testWidgets('hub → travel → «قصر الصلاة»: the fatwa text, the sheikh\'s recording, the source; recent list', (
    tester,
  ) async {
    final backend = FakeNarrationBackend();
    await pumpApp(tester, size: tallPhone, narration: backend);
    final data = _read();
    await pushScreen(tester, RukhasScreen(loader: () async => data));
    await tester.pumpAndSettle();
    expect(find.text('الرُّخَص الشرعية'), findsWidgets);
    expect(find.byKey(const Key('rukhas.intro')), findsOneWidget);
    for (final id in ['travel', 'prayer', 'fasting', 'general']) {
      expect(find.byKey(Key('rukhas.section-$id')), findsOneWidget, reason: id);
    }
    await tester.tap(find.byKey(const Key('rukhas.section-travel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rukhas.topic-qasr')), findsOneWidget);
    // Chips switch the category in place.
    await tester.tap(find.byKey(const Key('rukhas.chip-fasting')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rukhas.topic-pregnant')), findsOneWidget);
    await tester.tap(find.byKey(const Key('rukhas.chip-travel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rukhas.topic-qasr')));
    await tester.pumpAndSettle();

    final qasr = data.topic('qasr')!;
    final first = qasr.fatwas.first;
    expect(find.byKey(Key('fatwa-${first.id}')), findsOneWidget);
    expect(find.text(first.title), findsOneWidget);
    expect(find.byKey(Key('fatwa-${first.id}-source')), findsOneWidget);
    final withAudio = qasr.withAudio.first;
    await tester.ensureVisible(find.byKey(Key('fatwa-${withAudio.id}-play')));
    await tester.tap(find.byKey(Key('fatwa-${withAudio.id}-play')));
    await tester.pumpAndSettle();
    expect(backend.loaded.last, withAudio.audio);
    await tester.scrollUntilVisible(find.byKey(const Key('rukhas.next')), 300);
    expect(find.text('التالي: الجمع بين الصلاتين'), findsOneWidget);

    // Back at the hub, the topic is under «آخر ما قرأت».
    Navigator.of(tester.element(find.byKey(const Key('rukhasTopic')))).pop();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byKey(const Key('rukhasSection')))).pop();
    await tester.pumpAndSettle();
    expect(find.text('آخر ما قرأت'), findsOneWidget);
    expect(find.byKey(const Key('rukhas.topic-qasr')), findsOneWidget);
  });

  testWidgets('the intro card opens the general page', (tester) async {
    await pumpApp(tester, size: tallPhone);
    final data = _read();
    await pushScreen(tester, RukhasScreen(loader: () async => data));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rukhas.intro')));
    await tester.pumpAndSettle();
    expect(find.text('الأخذ برخص الله'), findsWidgets);
    expect(find.byKey(Key('fatwa-${data.topic('taking')!.fatwas.first.id}')), findsOneWidget);
  });
}
