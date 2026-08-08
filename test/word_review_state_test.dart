import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/providers/word_review_state.dart';

/// Vocabulary previously had no real spaced repetition: `dueAmong` and
/// [WordReviewNotifier.rate] are the fix, so these pin down the two
/// behaviors that would silently break the whole feature if regressed —
/// the never-reviewed bootstrap default and FSRS persistence.
void main() {
  late Directory hiveDirectory;

  setUp(() async {
    hiveDirectory = Directory.systemTemp.createTempSync(
      'linguatomo_word_review_test_',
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

  test('a completed word with no card yet counts as due', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final deck = container.read(wordReviewProvider);
    expect(deck.dueAmong({'w_never_reviewed'}), contains('w_never_reviewed'));
  });

  test('rating a word "good" schedules it into the future, not due today', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(wordReviewProvider.notifier)
        .rate('w_01', correct: true);

    final deck = container.read(wordReviewProvider);
    expect(deck.dueAmong({'w_01'}), isEmpty);
  });

  test('rating a word wrong schedules a much sooner review than rating it good', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(wordReviewProvider.notifier)
        .rate('w_wrong', correct: false);
    await container
        .read(wordReviewProvider.notifier)
        .rate('w_right', correct: true);

    final deck = container.read(wordReviewProvider);
    final wrongDue = deck.cards['w_wrong']!.due;
    final rightDue = deck.cards['w_right']!.due;
    expect(wrongDue.isBefore(rightDue), isTrue);
  });

  test('scheduling survives a provider-container restart', () async {
    var container = ProviderContainer();
    await container
        .read(wordReviewProvider.notifier)
        .rate('w_persisted', correct: true);
    final savedDue = container.read(wordReviewProvider).cards['w_persisted']!.due;
    container.dispose();

    container = ProviderContainer();
    addTearDown(container.dispose);
    final restoredCard = container.read(wordReviewProvider).cards['w_persisted'];
    expect(restoredCard, isNotNull);
    expect(restoredCard!.due, savedDue);
  });

  test('an unrelated completed word is unaffected by another word\'s rating', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(wordReviewProvider.notifier)
        .rate('w_rated', correct: true);

    final deck = container.read(wordReviewProvider);
    expect(deck.dueAmong({'w_rated', 'w_untouched'}), contains('w_untouched'));
    expect(deck.dueAmong({'w_rated', 'w_untouched'}), isNot(contains('w_rated')));
  });
}
