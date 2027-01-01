import 'package:flutter/material.dart';

import '../models/exam_path_models.dart';

/// One checkpoint on the guided beginner route. Progress is always derived
/// from real learning activity, never from a tick box.
class ExamStep {
  const ExamStep({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.done,
    required this.progressLabel,
    required this.actionLabel,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool done;
  final String progressLabel;
  final String actionLabel;
}

const int examFirstWordsTarget = 20;
const int examGrammarTarget = 5;
const int examWritingTarget = 10;

List<ExamStep> buildExamPathSteps({
  required ExamPathState exam,
  required int wordsLearned,
  required int grammarPlanted,
  required int writingCharacters,
}) {
  final words = wordsLearned.clamp(0, examFirstWordsTarget);
  final grammar = grammarPlanted.clamp(0, examGrammarTarget);
  final writing = writingCharacters.clamp(0, examWritingTarget);
  final practiceBest = exam.practiceCheckBest.clamp(0, 10);
  return [
    ExamStep(
      id: 'hiragana',
      title: 'Hiragana check',
      description: 'Learn the first 46 sounds and pass a short reading quiz.',
      icon: Icons.text_fields_rounded,
      done: exam.hiraganaPassed,
      progressLabel: exam.hiraganaPassed ? 'Passed' : 'Aim for 8 of 10',
      actionLabel: exam.hiraganaPassed ? 'Practise again' : 'Start quiz',
    ),
    ExamStep(
      id: 'katakana',
      title: 'Katakana check',
      description: 'Read loanwords and names. Same short quiz format.',
      icon: Icons.translate_rounded,
      done: exam.katakanaPassed,
      progressLabel: exam.katakanaPassed ? 'Passed' : 'Aim for 8 of 10',
      actionLabel: exam.katakanaPassed ? 'Practise again' : 'Start quiz',
    ),
    ExamStep(
      id: 'words',
      title: 'First $examFirstWordsTarget words',
      description:
          'Short lessons with audio and pictures build your first base.',
      icon: Icons.style_rounded,
      done: words >= examFirstWordsTarget,
      progressLabel: '$words/$examFirstWordsTarget words',
      actionLabel: words >= examFirstWordsTarget
          ? 'Practise words'
          : 'Learn 5 words',
    ),
    ExamStep(
      id: 'grammar',
      title: 'First $examGrammarTarget grammar ideas',
      description:
          'Read a little, then plant it in the Memory Garden for review.',
      icon: Icons.menu_book_rounded,
      done: grammar >= examGrammarTarget,
      progressLabel: '$grammar/$examGrammarTarget lessons',
      actionLabel: 'Open grammar atlas',
    ),
    ExamStep(
      id: 'speaking',
      title: 'Speak out loud',
      description: 'Listen to a short exchange, repeat it aloud, then check.',
      icon: Icons.record_voice_over_rounded,
      done: exam.speakingPracticeCount > 0,
      progressLabel: exam.speakingPracticeCount > 0
          ? 'Practised ${exam.speakingPracticeCount} time${exam.speakingPracticeCount == 1 ? '' : 's'}'
          : 'One short conversation',
      actionLabel: 'Practise speaking',
    ),
    ExamStep(
      id: 'writing',
      title: 'Write $examWritingTarget characters',
      description: 'Trace and write from memory in the writing studio.',
      icon: Icons.draw_rounded,
      done: writing >= examWritingTarget,
      progressLabel: '$writing/$examWritingTarget characters',
      actionLabel: 'Open writing studio',
    ),
    ExamStep(
      id: 'practice',
      title: 'Starter word check',
      description: 'A 10-word multiple choice check to see what sticks.',
      icon: Icons.fact_check_rounded,
      done: exam.practiceCheckPassed,
      progressLabel: practiceBest == 0
          ? 'Best: not tried yet'
          : 'Best: $practiceBest/10',
      actionLabel: exam.practiceCheckPassed
          ? 'Retake the check'
          : 'Take the check',
    ),
  ];
}

class ExamGoalGuide {
  const ExamGoalGuide({
    required this.summary,
    required this.tests,
    required this.workNote,
    required this.facts,
    required this.sourceLabel,
    required this.sourceUrl,
  });

  final String summary;
  final String tests;
  final String workNote;
  final List<String> facts;
  final String sourceLabel;
  final String sourceUrl;
}

const examGoalGuides = <ExamGoal, ExamGoalGuide>{
  ExamGoal.jlptN5: ExamGoalGuide(
    summary:
        'A first recognised milestone for learners of Japanese. It checks basic classroom Japanese and does not test speaking or writing.',
    tests: 'Multiple choice: vocabulary and grammar, reading, and listening.',
    workNote:
        'Useful first step for school, confidence and later work goals. For work in Japan, keep going to N4 and then N3.',
    facts: [
      'Pass mark: 80 of 180, with at least 38/120 on the first combined section and 19/60 on listening.',
      'No speaking or writing section. LinguaTomo adds those beside the exam route.',
    ],
    sourceLabel: 'Official JLPT level summary',
    sourceUrl: 'https://www.jlpt.jp/e/about/levelsummary.html',
  ),
  ExamGoal.jlptN4: ExamGoalGuide(
    summary:
        'Elementary Japanese for familiar daily topics. N4 is the minimum language level for some work routes, but many job ads ask for N3 or higher.',
    tests: 'Multiple choice: vocabulary and grammar, reading, and listening.',
    workNote:
        'A language exam is not a work permit. Work routes such as Specified Skilled Worker need age 18 or older, a job offer, a skills test and a language threshold.',
    facts: [
      'Start by building the N5 foundations first. N4 grows vocabulary, grammar, reading and listening.',
      'Aim for N3 if you want more options at work. Keep speaking and writing practice going.',
    ],
    sourceLabel: 'Official JLPT test sections',
    sourceUrl: 'https://www.jlpt.jp/e/guideline/testsections.html',
  ),
  ExamGoal.jftBasic: ExamGoalGuide(
    summary:
        'A computer-based test for Japanese needed in everyday life and work. JFT-Basic has no oral test and no essay section.',
    tests:
        'Four multiple choice sections: Script and Vocabulary, Conversation and Expression, Listening, and Reading.',
    workNote:
        'JFT-Basic A2.2 is used for the Specified Skilled Worker route. It is not a test for children: work routes need age 18 or older.',
    facts: [
      'About 60 minutes and about 50 questions. Results are immediate.',
      'It tests practical daily Japanese. Build the same beginner base first, then practise reading and listening.',
    ],
    sourceLabel: 'Official JFT-Basic about page',
    sourceUrl: 'https://www.jpf.go.jp/jft-basic/e/about/index.html',
  ),
};
