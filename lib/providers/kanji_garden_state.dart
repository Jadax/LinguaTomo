import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fsrs/fsrs.dart';

import '../config/local_store.dart';

/// Kanji study was the one learning surface with no spaced repetition at
/// all: the kana/kanji studio let a learner look a character up, but nothing
/// ever brought it back before it faded. Mirrors [GrammarGardenNotifier]'s
/// plant/rate/dueCount shape so kanji reviews can sit in the same Memory
/// Garden rotation as grammar and Can-Do missions.
class KanjiGarden {
  const KanjiGarden({this.cards = const {}});

  final Map<String, Card> cards;

  bool isPlanted(String symbol) => cards.containsKey(symbol);

  int get dueCount {
    final now = DateTime.now().toUtc();
    return cards.values.where((card) => !card.due.isAfter(now)).length;
  }

  Set<String> get dueSymbols {
    final now = DateTime.now().toUtc();
    return {
      for (final entry in cards.entries)
        if (!entry.value.due.isAfter(now)) entry.key,
    };
  }
}

class KanjiGardenNotifier extends Notifier<KanjiGarden> {
  static const _key = 'kanji_garden_v1';
  final Scheduler _scheduler = Scheduler(desiredRetention: .9);

  @override
  KanjiGarden build() {
    final raw = localStore?.get(_key);
    if (raw is! Map) return const KanjiGarden();
    final cards = <String, Card>{};
    for (final entry in raw.entries) {
      if (entry.value is Map) {
        try {
          cards['${entry.key}'] = Card.fromMap(
            Map<String, dynamic>.from(entry.value as Map),
          );
        } catch (_) {
          // Ignore a malformed card; it is simply treated as never planted.
        }
      }
    }
    return KanjiGarden(cards: cards);
  }

  Future<void> plant(String symbol) async {
    if (state.cards.containsKey(symbol)) return;
    final stableId = symbol.codeUnits.fold<int>(17, (value, unit) {
      return (value * 37 + unit) & 0x7fffffff;
    });
    state = KanjiGarden(
      cards: {
        ...state.cards,
        symbol: Card(cardId: stableId),
      },
    );
    await _persist();
  }

  Future<void> rate(String symbol, Rating rating) async {
    final current = state.cards[symbol];
    if (current == null) return;
    final result = _scheduler.reviewCard(current, rating);
    state = KanjiGarden(cards: {...state.cards, symbol: result.card});
    await _persist();
  }

  Future<void> _persist() async {
    await localStore?.put(_key, {
      for (final entry in state.cards.entries) entry.key: entry.value.toMap(),
    });
  }
}

final kanjiGardenProvider = NotifierProvider<KanjiGardenNotifier, KanjiGarden>(
  KanjiGardenNotifier.new,
);
