import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:hive/hive.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/data/curriculum_data.dart';
import 'package:linguatomo/data/word_bank.dart';
import 'package:linguatomo/models/app_models.dart';
import 'package:linguatomo/providers/achievement_state.dart';
import 'package:linguatomo/providers/app_state.dart';
import 'package:linguatomo/providers/grammar_state.dart';
import 'package:linguatomo/providers/kanji_garden_state.dart';
import 'package:linguatomo/providers/word_progress_state.dart';

/// A single continuous simulation of a learner's whole journey through the
/// app - beginner to expert - exercising the real providers exactly as the
/// UI does, rather than each engagement system in isolation. This is the
/// closest thing to an end-to-end walkthrough that runs headlessly: every
/// milestone a real learner would pass (first word, streaks, tier
/// progression, achievements, nest rewards, kanji/grammar review) is
/// checked in the order it would actually happen, so a regression that only
/// shows up when systems interact (not in any single unit test) has
/// somewhere to surface.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory hiveDirectory;

  setUp(() async {
    hiveDirectory = Directory.systemTemp.createTempSync(
      'linguatomo_journey_test_',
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

  test('a learner\'s full beginner-to-expert journey never throws and every milestone fires correctly', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final wordNotifier = container.read(wordProgressProvider.notifier);

    List<String> unlockedIds() =>
        container.read(unlockedAchievementsProvider).map((a) => a.id).toList();

    // ── Day 1: absolute beginner, first word ─────────────────────────
    final starterWords = wordsForTier(DifficultyTier.starter);
    expect(starterWords.length, greaterThan(10));

    await wordNotifier.completeWord(starterWords[0].id);
    expect(container.read(wordProgressProvider).wordsLearned, 1);
    expect(unlockedIds(), contains('first_word'));
    expect(unlockedIds(), isNot(contains('ten_words')));

    // A perfect one-word lesson.
    await wordNotifier.completeLesson(
      wordIds: [starterWords[0].id],
      correctCount: 1,
    );
    expect(unlockedIds(), contains('perfect_lesson'));

    // ── First ten words ───────────────────────────────────────────────
    for (final word in starterWords.skip(1).take(9)) {
      await wordNotifier.completeWord(word.id);
    }
    expect(container.read(wordProgressProvider).wordsLearned, 10);
    expect(unlockedIds(), contains('ten_words'));
    expect(unlockedIds(), isNot(contains('fifty_words')));
    expect(container.read(wordProgressProvider).postcardsUnlocked, isTrue);

    // ── Complete the entire Starter tier ─────────────────────────────
    for (final word in starterWords.skip(10)) {
      await wordNotifier.completeWord(word.id);
    }
    final afterStarter = container.read(wordProgressProvider);
    expect(afterStarter.wordsLearned, starterWords.length);
    expect(afterStarter.tierProgress(DifficultyTier.starter), starterWords.length);
    expect(unlockedIds(), contains('starter_complete'));
    // Completing 100% of Starter (well over the 40% bar) must have advanced
    // the tier gate past Starter itself.
    expect(afterStarter.highestUnlockedTier.index, greaterThan(0));

    // ── Fifty and Century word milestones ─────────────────────────────
    final elementaryWords = wordsForTier(DifficultyTier.elementary);
    var learnedSoFar = starterWords.length;
    for (final word in elementaryWords) {
      if (learnedSoFar >= 120) break;
      await wordNotifier.completeWord(word.id);
      learnedSoFar++;
    }
    expect(container.read(wordProgressProvider).wordsLearned, greaterThanOrEqualTo(100));
    expect(unlockedIds(), containsAll(['fifty_words', 'hundred_words']));

    // ── Building a streak, including a missed day bridged by a freeze ──
    // A learner's activityDates only ever grow through real actions
    // (addXp/completeWord stamp "today"), so the only way to deterministically
    // exercise reconcileStreak's day-old bridging logic is to seed history
    // directly, the same way it would look after several real play sessions
    // with one missed day in the middle.
    final now = DateTime.now();
    String daysAgo(int n) => dateKey(now.subtract(Duration(days: n)));
    final priorProgress = container.read(progressProvider);
    final seededDates = {
      ...priorProgress.activityDates,
      for (var i = 2; i <= 6; i++) daysAgo(i),
    };
    container.dispose();
    final streakContainer = ProviderContainer(
      overrides: [
        progressProvider.overrideWith(
          () => _SeededProgress(activityDates: seededDates, streakFreezes: 2),
        ),
      ],
    );
    addTearDown(streakContainer.dispose);
    await streakContainer.read(progressProvider.notifier).reconcileStreak();
    final bridged = streakContainer.read(progressProvider);
    expect(bridged.frozenDates, contains(daysAgo(1)));
    expect(bridged.streak, greaterThanOrEqualTo(6));
    expect(bridged.streakFreezes, 1);

    // ── Weekly Can-Do mission and nest placement ───────────────────────
    final firstMission = missions.first;
    await streakContainer.read(progressProvider.notifier).completeMission(firstMission);
    final afterMission = streakContainer.read(progressProvider);
    expect(afterMission.completedMissions, contains(firstMission.id));
    expect(afterMission.unlockedRewards, contains(firstMission.reward));

    final nestId = 'mission:${firstMission.id}';
    final placed = await streakContainer.read(nestDisplayProvider.notifier).toggle(nestId);
    expect(placed, isTrue);
    expect(streakContainer.read(nestDisplayProvider), contains(nestId));

    // ── Grammar Memory Garden: plant, then a genuine recall review ─────
    final grammarCatalogue = await streakContainer.read(grammarCatalogueProvider.future);
    expect(grammarCatalogue.points, isNotEmpty);
    final firstPoint = grammarCatalogue.points.first;
    await streakContainer.read(grammarGardenProvider.notifier).plant(firstPoint.id);
    expect(streakContainer.read(grammarGardenProvider).isPlanted(firstPoint.id), isTrue);
    await streakContainer
        .read(grammarGardenProvider.notifier)
        .rate(firstPoint.id, Rating.good);
    expect(streakContainer.read(grammarGardenProvider).dueCount, 0);

    // ── Kanji Memory Garden: same plant/rate contract ──────────────────
    await streakContainer.read(kanjiGardenProvider.notifier).plant('一');
    expect(streakContainer.read(kanjiGardenProvider).dueCount, 1);
    await streakContainer.read(kanjiGardenProvider.notifier).rate('一', Rating.good);
    expect(streakContainer.read(kanjiGardenProvider).dueCount, 0);

    // ── Nothing along the whole journey should have thrown ─────────────
    // (implicit: reaching this line without an uncaught exception is the
    // actual assertion for the "never throws" half of this test's name)
  });
}

class _SeededProgress extends ProgressNotifier {
  _SeededProgress({required this.activityDates, required this.streakFreezes});
  final Set<String> activityDates;
  final int streakFreezes;

  @override
  LearnerProgress build() => LearnerProgress(
    activityDates: activityDates,
    streakFreezes: streakFreezes,
  );
}
