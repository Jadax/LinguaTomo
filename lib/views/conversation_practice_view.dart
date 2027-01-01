import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/conversation_data.dart';
import '../providers/app_state.dart';
import '../providers/exam_path_state.dart';
import '../providers/word_progress_state.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';

/// Short listen-and-repeat practice. Speaking is not tested by the JLPT, so
/// this sits beside exam preparation for real conversation and work in Japan.
class ConversationPracticeView extends ConsumerWidget {
  const ConversationPracticeView({super.key});

  Future<void> _sayItOutLoud(BuildContext context, WidgetRef ref) async {
    final firstToday = await ref
        .read(examPathProvider.notifier)
        .recordSpeakingPractice();
    if (firstToday) {
      await ref.read(progressProvider.notifier).addXp(5);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          firstToday
              ? 'Speaking practice saved. +5 XP'
              : 'Speaking practice saved.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wordProgress = ref.watch(wordProgressProvider);
    final exam = ref.watch(examPathProvider);
    final pairs = conversationPairs
        .where((pair) => pair.tier.index <= wordProgress.currentTier.index)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Speaking practice')),
      body: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Listen, repeat out loud, then check yourself',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'No microphone needed. Play the line, say it out loud, then tap I said it out loud. Short daily speaking practice builds rhythm and confidence for real conversation.',
            ),
            const SizedBox(height: 12),
            Card(
              color: AppColors.bambooMist,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.record_voice_over_rounded,
                      color: AppColors.matcha,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        exam.speakingPracticeCount == 0
                            ? 'First practice: try one exchange today.'
                            : '${exam.speakingPracticeCount} speaking practice${exam.speakingPracticeCount == 1 ? '' : 's'} done. Repeating is welcome.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (pairs.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'Choose a level on the Nest to unlock conversations.',
                  ),
                ),
              )
            else
              for (final pair in pairs) ...[
                _ConversationPracticeCard(
                  pair: pair,
                  onSaid: () => _sayItOutLoud(context, ref),
                ),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 8),
            const Text(
              'JLPT checks vocabulary, grammar, reading and listening. It does not test speaking, so keep a short speaking habit beside exam practice.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationPracticeCard extends StatelessWidget {
  const _ConversationPracticeCard({required this.pair, required this.onSaid});

  final ConversationPair pair;
  final VoidCallback onSaid;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            pair.question,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          Text(
            pair.questionRomaji,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 10),
          Text(pair.answer, style: const TextStyle(fontSize: 16)),
          Text(
            pair.answerRomaji,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => SpeechService().speakJapanese(pair.question),
                icon: const Icon(Icons.volume_up_rounded, size: 18),
                label: const Text('Hear question'),
              ),
              OutlinedButton.icon(
                onPressed: () => SpeechService().speakJapanese(pair.answer),
                icon: const Icon(Icons.volume_up_rounded, size: 18),
                label: const Text('Hear answer'),
              ),
              FilledButton.icon(
                onPressed: onSaid,
                icon: const Icon(Icons.record_voice_over_rounded, size: 18),
                label: const Text('I said it out loud'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
