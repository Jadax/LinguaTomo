import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/achievement_data.dart';
import '../models/app_models.dart';
import 'app_state.dart';
import 'festival_state.dart';
import 'grammar_state.dart';
import 'word_progress_state.dart';

/// The single place where an [AchievementSnapshot] is assembled. Views must
/// use this provider rather than rebuilding the snapshot locally, so new
/// metrics only ever need one wiring point.
final achievementSnapshotProvider = Provider<AchievementSnapshot>((ref) {
  final progress = ref.watch(progressProvider);
  final grammar = ref.watch(grammarGardenProvider);
  final handwriting = ref.watch(handwritingHistoryProvider);
  final festivals = ref.watch(festivalMemoryProvider);
  final placed = ref.watch(nestDisplayProvider);
  final wordProgress = ref.watch(wordProgressProvider);
  return AchievementSnapshot(
    missions: progress.completedMissions.length,
    postcards: progress.completedPostcards.length,
    streak: progress.streak,
    handwritingAttempts: handwriting.length,
    bestHandwriting: handwriting.fold(
      0,
      (best, item) => item.score > best ? item.score : best,
    ),
    grammarPlanted: grammar.cards.length,
    grammarReviews: grammar.reviewCount,
    cultureEvidence: progress.skillEvidence[SkillArea.culture] ?? 0,
    interactionEvidence: progress.skillEvidence[SkillArea.interaction] ?? 0,
    xp: progress.xp,
    festivalsCelebrated: celebratedFestivalIds(festivals).length,
    seasonsCelebrated: celebratedSeasons(festivals).length,
    summerFestivals: summerFestivalCount(festivals),
    winterFestivals: winterFestivalCount(festivals),
    nestItemsPlaced: placed.length,
    wordsLearned: wordProgress.wordsLearned,
    wordLessonsCompleted: wordProgress.wordLessonHistory.length,
    perfectLessons: wordProgress.perfectLessonCount,
    wordStreak: wordProgress.wordStreak,
    categoriesCompleted: wordProgress.categoriesCompleted,
    tiersUnlocked: DifficultyTier.values.indexOf(wordProgress.currentTier) + 1,
    postcardsUnlocked: wordProgress.postcardsUnlocked,
  );
});

/// Every achievement currently unlocked, in catalogue order.
final unlockedAchievementsProvider = Provider<List<AchievementDefinition>>((
  ref,
) {
  final snapshot = ref.watch(achievementSnapshotProvider);
  return achievements.where((item) => item.unlocked(snapshot)).toList();
});

/// The single closest achievement a learner hasn't unlocked yet, by
/// remaining distance to its target — the "almost there" progress teaser
/// that makes a near-term goal visible, rather than achievements only ever
/// being something to discover after the fact in a locked/unlocked grid.
/// Secret achievements are excluded: revealing exactly how close someone is
/// to a surprise defeats the surprise.
final nextAchievementProvider = Provider<AchievementDefinition?>((ref) {
  final snapshot = ref.watch(achievementSnapshotProvider);
  AchievementDefinition? closest;
  var closestRemaining = 1 << 30;
  for (final item in achievements) {
    if (item.secret || item.unlocked(snapshot)) continue;
    final remaining = item.target - item.progress(snapshot);
    if (remaining < closestRemaining) {
      closestRemaining = remaining;
      closest = item;
    }
  }
  return closest;
});
