import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/data/exam_path_data.dart';
import 'package:linguatomo/models/character_entry.dart';
import 'package:linguatomo/models/exam_path_models.dart';
import 'package:linguatomo/providers/app_state.dart';
import 'package:linguatomo/providers/exam_path_state.dart';
import 'package:linguatomo/views/conversation_practice_view.dart';
import 'package:linguatomo/views/exam_path_view.dart';

void main() {
  test('exam path saves kana, speaking, goal and practice results', () async {
    final hiveDirectory = Directory.systemTemp.createTempSync(
      'linguatomo_exam_test_',
    );
    Hive.init(hiveDirectory.path);
    await Hive.openBox<dynamic>(StorageKeys.userData);
    addTearDown(() async {
      await Hive.close();
      if (hiveDirectory.existsSync()) {
        hiveDirectory.deleteSync(recursive: true);
      }
    });
    var container = ProviderContainer();
    final notifier = container.read(examPathProvider.notifier);
    expect(container.read(examPathProvider).goal, ExamGoal.jlptN5);

    await notifier.setGoal(ExamGoal.jftBasic);
    expect(
      await notifier.recordKanaResult(CharacterSet.hiragana, 7, 10),
      isFalse,
    );
    expect(container.read(examPathProvider).hiraganaPassed, isFalse);
    expect(
      await notifier.recordKanaResult(CharacterSet.hiragana, 8, 10),
      isTrue,
    );
    expect(
      await notifier.recordKanaResult(CharacterSet.hiragana, 10, 10),
      isFalse,
    );
    expect(
      await notifier.recordKanaResult(CharacterSet.katakana, 9, 10),
      isTrue,
    );

    expect(await notifier.recordSpeakingPractice(), isTrue);
    expect(await notifier.recordSpeakingPractice(), isFalse);
    expect(container.read(examPathProvider).speakingPracticeCount, 2);

    expect(await notifier.recordPracticeCheck(correct: 7, total: 10), isFalse);
    expect(container.read(examPathProvider).practiceCheckBest, 7);
    expect(await notifier.recordPracticeCheck(correct: 8, total: 10), isTrue);
    expect(await notifier.recordPracticeCheck(correct: 6, total: 10), isFalse);
    expect(container.read(examPathProvider).practiceCheckBest, 8);
    container.dispose();

    container = ProviderContainer();
    final restored = container.read(examPathProvider);
    expect(restored.goal, ExamGoal.jftBasic);
    expect(restored.hiraganaPassed, isTrue);
    expect(restored.katakanaPassed, isTrue);
    expect(restored.speakingPracticeCount, 2);
    expect(restored.practiceCheckBest, 8);
    expect(restored.practiceCheckPassed, isTrue);
    container.dispose();
  });

  test('exam path steps are derived from real learner evidence', () {
    final steps = buildExamPathSteps(
      exam: const ExamPathState(
        kanaPassed: {'hiragana'},
        speakingPracticeCount: 1,
        practiceCheckBest: 8,
      ),
      wordsLearned: 25,
      grammarPlanted: 5,
      writingCharacters: 12,
    );
    expect(steps.map((step) => step.id), [
      'hiragana',
      'katakana',
      'words',
      'grammar',
      'speaking',
      'writing',
      'practice',
    ]);
    expect(steps.every((step) => step.done), isFalse);
    expect(steps.firstWhere((step) => step.id == 'hiragana').done, isTrue);
    expect(steps.firstWhere((step) => step.id == 'katakana').done, isFalse);
    expect(
      steps.firstWhere((step) => step.id == 'words').progressLabel,
      '20/20 words',
    );
    expect(steps.firstWhere((step) => step.id == 'grammar').done, isTrue);
    expect(
      steps.firstWhere((step) => step.id == 'practice').progressLabel,
      'Best: 8/10',
    );
  });

  testWidgets('exam path shows the zero start route and switches goal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ExamPathView()),
      ),
    );
    await tester.pump();

    expect(find.text('From zero to your first exam'), findsOneWidget);
    expect(find.text('Your 7 checkpoints'), findsOneWidget);
    expect(find.text('Hiragana check'), findsOneWidget);
    expect(find.text('Work in Japan, honestly'), findsOneWidget);

    await tester.ensureVisible(find.text('JFT-Basic'));
    await tester.tap(find.text('JFT-Basic'));
    await tester.pump();

    expect(container.read(examPathProvider).goal, ExamGoal.jftBasic);
    expect(find.textContaining('computer-based test'), findsOneWidget);
    expect(find.text('Official JFT-Basic about page'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('speaking practice records and gives one daily XP bonus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ConversationPracticeView()),
      ),
    );
    await tester.pump();

    final sayButton = find.text('I said it out loud').first;
    await tester.ensureVisible(sayButton);
    await tester.tap(sayButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(examPathProvider).speakingPracticeCount, 1);
    expect(container.read(progressProvider).xp, 5);
    expect(find.textContaining('+5 XP'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    final sayAgain = find.text('I said it out loud').first;
    await tester.ensureVisible(sayAgain);
    await tester.tap(sayAgain);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(examPathProvider).speakingPracticeCount, 2);
    expect(container.read(progressProvider).xp, 5);
    expect(find.text('Speaking practice saved.'), findsOneWidget);
  });
}
