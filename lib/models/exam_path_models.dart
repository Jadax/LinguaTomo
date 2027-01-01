import 'package:flutter/foundation.dart';

/// First exam goals offered on the Japan Exam Path. These are study targets,
/// never claims that a learner is ready for an official certificate.
enum ExamGoal { jlptN5, jlptN4, jftBasic }

extension ExamGoalX on ExamGoal {
  String get label => switch (this) {
    ExamGoal.jlptN5 => 'JLPT N5',
    ExamGoal.jlptN4 => 'JLPT N4',
    ExamGoal.jftBasic => 'JFT-Basic',
  };

  String get shortDescription => switch (this) {
    ExamGoal.jlptN5 =>
      'First JLPT step. Basic words, grammar, reading and listening.',
    ExamGoal.jlptN4 =>
      'Elementary Japanese for more daily life and some work paths.',
    ExamGoal.jftBasic => 'A daily-life Japanese test used on some work routes.',
  };

  String get nextStep => switch (this) {
    ExamGoal.jlptN5 =>
      'After N5: keep going to N4 and add daily speaking and writing practice.',
    ExamGoal.jlptN4 =>
      'N4 is often a useful work target. Build N5 first, then extend grammar, kanji and listening.',
    ExamGoal.jftBasic =>
      'Build the same beginner foundations first, then practise daily-life reading and listening.',
  };
}

@immutable
class ExamPathState {
  const ExamPathState({
    this.goal = ExamGoal.jlptN5,
    this.kanaPassed = const {},
    this.speakingPracticeCount = 0,
    this.lastSpeakingDate = '',
    this.practiceCheckBest = 0,
  });

  final ExamGoal goal;

  /// Kana sets whose 10-question recognition quiz has been passed at 80% or
  /// higher: 'hiragana' and/or 'katakana'.
  final Set<String> kanaPassed;
  final int speakingPracticeCount;
  final String lastSpeakingDate;
  final int practiceCheckBest;

  bool get hiraganaPassed => kanaPassed.contains('hiragana');
  bool get katakanaPassed => kanaPassed.contains('katakana');
  bool get practiceCheckPassed => practiceCheckBest >= 8;

  ExamPathState copyWith({
    ExamGoal? goal,
    Set<String>? kanaPassed,
    int? speakingPracticeCount,
    String? lastSpeakingDate,
    int? practiceCheckBest,
  }) => ExamPathState(
    goal: goal ?? this.goal,
    kanaPassed: kanaPassed ?? this.kanaPassed,
    speakingPracticeCount: speakingPracticeCount ?? this.speakingPracticeCount,
    lastSpeakingDate: lastSpeakingDate ?? this.lastSpeakingDate,
    practiceCheckBest: practiceCheckBest ?? this.practiceCheckBest,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExamPathState &&
          goal == other.goal &&
          setEquals(kanaPassed, other.kanaPassed) &&
          speakingPracticeCount == other.speakingPracticeCount &&
          lastSpeakingDate == other.lastSpeakingDate &&
          practiceCheckBest == other.practiceCheckBest;

  @override
  int get hashCode => Object.hash(
    goal,
    Object.hashAllUnordered(kanaPassed),
    speakingPracticeCount,
    lastSpeakingDate,
    practiceCheckBest,
  );
}
