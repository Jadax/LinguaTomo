import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/local_store.dart';
import '../models/app_models.dart';
import '../models/character_entry.dart';
import '../models/exam_path_models.dart';

class ExamPathNotifier extends Notifier<ExamPathState> {
  static const _key = 'exam_path_v1';

  @override
  ExamPathState build() {
    final raw = localStore?.get(_key);
    if (raw is! Map) return const ExamPathState();
    final goalName = '${raw['goal'] ?? ''}';
    final goal =
        ExamGoal.values.where((item) => item.name == goalName).firstOrNull ??
        ExamGoal.jlptN5;
    final rawKana = raw['kanaPassed'];
    final kana = rawKana is Iterable
        ? rawKana.map((item) => '$item').toSet()
        : <String>{};
    return ExamPathState(
      goal: goal,
      kanaPassed: kana,
      speakingPracticeCount: _asInt(raw['speakingPracticeCount']),
      lastSpeakingDate: '${raw['lastSpeakingDate'] ?? ''}',
      practiceCheckBest: _asInt(raw['practiceCheckBest']).clamp(0, 10),
    );
  }

  static int _asInt(dynamic value) => value is num ? value.toInt() : 0;

  Future<void> _persist() async {
    await localStore?.put(_key, {
      'goal': state.goal.name,
      'kanaPassed': state.kanaPassed.toList(),
      'speakingPracticeCount': state.speakingPracticeCount,
      'lastSpeakingDate': state.lastSpeakingDate,
      'practiceCheckBest': state.practiceCheckBest,
    });
  }

  Future<void> setGoal(ExamGoal goal) async {
    if (state.goal == goal) return;
    state = state.copyWith(goal: goal);
    await _persist();
  }

  /// Records a kana quiz result. Passing needs 8 of 10 correct. Returns true
  /// only the first time a set is passed so the caller can award XP once.
  Future<bool> recordKanaResult(
    CharacterSet set,
    int correct,
    int total,
  ) async {
    if (total <= 0 || correct / total < .8) return false;
    final key = switch (set) {
      CharacterSet.hiragana => 'hiragana',
      CharacterSet.katakana => 'katakana',
      _ => null,
    };
    if (key == null || state.kanaPassed.contains(key)) return false;
    state = state.copyWith(kanaPassed: {...state.kanaPassed, key});
    await _persist();
    return true;
  }

  /// Saves one out-loud conversation practice. Returns true on the first
  /// practice of the local day, so the small daily XP reward is not farmed.
  Future<bool> recordSpeakingPractice() async {
    final today = dateKey(DateTime.now());
    final firstToday = state.lastSpeakingDate != today;
    state = state.copyWith(
      speakingPracticeCount: state.speakingPracticeCount + 1,
      lastSpeakingDate: today,
    );
    await _persist();
    return firstToday;
  }

  /// Stores the best result out of 10 for the short practice check. Returns
  /// true when this run first reaches the 8 of 10 pass mark.
  Future<bool> recordPracticeCheck({
    required int correct,
    required int total,
  }) async {
    if (total <= 0) return false;
    final scaled = ((correct / total) * 10).round().clamp(0, 10);
    final wasPassed = state.practiceCheckPassed;
    if (scaled > state.practiceCheckBest) {
      state = state.copyWith(practiceCheckBest: scaled);
      await _persist();
    }
    return !wasPassed && scaled >= 8;
  }
}

final examPathProvider = NotifierProvider<ExamPathNotifier, ExamPathState>(
  ExamPathNotifier.new,
);
