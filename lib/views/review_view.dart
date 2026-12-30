import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fsrs/fsrs.dart' show Rating;

import '../data/character_data.dart';
import '../models/app_models.dart';
import '../models/character_entry.dart';
import '../models/grammar_models.dart';
import '../providers/grammar_state.dart';
import '../providers/kanji_garden_state.dart';
import '../providers/review_state.dart';
import '../theme/app_theme.dart';
import '../widgets/leo_sprite.dart';

class ReviewView extends ConsumerStatefulWidget {
  const ReviewView({super.key});

  @override
  ConsumerState<ReviewView> createState() => _ReviewViewState();
}

class _ReviewViewState extends ConsumerState<ReviewView> {
  bool _revealed = false;
  bool _celebrating = false;

  /// A brief high-five moment for a confident recall, before the next card
  /// replaces this one — the one spot in the review loop where a rating is
  /// unambiguously good news, unlike a lesson's running quiz where "good" is
  /// just one of several in-progress answers.
  Future<void> _rateWithCelebration(
    Rating rating,
    Future<void> Function() rate,
  ) async {
    if (rating == Rating.good || rating == Rating.easy) {
      setState(() => _celebrating = true);
      await Future<void>.delayed(const Duration(milliseconds: 550));
    }
    await rate();
    if (mounted) {
      setState(() {
        _revealed = false;
        _celebrating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final due = ref.watch(reviewDeckProvider).dueMissions;
    final grammarGarden = ref.watch(grammarGardenProvider);
    final grammar = ref.watch(grammarCatalogueProvider);
    final dueGrammarIds = grammarGarden.cards.entries
        .where((entry) => !entry.value.due.isAfter(DateTime.now().toUtc()))
        .map((entry) => entry.key)
        .toSet();
    final kanjiGarden = ref.watch(kanjiGardenProvider);
    // Ignore any stored symbol that is no longer in the bundled kanji library
    // rather than throwing from an unguarded firstWhere mid-review.
    final dueKanjiSymbols = kanjiGarden.dueSymbols
        .where((symbol) => _kanjiEntryFor(symbol) != null)
        .toList();
    final totalDue = due.length + dueGrammarIds.length + dueKanjiSymbols.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Memory Garden')),
      body: ResponsiveContent(
        // The review card below uses `Expanded`, which needs a bounded
        // height; without `fillHeight` the scroll view hands its child an
        // unbounded axis and opening the Memory Garden throws a RenderFlex
        // layout error instead of showing any due cards.
        fillHeight: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The little curious Leo only belongs next to a live card; the
            // empty state draws its own waving Leo, and showing both stacked
            // two cats on top of each other.
            if (totalDue > 0) ...[
              Center(
                child: LeoSprite(
                  pose: _celebrating ? LeoPose.highFive : LeoPose.curious,
                  size: 76,
                  semanticLabel: _celebrating
                      ? 'Leo gives you a high five'
                      : 'Leo waits curiously while you recall',
                ),
              ),
              const SizedBox(height: 8),
            ],
            Expanded(
              child: due.isNotEmpty
                  ? _ReviewCard(
                      mission: due.first,
                      remaining: totalDue,
                      revealed: _revealed,
                      onReveal: () => setState(() => _revealed = true),
                      onRate: (rating) => _rateWithCelebration(
                        rating,
                        () => ref
                            .read(reviewDeckProvider.notifier)
                            .rate(due.first.id, rating),
                      ),
                    )
                  : grammar.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => const _EmptyReview(),
                      data: (catalogue) {
                        final duePoints = catalogue.points
                            .where((point) => dueGrammarIds.contains(point.id))
                            .toList(growable: false);
                        if (duePoints.isNotEmpty) {
                          return _GrammarReviewCard(
                            point: duePoints.first,
                            remaining: totalDue,
                            revealed: _revealed,
                            onReveal: () => setState(() => _revealed = true),
                            onRate: (rating) => _rateWithCelebration(
                              rating,
                              () => ref
                                  .read(grammarGardenProvider.notifier)
                                  .rate(duePoints.first.id, rating),
                            ),
                          );
                        }
                        if (dueKanjiSymbols.isNotEmpty) {
                          final symbol = dueKanjiSymbols.first;
                          final entry = _kanjiEntryFor(symbol)!;
                          return _KanjiReviewCard(
                            entry: entry,
                            remaining: totalDue,
                            revealed: _revealed,
                            onReveal: () => setState(() => _revealed = true),
                            onRate: (rating) => _rateWithCelebration(
                              rating,
                              () => ref
                                  .read(kanjiGardenProvider.notifier)
                                  .rate(symbol, rating),
                            ),
                          );
                        }
                        return _EmptyReview(
                          planted:
                              grammarGarden.cards.length +
                              kanjiGarden.cards.length,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

CharacterEntry? _kanjiEntryFor(String symbol) {
  for (final set in const [
    CharacterSet.kanjiN5,
    CharacterSet.kanjiN4,
    CharacterSet.kanjiN3,
  ]) {
    for (final entry in characterLibrary[set] ?? const <CharacterEntry>[]) {
      if (entry.symbol == symbol) return entry;
    }
  }
  return null;
}

class _KanjiReviewCard extends StatelessWidget {
  const _KanjiReviewCard({
    required this.entry,
    required this.remaining,
    required this.revealed,
    required this.onReveal,
    required this.onRate,
  });

  final CharacterEntry entry;
  final int remaining;
  final bool revealed;
  final VoidCallback onReveal;
  final ValueChanged<Rating> onRate;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'A kanji is ready',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Text('$remaining due'),
        ],
      ),
      const SizedBox(height: 7),
      const Text('Recall the reading and meaning before revealing them.'),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Text(
                entry.symbol,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!revealed) ...[
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: onReveal,
                  child: const Text('Show reading and meaning'),
                ),
              ] else ...[
                const SizedBox(height: 14),
                Text(entry.reading, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  entry.meaning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ],
          ),
        ),
      ),
      if (revealed) ...[
        const SizedBox(height: 12),
        const Text(
          'How well did you remember?',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _RateButton(
              label: 'Again',
              color: AppColors.persimmon,
              onTap: () => onRate(Rating.again),
            ),
            _RateButton(
              label: 'Hard',
              color: const Color(0xFFB5792F),
              onTap: () => onRate(Rating.hard),
            ),
            _RateButton(
              label: 'Good',
              color: AppColors.matcha,
              onTap: () => onRate(Rating.good),
            ),
            _RateButton(
              label: 'Easy',
              color: AppColors.teal,
              onTap: () => onRate(Rating.easy),
            ),
          ],
        ),
      ],
    ],
  );
}

class _GrammarReviewCard extends StatelessWidget {
  const _GrammarReviewCard({
    required this.point,
    required this.remaining,
    required this.revealed,
    required this.onReveal,
    required this.onRate,
  });

  final GrammarPoint point;
  final int remaining;
  final bool revealed;
  final VoidCallback onReveal;
  final ValueChanged<Rating> onRate;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'A grammar plant is ready',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Text('$remaining due'),
        ],
      ),
      const SizedBox(height: 7),
      const Text('Recall the grammar pattern before revealing the notes.'),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Chip(label: Text('${point.level} reference')),
              const SizedBox(height: 10),
              Text(
                point.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (!revealed) ...[
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: onReveal,
                  child: const Text('Show the lesson'),
                ),
              ] else ...[
                const SizedBox(height: 14),
                Text(point.summary, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  point.formation,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ],
          ),
        ),
      ),
      if (revealed) ...[
        const SizedBox(height: 12),
        const Text(
          'How well did you remember?',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _RateButton(
              label: 'Again',
              color: AppColors.persimmon,
              onTap: () => onRate(Rating.again),
            ),
            _RateButton(
              label: 'Hard',
              color: const Color(0xFFB5792F),
              onTap: () => onRate(Rating.hard),
            ),
            _RateButton(
              label: 'Good',
              color: AppColors.matcha,
              onTap: () => onRate(Rating.good),
            ),
            _RateButton(
              label: 'Easy',
              color: AppColors.teal,
              onTap: () => onRate(Rating.easy),
            ),
          ],
        ),
      ],
    ],
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.mission,
    required this.remaining,
    required this.revealed,
    required this.onReveal,
    required this.onRate,
  });
  final Mission mission;
  final int remaining;
  final bool revealed;
  final VoidCallback onReveal;
  final ValueChanged<Rating> onRate;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'A calm review',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Text(
            '$remaining due',
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      const Text(
        'FSRS schedules each phrase for approximately 90% desired retention.',
      ),
      const SizedBox(height: 18),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                mission.phrase,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              if (revealed) ...[
                Text(
                  mission.reading,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                Text(
                  mission.translation,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ] else
                FilledButton.tonal(
                  onPressed: onReveal,
                  child: const Text('Show meaning'),
                ),
            ],
          ),
        ),
      ),
      if (revealed) ...[
        const SizedBox(height: 14),
        const Text(
          'How well did you remember?',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 9),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _RateButton(
              label: 'Again',
              color: AppColors.persimmon,
              onTap: () => onRate(Rating.again),
            ),
            _RateButton(
              label: 'Hard',
              color: const Color(0xFFB5792F),
              onTap: () => onRate(Rating.hard),
            ),
            _RateButton(
              label: 'Good',
              color: AppColors.matcha,
              onTap: () => onRate(Rating.good),
            ),
            _RateButton(
              label: 'Easy',
              color: AppColors.teal,
              onTap: () => onRate(Rating.easy),
            ),
          ],
        ),
      ],
    ],
  );
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.label,
    required this.color,
    required this.onTap,
  });
  final String label;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color),
    ),
    child: Text(label),
  );
}

class _EmptyReview extends StatelessWidget {
  const _EmptyReview({this.planted = 0});
  final int planted;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const LeoSprite(
        pose: LeoPose.wave,
        size: 96,
        semanticLabel: 'Leo waves — nothing is due right now',
      ),
      const SizedBox(height: 8),
      Text(
        'Your memory garden is tidy',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      const Text(
        'No phrases or grammar patterns are due right now. FSRS will bring them back when the timing is useful.',
        textAlign: TextAlign.center,
      ),
      if (planted > 0) ...[
        const SizedBox(height: 8),
        Text('$planted grammar plant${planted == 1 ? '' : 's'} are growing.'),
      ],
    ],
  );
}
