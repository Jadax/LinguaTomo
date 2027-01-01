import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/word_bank.dart';
import 'package:linguatomo/views/word_lesson_view.dart';

/// AppTesters feedback on the web build at 1280x720: the Next word button sat
/// partly below the fold, and a 4/5 results screen offered only Continue with
/// no way to retry the missed word.
void main() {
  testWidgets(
    'passed lesson offers retry missed words and keeps Next visible',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final words = wordBank.take(5).toList();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: WordLessonView(words: words)),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: 'initial');

      for (var i = 0; i < words.length; i++) {
        final word = words[i];
        final last = i == words.length - 1;
        final correct = i < 3;

        await tester.ensureVisible(find.text('Got it!'));
        await tester.tap(find.text('Got it!'));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'quiz start $i');

        final optionTexts = tester
            .widgetList<Text>(
              find.descendant(
                of: find.byType(InkWell),
                matching: find.byType(Text),
              ),
            )
            .map((text) => text.data ?? '')
            .toList();
        final target = correct
            ? word.english
            : optionTexts.firstWhere((text) => text != word.english);
        expect(optionTexts, contains(target));

        await tester.tap(find.text(target).last);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'answered $i');
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: 'settled $i');

        final nextLabel = last ? 'See results' : 'Next word';
        final nextButton = find.widgetWithText(FilledButton, nextLabel);
        expect(nextButton, findsOneWidget);
        final rect = tester.getRect(nextButton);
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.bottom, lessThanOrEqualTo(720));

        await tester.tap(nextButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: 'next $i');
      }

      expect(find.text('3 of 5 correct'), findsOneWidget);
      expect(find.text('3 × 10 XP = 30 XP'), findsOneWidget);
      expect(find.text('Retry 2 missed words'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Retry 2 missed words'));
      await tester.tap(find.text('Retry 2 missed words'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Got it!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
