import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/achievement_data.dart';
import '../data/curriculum_data.dart';
import '../providers/achievement_state.dart';
import '../providers/app_state.dart';
import '../providers/word_progress_state.dart';
import '../theme/app_theme.dart';
import '../widgets/leo_sprite.dart';

class PostcardsView extends ConsumerWidget {
  const PostcardsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final wordProgress = ref.watch(wordProgressProvider);
    if (!wordProgress.postcardsUnlocked) {
      return Scaffold(
        appBar: AppBar(title: const Text('Living Postcards')),
        body: ResponsiveContent(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const LeoSprite(
                pose: LeoPose.curious,
                size: 110,
                semanticLabel:
                    'Leo waits curiously for the postcards to unlock',
              ),
              const SizedBox(height: 16),
              Text(
                'Postcards are locked',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Learn 10 Japanese words to unlock Living Postcards.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${wordProgress.wordsLearned}/10 words learned',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: wordProgress.wordsLearned / 10,
                minHeight: 8,
              ),
            ],
          ),
        ),
      );
    }
    // Earned postcard stamps appear on every collected postcard, like ink
    // stamps in a well-travelled passport.
    final stamps = ref
        .watch(unlockedAchievementsProvider)
        .where((item) => item.rewardType == AchievementRewardType.postcardStamp)
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Living Postcards')),
      body: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'A tiny piece of Japan each day',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'Three words, one useful phrase, and a cultural detail. Nothing expires.',
            ),
            const SizedBox(height: 16),
            for (
              var index = 0;
              index < wordProgress.availablePostcardCount;
              index++
            )
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _Postcard(
                  index: index,
                  completed: progress.completedPostcards.contains(
                    postcards[index].id,
                  ),
                  stampCount: stamps,
                  onComplete: () => ref
                      .read(progressProvider.notifier)
                      .completePostcard(postcards[index].id),
                ),
              ),
            if (wordProgress.availablePostcardCount < postcards.length) ...[
              const SizedBox(height: 8),
              Card(
                color: AppColors.bambooMist.withValues(alpha: .3),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 28,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${postcards.length - wordProgress.availablePostcardCount} more postcards await! Keep learning words to unlock them.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const Card(
              color: AppColors.bambooMist,
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(
                      Icons.card_giftcard_rounded,
                      size: 34,
                      color: AppColors.persimmon,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Collect seven postcards to unlock a virtual souvenir. Missed days remain waiting for you.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Postcard extends StatelessWidget {
  const _Postcard({
    required this.index,
    required this.completed,
    required this.stampCount,
    required this.onComplete,
  });
  final int index;
  final bool completed;
  final int stampCount;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final card = postcards[index];
    return Card(
      margin: EdgeInsets.zero,
      color: index.isEven ? const Color(0xFFFFF2E2) : const Color(0xFFF1F4E8),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: AppColors.bambooMist,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.landscape_rounded,
                    size: 30,
                    color: AppColors.matcha,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'POSTCARD ${index + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                          color: AppColors.persimmon,
                        ),
                      ),
                      Text(
                        card.location,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                if (completed) ...[
                  for (var stamp = 0; stamp < stampCount.clamp(0, 3); stamp++)
                    const Padding(
                      padding: EdgeInsets.only(left: 3),
                      child: Icon(
                        Icons.star_rounded,
                        color: AppColors.persimmon,
                        size: 18,
                      ),
                    ),
                  const SizedBox(width: 4),
                  const Icon(Icons.verified_rounded, color: AppColors.matcha),
                ],
              ],
            ),
            const Divider(height: 26),
            ...card.words.map(
              (word) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  word,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              card.phrase,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            Text(card.translation),
            const SizedBox(height: 12),
            Text(
              card.cultureNote,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: completed ? null : onComplete,
              icon: Icon(
                completed
                    ? Icons.check_rounded
                    : Icons.local_post_office_rounded,
              ),
              label: Text(completed ? 'Collected' : 'Stamp this postcard'),
            ),
          ],
        ),
      ),
    );
  }
}
