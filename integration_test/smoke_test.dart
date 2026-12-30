import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:linguatomo/main.dart' as app;

/// On-device smoke flow for LinguaTomo.
///
/// Run from the repo root on a booted Android emulator:
///   adb shell pm clear com.astraiva.linguatomo
///   flutter test integration_test/smoke_test.dart -d emulator-5554
///
/// Covers: fresh onboarding (Starter), completing the first word lesson
/// (introduce, quiz, results), dashboard, Memory Garden, writing studio and
/// Passport. Unit and widget tests in test/ remain the fast gate.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 20),
    String? reason,
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      await tester.pump(const Duration(milliseconds: 150));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail(reason ?? 'Timed out waiting for $finder');
  }

  Future<void> tapFinder(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    await tapFinder(tester, find.text(label).last);
  }

  String captureMeaning(WidgetTester tester) {
    final texts = tester.widgetList<Text>(find.byType(Text));
    for (final text in texts) {
      if (text.style?.fontSize == 22 &&
          text.style?.fontWeight == FontWeight.w800 &&
          (text.data ?? '').trim().isNotEmpty) {
        return text.data!.trim();
      }
    }
    fail('Could not read the word meaning on the introduce screen');
  }

  Future<void> tapAnswer(WidgetTester tester, String label) async {
    final wells = find.byType(InkWell);
    final count = wells.evaluate().length;
    for (var i = 0; i < count; i++) {
      final texts = tester
          .widgetList<Text>(find.descendant(of: wells.at(i), matching: find.byType(Text)))
          .map((t) => t.data)
          .whereType<String>()
          .toList();
      if (texts.contains(label)) {
        await tapFinder(tester, wells.at(i));
        return;
      }
    }
    fail('Answer option "$label" was not found on screen');
  }

  testWidgets(
    'smoke: onboarding, first lesson, Memory Garden, writing and Passport',
    (tester) async {
      app.main();

      // The loading screen offers the level picker immediately. Pick Starter.
      await waitFor(
        tester,
        find.text('Starter'),
        reason: 'Loading level picker did not show',
      );
      await tapText(tester, 'Starter');

      // The dashboard shows the bottom navigation after the loading screen settles.
      await waitFor(
        tester,
        find.text('Learn'),
        timeout: const Duration(seconds: 25),
        reason: 'Dashboard did not open after choosing Starter',
      );
      expect(tester.takeException(), isNull);

      // Open Learn and start the first word lesson.
      await tapText(tester, 'Learn');
      await waitFor(
        tester,
        find.text('Start a word lesson'),
        reason: 'Learn hub did not show',
      );
      await tapText(tester, 'Start a word lesson');
      await waitFor(
        tester,
        find.text("Let's go!"),
        reason: 'First lesson start screen did not show',
      );
      expect(find.text('Your first lesson!'), findsOneWidget);
      await tapText(tester, "Let's go!");

      // Complete all five words: read the meaning, Got it!, pick that meaning.
      for (var i = 0; i < 5; i++) {
        await waitFor(
          tester,
          find.text('Got it!'),
          reason: 'Word ${i + 1} introduce screen did not show',
        );
        final meaning = captureMeaning(tester);
        await tapText(tester, 'Got it!');
        await waitFor(
          tester,
          find.text('What does this mean?'),
          reason: 'Word ${i + 1} quiz did not show',
        );
        await tapAnswer(tester, meaning);
        await tester.pump(const Duration(milliseconds: 300));
        final nextLabel = i == 4 ? 'See results' : 'Next word';
        await waitFor(
          tester,
          find.text(nextLabel),
          reason: 'Word ${i + 1} next button did not show',
        );
        await tapText(tester, nextLabel);
        await tester.pump(const Duration(milliseconds: 300));
      }

      await waitFor(
        tester,
        find.text('5 of 5 correct'),
        reason: 'Lesson results did not show the whole-lesson total',
      );
      expect(tester.takeException(), isNull);
      await tapText(tester, 'Continue');
      await waitFor(
        tester,
        find.text('Learn'),
        reason: 'Dashboard did not return after the lesson',
      );
      await tester.pump(const Duration(seconds: 2));

      // Memory Garden is now unlocked. Open it from the Nest tab.
      await tapText(tester, 'Nest');
      await waitFor(
        tester,
        find.textContaining('Memory Garden'),
        reason: 'Nest dashboard did not show the Memory Garden card',
      );
      await tapFinder(tester, find.textContaining('Memory Garden').first);
      await waitFor(
        tester,
        find.text('Memory Garden'),
        reason: 'Memory Garden screen did not open',
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.takeException(), isNull);

      await tapFinder(tester, find.byTooltip('Back').first);
      await tester.pump(const Duration(milliseconds: 500));

      // Writing studio.
      await tapText(tester, 'Write');
      await waitFor(
        tester,
        find.text('Practice writing'),
        reason: 'Writing studio did not show',
      );
      expect(tester.takeException(), isNull);

      // Passport.
      await tapText(tester, 'Passport');
      await waitFor(
        tester,
        find.text('Proficiency Passport'),
        reason: 'Passport did not show',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
