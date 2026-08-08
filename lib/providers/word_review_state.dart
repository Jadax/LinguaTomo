import 'package:fsrs/fsrs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/local_store.dart';

/// The actual forgetting-curve engine behind vocabulary. `WordProgress`'s
/// growth stages (seed/sprout/bud/bloom) are a motivational label derived
/// from a raw correct-count; they say nothing about *when* a word is about
/// to be forgotten. This deck is what answers that question, the same way
/// [ReviewDeckNotifier] already does for Can-Do missions and
/// [GrammarGardenNotifier] does for grammar — vocabulary was the one
/// learning surface in the app with no real spaced repetition behind it.
class WordReviewDeck {
  const WordReviewDeck({required this.cards});

  final Map<String, Card> cards;

  /// Which of [completedWords] are due for review right now. A word with no
  /// card yet counts as due: every word learned before this scheduler
  /// existed — or, going forward, learned through any path that skips the
  /// quiz — has no evidence it is fresh in memory, so the safe default is to
  /// offer it for review rather than silently never surfacing it again.
  Set<String> dueAmong(Set<String> completedWords) {
    final now = DateTime.now().toUtc();
    return {
      for (final id in completedWords)
        if (!(cards[id]?.due.isAfter(now) ?? false)) id,
    };
  }
}

class WordReviewNotifier extends Notifier<WordReviewDeck> {
  static const _key = 'word_fsrs_cards_v1';
  final Scheduler _scheduler = Scheduler(desiredRetention: .9);

  @override
  WordReviewDeck build() {
    final raw = localStore?.get(_key);
    final stored = <String, Card>{};
    if (raw is Map) {
      for (final entry in raw.entries) {
        if (entry.value is Map) {
          try {
            stored['${entry.key}'] = Card.fromMap(
              Map<String, dynamic>.from(entry.value as Map),
            );
          } catch (_) {
            // Ignore a malformed card; it is simply treated as never reviewed.
          }
        }
      }
    }
    return WordReviewDeck(cards: stored);
  }

  /// Rates a word after a quiz answer: [correct] maps to FSRS `good`,
  /// anything wrong maps to `again`, which is what actually drives the next
  /// due date apart from — not in place of — the growth-stage counter.
  Future<void> rate(String wordId, {required bool correct}) async {
    final current = state.cards[wordId] ?? Card(cardId: wordId.hashCode);
    final result = _scheduler.reviewCard(
      current,
      correct ? Rating.good : Rating.again,
    );
    state = WordReviewDeck(cards: {...state.cards, wordId: result.card});
    await localStore?.put(_key, {
      for (final entry in state.cards.entries) entry.key: entry.value.toMap(),
    });
  }
}

final wordReviewProvider =
    NotifierProvider<WordReviewNotifier, WordReviewDeck>(
      WordReviewNotifier.new,
    );
