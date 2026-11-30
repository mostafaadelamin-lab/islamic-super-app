import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rattil/domain/sharawi.dart';
import 'package:rattil/ui/play_origin.dart';
import 'package:rattil/ui/sharawi_screen.dart';

import '../helpers.dart';

/// Owner 2026-11-30 (iPhone): with a lesson playing, the full player covered the bottom of the home
/// screen and could not be slid down. Now a handle (or a drag) folds it to one thin row and back.
void main() {
  setUpAll(loadContent);
  setUp(PlayOrigin.reset);

  Future<TestApp> playLessonThenLeave(WidgetTester tester) async {
    final backend = FakeNarrationBackend();
    final app = await pumpApp(tester, size: const Size(390, 844), narration: backend);
    final data = SharawiTafsir.parse(File('assets/content/sharawi.v1.json').readAsStringSync());
    final fatiha = data.bySurah(1)!;
    await pushScreen(tester, SharawiSurahScreen(surah: fatiha));
    await tester.tap(find.byKey(Key('sharawi-${fatiha.lessons[1].id}')));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('narrationBar')), findsOneWidget);
    return app;
  }

  testWidgets('the handle folds the bottom player to one row and brings it back', (tester) async {
    final app = await playLessonThenLeave(tester);
    expect(find.byKey(const Key('narrationSlider')), findsOneWidget);
    await tester.tap(find.byKey(const Key('narrationHandle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('narrationMini')), findsOneWidget);
    expect(find.byKey(const Key('narrationSlider')), findsNothing);
    expect(find.byKey(const Key('narrationToggle')), findsOneWidget);
    expect(find.byKey(const Key('narrationStop')), findsOneWidget);
    expect(app.services.settings.dockedPlayerMin, isTrue);
    // Still playing; pause / play from the thin row.
    expect(app.services.narration.isPlaying, isTrue);
    await tester.tap(find.byKey(const Key('narrationToggle')));
    await tester.pumpAndSettle();
    expect(app.services.narration.isPlaying, isFalse);
    await tester.tap(find.byKey(const Key('narrationHandle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('narrationMini')), findsNothing);
    expect(find.byKey(const Key('narrationSlider')), findsOneWidget);
  });

  testWidgets('dragging the player down folds it, dragging up opens it', (tester) async {
    await playLessonThenLeave(tester);
    await tester.fling(find.byKey(const Key('narrationTitle')), const Offset(0, 200), 1000);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('narrationMini')), findsOneWidget);
    await tester.fling(find.byKey(const Key('narrationMini')), const Offset(0, -200), 1000);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('narrationMini')), findsNothing);
  });

  testWidgets('the thin row still takes you back to the lesson', (tester) async {
    await playLessonThenLeave(tester);
    await tester.tap(find.byKey(const Key('narrationHandle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('narrationMiniOpen')));
    await tester.pumpAndSettle();
    expect(find.byType(SharawiSurahScreen), findsOneWidget);
  });
}
