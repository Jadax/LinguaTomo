import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/data/achievement_data.dart';
import 'package:linguatomo/data/word_bank.dart';
import 'package:linguatomo/models/app_models.dart';
import 'package:linguatomo/providers/achievement_state.dart';
import 'package:linguatomo/providers/word_progress_state.dart';

/// `starter_complete` used to unlock by reading `wordProgress.currentTier`,
/// which is a freely user-settable pointer (the onboarding and dashboard
/// level pickers call `setTier` with no gating). Choosing "Elementary" on
/// day one — without learning a single word — unlocked "Complete all 80
/// Starter words" for free. This pins the fix: the achievement now tracks
/// actual Starter-tier completions, which only `completeWord`/`completeLesson`
/// can move.
void main() {
  late Directory hiveDirectory;

  setUp(() async {
    hiveDirectory = Directory.systemTemp.createTempSync(
      'linguatomo_achievement_snapshot_test_',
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

  AchievementDefinition starterAchievement() =>
      achievements.firstWhere((item) => item.id == 'starter_complete');

  test(
    'picking a higher study tier does not unlock the Starter achievement',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(wordProgressProvider.notifier)
          .setTier(DifficultyTier.advanced);

      final snapshot = container.read(achievementSnapshotProvider);
      final achievement = starterAchievement();
      expect(achievement.unlocked(snapshot), isFalse);
      expect(achievement.progress(snapshot), 0);
    },
  );

  test(
    'the Starter achievement tracks real Starter-tier word completions',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(wordProgressProvider.notifier);

      final starterWords = wordsForTier(DifficultyTier.starter);
      expect(achievements.firstWhere((a) => a.id == 'starter_complete').target,
          starterWords.length);

      for (final word in starterWords) {
        await notifier.completeWord(word.id);
      }

      final snapshot = container.read(achievementSnapshotProvider);
      final achievement = starterAchievement();
      expect(achievement.progress(snapshot), starterWords.length);
      expect(achievement.unlocked(snapshot), isTrue);
    },
  );
}
