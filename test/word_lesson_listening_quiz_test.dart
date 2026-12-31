import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/word_bank.dart';
import 'package:linguatomo/models/app_models.dart';
import 'package:linguatomo/providers/word_progress_state.dart';
import 'package:linguatomo/views/word_lesson_view.dart';

/// Elementary-tier lessons hide the meaning glyph so the auto-played audio
/// is the only way to identify the word - otherwise a "listening" quiz that
/// still shows the answer's category icon never tests listening at all. This
/// pins that the category icon is absent before answering and appears once
/// the learner has answered (so they still see a visual cue for the word).
void main() {
  Future<void> pumpElementaryLesson(WidgetTester tester, Word word) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    // Listening mode only activates once the learner is past their first lesson.
    await container.read(wordProgressProvider.notifier).completeWord('s_01');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: WordLessonView(words: [word])),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // Advance past the introduce (teach) screen to reach the quiz.
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the category icon is hidden before answering', (tester) async {
    final word = wordBankById['e_01']!;
    await pumpElementaryLesson(tester, word);

    expect(find.byIcon(word.category.icon), findsNothing);
    expect(find.byIcon(Icons.headphones_rounded), findsOneWidget);
    expect(
      find.text('Listen carefully, then choose the meaning!'),
      findsOneWidget,
    );
  });

  testWidgets('the category icon appears after answering', (tester) async {
    final word = wordBankById['e_01']!;
    await pumpElementaryLesson(tester, word);

    final correctOption = find.text(word.english);
    await tester.ensureVisible(correctOption);
    await tester.tap(correctOption);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byIcon(word.category.icon), findsOneWidget);
    expect(find.byIcon(Icons.headphones_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
