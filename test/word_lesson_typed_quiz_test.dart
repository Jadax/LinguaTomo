import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/word_bank.dart';
import 'package:linguatomo/models/app_models.dart';
import 'package:linguatomo/providers/word_progress_state.dart';
import 'package:linguatomo/views/word_lesson_view.dart';

/// Advanced+ lessons swap multiple-choice recognition for typed romaji
/// production recall — the app's first quiz format that actually demands
/// recalling the word rather than picking it out of a list. This pins the
/// happy path (correct typed answer advances) and the near-miss path
/// (whitespace/case differences still count as correct).
void main() {
  Future<void> pumpAdvancedLesson(WidgetTester tester, Word word) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    // Typed mode only activates once the learner is past their first lesson.
    await container
        .read(wordProgressProvider.notifier)
        .completeWord('s_01');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: WordLessonView(words: [word])),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // A brand-new word still opens on the introduce (teach) screen; advance
    // past it to reach the typed quiz step.
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('a correctly typed romaji answer is accepted', (tester) async {
    final word = wordBankById['a_01']!;
    await pumpAdvancedLesson(tester, word);

    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), word.romaji);
    await tester.tap(find.text('Check'));
    await tester.pump();

    expect(find.text('Correct!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('extra whitespace and case do not fail a correct answer', (
    tester,
  ) async {
    final word = wordBankById['a_01']!;
    await pumpAdvancedLesson(tester, word);

    await tester.enterText(find.byType(TextField), '  ${word.romaji.toUpperCase()}  ');
    await tester.tap(find.text('Check'));
    await tester.pump();

    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('a wrong typed answer reveals the correct romaji', (
    tester,
  ) async {
    final word = wordBankById['a_01']!;
    await pumpAdvancedLesson(tester, word);

    await tester.enterText(find.byType(TextField), 'totally wrong');
    await tester.tap(find.text('Check'));
    await tester.pump();

    expect(find.text('The answer: ${word.romaji}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
