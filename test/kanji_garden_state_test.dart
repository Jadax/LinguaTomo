import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart';
import 'package:hive/hive.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/providers/kanji_garden_state.dart';

/// Kanji study had no spaced repetition at all before this provider. These
/// tests pin the plant/rate/dueCount contract that review_view.dart and
/// kana_grid_view.dart both depend on, mirroring the coverage already in
/// place for the grammar garden.
void main() {
  late Directory hiveDirectory;

  setUp(() async {
    hiveDirectory = Directory.systemTemp.createTempSync(
      'linguatomo_kanji_garden_test_',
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

  test('an unplanted kanji is not due and cannot be rated', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(kanjiGardenProvider).isPlanted('一'), isFalse);
    await container.read(kanjiGardenProvider.notifier).rate('一', Rating.good);
    expect(container.read(kanjiGardenProvider).cards, isEmpty);
  });

  test('a freshly planted kanji is immediately due for its first review', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(kanjiGardenProvider.notifier).plant('人');
    final garden = container.read(kanjiGardenProvider);
    expect(garden.isPlanted('人'), isTrue);
    expect(garden.dueSymbols, contains('人'));
    expect(garden.dueCount, 1);
  });

  test('rating "good" schedules the kanji into the future', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(kanjiGardenProvider.notifier).plant('日');
    await container.read(kanjiGardenProvider.notifier).rate('日', Rating.good);

    final garden = container.read(kanjiGardenProvider);
    expect(garden.dueSymbols, isNot(contains('日')));
    expect(garden.dueCount, 0);
  });

  test('planting the same kanji twice does not reset its schedule', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(kanjiGardenProvider.notifier).plant('月');
    await container.read(kanjiGardenProvider.notifier).rate('月', Rating.good);
    final dueAfterRating = container.read(kanjiGardenProvider).cards['月']!.due;

    await container.read(kanjiGardenProvider.notifier).plant('月');
    expect(container.read(kanjiGardenProvider).cards['月']!.due, dueAfterRating);
  });

  test('planted kanji survive a provider-container restart', () async {
    var container = ProviderContainer();
    await container.read(kanjiGardenProvider.notifier).plant('木');
    container.dispose();

    container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(kanjiGardenProvider).isPlanted('木'), isTrue);
  });
}
