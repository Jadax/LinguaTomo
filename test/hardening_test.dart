import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:hive/hive.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/data/word_bank.dart';
import 'package:linguatomo/providers/grammar_state.dart';
import 'package:linguatomo/providers/kanji_garden_state.dart';
import 'package:linguatomo/providers/sync_state.dart';
import 'package:linguatomo/providers/word_progress_state.dart';
import 'package:linguatomo/views/dashboard_view.dart';
import 'package:linguatomo/views/review_view.dart';
import 'package:linguatomo/views/word_lesson_view.dart';

class _StaleKanjiGarden extends KanjiGardenNotifier {
  @override
  KanjiGarden build() => KanjiGarden(
    cards: {'☃': fsrs.Card(cardId: 7)},
  );
}

Future<void> _pumpNext(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(FilledButton, label).last;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _pumpNext(tester);
}

/// Picks a quiz option by label from the answer InkWell cards on screen.
Future<void> _pickOption(WidgetTester tester, String label) async {
  final inkWells = find.byType(InkWell);
  final count = tester.widgetList(inkWells).length;
  for (var i = 0; i < count; i++) {
    final texts = tester
        .widgetList<Text>(
          find.descendant(of: inkWells.at(i), matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .toList();
    if (texts.contains(label)) {
      final target = inkWells.at(i);
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await _pumpNext(tester);
      return;
    }
  }
  fail('Option "$label" was not on screen');
}

String _wrongOptionFor(WidgetTester tester, String correct) {
  final inkWells = find.byType(InkWell);
  final count = tester.widgetList(inkWells).length;
  for (var i = 0; i < count; i++) {
    final texts = tester
        .widgetList<Text>(
          find.descendant(of: inkWells.at(i), matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .whereType<String>()
        .toList();
    if (texts.isNotEmpty && !texts.contains(correct)) return texts.first;
  }
  fail('No wrong option was found for "$correct"');
}

void main() {
  group('word lesson retry', () {
    testWidgets(
      'words answered correctly before a retry are still credited as learned',
      (tester) async {
        final words = ['s_01', 's_02', 's_03', 's_04', 's_05']
            .map((id) => wordBankById[id]!)
            .toList();

        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(home: WordLessonView(words: words)),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        // First pass: the first two words are answered correctly, the last
        // three are answered wrong, which falls below the 3/5 pass gate.
        for (var i = 0; i < words.length; i++) {
          await _tapButton(tester, 'Got it!');
          final word = words[i];
          if (i < 2) {
            await _pickOption(tester, word.english);
          } else {
            await _pickOption(tester, _wrongOptionFor(tester, word.english));
          }
          await _tapButton(
            tester,
            i == words.length - 1 ? 'See results' : 'Next word',
          );
        }

        expect(find.text('Keep going!'), findsOneWidget);
        await tester.ensureVisible(find.text('Try again'));
        await tester.pump();
        await tester.tap(find.text('Try again'));
        await _pumpNext(tester);

        // Retry pass: the three missed words, all answered correctly.
        for (var i = 2; i < words.length; i++) {
          await _tapButton(tester, 'Got it!');
          await _pickOption(tester, words[i].english);
          await _tapButton(
            tester,
            i == words.length - 1 ? 'See results' : 'Next word',
          );
        }

        // The retry result reflects the whole lesson: all five words correct.
        expect(find.text('5 of 5 correct'), findsOneWidget);
        await _tapButton(tester, 'Continue');

        final progress = container.read(wordProgressProvider);
        expect(
          progress.completedWords,
          containsAll(words.map((w) => w.id)),
          reason: 'Words answered right in the first pass must still be learned',
        );
        expect(progress.wordCorrectCounts[words[0].id], 1);
        expect(progress.wordCorrectCounts[words[1].id], 1);
        expect(progress.wordCorrectCounts[words[4].id], 1);
        expect(
          progress.wordLessonHistory.last.split(',').toSet(),
          words.map((w) => w.id).toSet(),
        );
        expect(progress.perfectLessonCount, 1);
      },
    );
  });

  group('Memory Garden routing', () {
    testWidgets(
      'dashboard Continue opens the Memory Garden when only a kanji is due',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        await container.read(kanjiGardenProvider.notifier).plant('日');
        // The review screen waits on the bundled grammar catalogue future
        // before it can show a kanji card; load it with real async first.
        await tester.runAsync(
          () => container.read(grammarCatalogueProvider.future),
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: DashboardView())),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        final reviewButton = find.widgetWithText(FilledButton, 'Review 1');
        expect(reviewButton, findsOneWidget);
        await tester.ensureVisible(reviewButton);
        await tester.pump();
        await tester.tap(reviewButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        // Both the Memory Garden route title and the kanji card are present;
        // a word lesson would show the lesson intro instead.
        expect(find.text('Memory Garden'), findsOneWidget);
        expect(find.text('A kanji is ready'), findsOneWidget);
        expect(find.textContaining('Step '), findsNothing);
      },
    );

    testWidgets(
      'review view tolerates a stored kanji symbol missing from the library',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer(
          overrides: [
            kanjiGardenProvider.overrideWith(_StaleKanjiGarden.new),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: ReviewView()),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        // A stored symbol that no longer exists in the bundled library must
        // be skipped quietly instead of throwing from `firstWhere`.
        expect(tester.takeException(), isNull);
        expect(find.text('Memory Garden'), findsOneWidget);
        expect(find.text('A kanji is ready'), findsNothing);
      },
    );
  });

  group('cloud sync state', () {
    late Directory hiveDirectory;

    setUp(() async {
      hiveDirectory = Directory.systemTemp.createTempSync(
        'linguatomo_sync_forget_',
      );
      Hive.init(hiveDirectory.path);
      await Hive.openBox<dynamic>(StorageKeys.userData);
    });

    tearDown(() async {
      await Hive.close();
      if (hiveDirectory.existsSync()) {
        hiveDirectory.deleteSync(recursive: true);
      }
    });

    test('forgetCloudState clears the queued snapshot and last sync time', () async {
      final box = Hive.box<dynamic>(StorageKeys.userData);
      await box.put('cloud_sync_outbox', {'xp': 42});
      await box.put('cloud_last_sync', '2026-12-30T10:00:00.000Z');

      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(syncProvider.notifier).forgetCloudState();

      expect(box.get('cloud_sync_outbox'), isNull);
      expect(box.get('cloud_last_sync'), isNull);
      expect(container.read(syncProvider).lastSync, isNull);
      expect(container.read(syncProvider).status, SyncStatus.signedOut);
    });
  });
}
