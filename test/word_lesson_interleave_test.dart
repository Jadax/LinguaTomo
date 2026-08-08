import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/word_bank.dart';
import 'package:linguatomo/providers/word_progress_state.dart';
import 'package:linguatomo/views/word_lesson_view.dart';

/// `_isReviewWord` used to be computed by position (`i >= newWordCount`),
/// which only matched interleaving's own append-at-the-end shape. Any other
/// caller passing an already-completed word directly — like the dashboard's
/// "practise words due for review" button — would then be misclassified as
/// new and forced back through the teach screen it doesn't need. This pins
/// the identity-based fix: a word already in `completedWords` must open
/// straight on the quiz step, regardless of position.
void main() {
  testWidgets(
    'a word already completed skips the introduce phase and opens on the quiz',
    (tester) async {
      final word = wordBankById['s_01']!;

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(wordProgressProvider.notifier).completeWord(word.id);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(home: WordLessonView(words: [word])),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      // Total steps for a single review-only word is 1 (quiz only), not the
      // 2 (introduce + quiz) a brand-new word would need.
      expect(find.text('Step 1 of 1'), findsOneWidget);
      // The quiz's answer options render immediately; there is no
      // "Let's go!" teach-screen button to tap through first.
      expect(find.byType(InkWell), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}
