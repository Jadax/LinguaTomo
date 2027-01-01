import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/exam_path_data.dart';
import '../data/word_bank.dart';
import '../models/app_models.dart';
import '../models/character_entry.dart';
import '../models/exam_path_models.dart';
import '../providers/app_state.dart';
import '../providers/exam_path_state.dart';
import '../providers/grammar_state.dart';
import '../providers/word_progress_state.dart';
import '../theme/app_theme.dart';
import 'conversation_practice_view.dart';
import 'grammar_library_view.dart';
import 'kana_quiz_view.dart';
import 'word_lesson_view.dart';
import 'writing_canvas_view.dart';

class ExamPathView extends ConsumerWidget {
  const ExamPathView({super.key});

  Future<void> _openKana(
    BuildContext context,
    WidgetRef ref,
    CharacterSet set,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KanaQuizView(
          set: set,
          onCompleted: (correct, total) async {
            final newlyPassed = await ref
                .read(examPathProvider.notifier)
                .recordKanaResult(set, correct, total);
            if (newlyPassed) {
              await ref.read(progressProvider.notifier).addXp(10);
            }
          },
        ),
      ),
    );
  }

  Future<void> _openPracticeCheck(BuildContext context, WidgetRef ref) async {
    final pool = [...wordsForTierInOrder(DifficultyTier.starter)]
      ..shuffle(math.Random());
    final picked = pool.take(10).toList();
    final result = await Navigator.of(context).push<LessonResult>(
      MaterialPageRoute(builder: (_) => WordLessonView(words: picked)),
    );
    if (result == null || !context.mounted) return;
    final newlyPassed = await ref
        .read(examPathProvider.notifier)
        .recordPracticeCheck(
          correct: result.correctCount,
          total: result.totalWords,
        );
    if (newlyPassed) {
      await ref.read(progressProvider.notifier).addXp(15);
    }
    if (!context.mounted) return;
    final best = ref.read(examPathProvider).practiceCheckBest;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newlyPassed
              ? 'Practice check passed: ${result.correctCount} of ${result.totalWords}. +15 XP'
              : 'Practice check saved: ${result.correctCount} of ${result.totalWords}. Best: $best/10',
        ),
      ),
    );
  }

  Future<void> _openAction(
    BuildContext context,
    WidgetRef ref,
    String stepId,
  ) async {
    switch (stepId) {
      case 'hiragana':
        await _openKana(context, ref, CharacterSet.hiragana);
      case 'katakana':
        await _openKana(context, ref, CharacterSet.katakana);
      case 'words':
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const WordLessonView()));
      case 'grammar':
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const GrammarLibraryView()));
      case 'speaking':
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ConversationPracticeView()),
        );
      case 'writing':
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const WritingCanvasView()));
      case 'practice':
        await _openPracticeCheck(context, ref);
    }
  }

  Future<void> _openSource(BuildContext context, ExamGoalGuide guide) async {
    try {
      final opened = await launchUrl(
        Uri.parse(guide.sourceUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the official page.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the official page.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(examPathProvider);
    final wordProgress = ref.watch(wordProgressProvider);
    final grammarPlanted = ref.watch(grammarGardenProvider).cards.length;
    final writingCharacters = ref
        .watch(writingProgressProvider)
        .bestScores
        .length;
    final steps = buildExamPathSteps(
      exam: exam,
      wordsLearned: wordProgress.wordsLearned,
      grammarPlanted: grammarPlanted,
      writingCharacters: writingCharacters,
    );
    final done = steps.where((step) => step.done).length;
    final guide = examGoalGuides[exam.goal]!;
    return Scaffold(
      appBar: AppBar(title: const Text('Japan Exam Path')),
      body: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'From zero to your first exam',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'One clear route for a beginner aged 12 and up. Start with Step 1 and let Leo show the next thing each day.',
            ),
            const SizedBox(height: 14),
            Text('My goal', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final goal in ExamGoal.values)
                  ChoiceChip(
                    label: Text(goal.label),
                    selected: exam.goal == goal,
                    onSelected: (_) =>
                        ref.read(examPathProvider.notifier).setGoal(goal),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              color: AppColors.bambooMist,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.flag_rounded, color: AppColors.matcha),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            exam.goal.label,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          '$done/${steps.length}',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(guide.summary),
                    const SizedBox(height: 8),
                    Text(
                      guide.tests,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(guide.workNote),
                    const SizedBox(height: 8),
                    for (final fact in guide.facts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•  '),
                            Expanded(child: Text(fact)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _openSource(context, guide),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(guide.sourceLabel),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.route_rounded),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your 7 checkpoints',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: steps.isEmpty ? 0 : done / steps.length,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      done == steps.length
                          ? 'All checkpoints done. Keep practising for your exam.'
                          : 'Next up: ${steps.firstWhere((step) => !step.done).title}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < steps.length; i++) ...[
              _ExamStepCard(
                number: i + 1,
                step: steps[i],
                onAction: () => _openAction(context, ref, steps[i].id),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            const _InfoCard(
              icon: Icons.work_outline_rounded,
              title: 'Work in Japan, honestly',
              children: [
                'A language certificate alone is not a work permit. Work routes such as Specified Skilled Worker need age 18 or older, a job offer, a skills test and a language threshold.',
                'Many job ads ask for N3 or higher. Use your school years to build N5, then N4, then N3, with speaking and writing practice beside the exam.',
                'Rules change. Check official sources with a parent, guardian or adviser before making plans.',
              ],
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.calendar_month_rounded,
              title: 'A simple week that works',
              children: [
                'Most days: 10 minutes of words and review in the Nest.',
                'Three days: one grammar idea and 5 minutes of speaking out loud.',
                'Two days: writing studio, plus one Starter word check at the weekend.',
                'One rest day is part of the plan. Missing a day does not reset your learning.',
              ],
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.psychology_alt_rounded,
              title: 'Why this path works',
              children: [
                'Short recall quizzes with instant feedback, spaced review, handwriting and speaking out loud use methods with strong learning evidence.',
                'The path is guided like a game, with clear steps and small wins. It has no hearts, no lost progress and no punishment for mistakes.',
                'LinguaTomo is not affiliated with JLPT, JFT-Basic or the Government of Japan. Scores here are practice estimates, not official results.',
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ExamStepCard extends StatelessWidget {
  const _ExamStepCard({
    required this.number,
    required this.step,
    required this.onAction,
  });

  final int number;
  final ExamStep step;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: step.done ? const Color(0xFFEFF5E8) : null,
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: step.done ? AppColors.matcha : AppColors.peach,
                child: step.done
                    ? const Icon(Icons.check_rounded, color: Colors.white)
                    : Text(
                        '$number',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      step.progressLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(step.icon, color: AppColors.persimmon),
            ],
          ),
          const SizedBox(height: 8),
          Text(step.description),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              onPressed: onAction,
              child: Text(step.actionLabel),
            ),
          ),
        ],
      ),
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<String> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.persimmon),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in children)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(line)),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Compact dashboard card: one obvious next checkpoint on the exam path.
class ExamPathCard extends ConsumerWidget {
  const ExamPathCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(examPathProvider);
    final wordProgress = ref.watch(wordProgressProvider);
    final grammarPlanted = ref.watch(grammarGardenProvider).cards.length;
    final writingCharacters = ref
        .watch(writingProgressProvider)
        .bestScores
        .length;
    final steps = buildExamPathSteps(
      exam: exam,
      wordsLearned: wordProgress.wordsLearned,
      grammarPlanted: grammarPlanted,
      writingCharacters: writingCharacters,
    );
    final done = steps.where((step) => step.done).length;
    final next = steps.where((step) => !step.done).firstOrNull;
    final allDone = next == null;
    return Card(
      color: AppColors.bambooMist,
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ExamPathView())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_rounded, color: AppColors.matcha),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'JAPAN EXAM PATH',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        color: AppColors.matcha,
                      ),
                    ),
                  ),
                  Text(
                    '${exam.goal.label} · $done/${steps.length}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                allDone ? 'All checkpoints done' : next.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                allDone
                    ? 'Keep practising for your exam and try the check again.'
                    : '${next.description} ${next.progressLabel}',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: steps.isEmpty ? 0 : done / steps.length,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
