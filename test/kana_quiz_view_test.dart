import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/character_data.dart';
import 'package:linguatomo/models/character_entry.dart';
import 'package:linguatomo/views/kana_quiz_view.dart';

/// Hiragana/katakana were browse-only with no way to test recall. This pins
/// the happy path of the new self-quiz: ten questions, answering each one
/// advances, and the results screen appears with a real score at the end.
void main() {
  testWidgets('answering all ten questions reaches the results screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: KanaQuizView(set: CharacterSet.hiragana)),
    );
    await tester.pump();

    for (var question = 0; question < 10; question++) {
      expect(find.text('Quiz me'), findsNothing);
      // Tap the first answer option, whichever it is.
      final options = find.byType(InkWell);
      expect(options, findsWidgets);
      await tester.tap(options.first);
      await tester.pump();

      final nextLabel = question < 9 ? 'Next' : 'See results';
      await tester.ensureVisible(find.text(nextLabel));
      await tester.tap(find.text(nextLabel));
      await tester.pump();
    }

    expect(find.text('Done'), findsOneWidget);
    expect(find.textContaining('of 10 correct'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('every hiragana entry has a non-empty reading for distractor pools', () {
    for (final entry in characterLibrary[CharacterSet.hiragana]!) {
      expect(entry.reading, isNotEmpty);
    }
  });
}
