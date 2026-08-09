import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/models/app_models.dart';
import 'package:linguatomo/providers/app_state.dart';

/// `streakFreezes` used to be dead state: tracked, persisted, even
/// cloud-synced, but nothing anywhere ever spent or replenished it, so a
/// missed day always broke the streak no matter how many freezes a learner
/// had. These tests pin [ProgressNotifier.reconcileStreak], which is what
/// actually makes the mechanic do something.
void main() {
  late Directory hiveDirectory;

  String daysAgo(int n) => dateKey(DateTime.now().subtract(Duration(days: n)));

  setUp(() async {
    hiveDirectory = Directory.systemTemp.createTempSync(
      'linguatomo_streak_freeze_test_',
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

  test('a missed day is bridged when a freeze is available', () async {
    final container = ProviderContainer(
      overrides: [
        progressProvider.overrideWith(() => _SeededProgress(
          activityDates: {daysAgo(2)},
          streakFreezes: 2,
        )),
      ],
    );
    addTearDown(container.dispose);

    await container.read(progressProvider.notifier).reconcileStreak();
    final progress = container.read(progressProvider);

    expect(progress.frozenDates, contains(daysAgo(1)));
    expect(progress.streakFreezes, 1);
    expect(progress.streak, greaterThanOrEqualTo(2));
  });

  test('no freeze is spent once they are used up', () async {
    final container = ProviderContainer(
      overrides: [
        progressProvider.overrideWith(() => _SeededProgress(
          activityDates: {daysAgo(2)},
          streakFreezes: 0,
        )),
      ],
    );
    addTearDown(container.dispose);

    await container.read(progressProvider.notifier).reconcileStreak();
    final progress = container.read(progressProvider);

    expect(progress.frozenDates, isEmpty);
    expect(progress.streakFreezes, 0);
  });

  test('a gap of two or more days is not bridged by a single freeze', () async {
    final container = ProviderContainer(
      overrides: [
        progressProvider.overrideWith(() => _SeededProgress(
          activityDates: {daysAgo(3)},
          streakFreezes: 2,
        )),
      ],
    );
    addTearDown(container.dispose);

    await container.read(progressProvider.notifier).reconcileStreak();
    final progress = container.read(progressProvider);

    expect(progress.frozenDates, isEmpty);
    expect(progress.streakFreezes, 2);
  });

  test('reconciling twice does not double-spend a freeze', () async {
    final container = ProviderContainer(
      overrides: [
        progressProvider.overrideWith(() => _SeededProgress(
          activityDates: {daysAgo(2)},
          streakFreezes: 2,
        )),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(progressProvider.notifier);
    await notifier.reconcileStreak();
    await notifier.reconcileStreak();

    expect(container.read(progressProvider).streakFreezes, 1);
  });

  test('a fresh freeze is awarded at a 7-day streak milestone', () async {
    final sevenDayStreak = {for (var i = 0; i < 7; i++) daysAgo(i)};
    final container = ProviderContainer(
      overrides: [
        progressProvider.overrideWith(() => _SeededProgress(
          activityDates: sevenDayStreak,
          streakFreezes: 0,
        )),
      ],
    );
    addTearDown(container.dispose);

    await container.read(progressProvider.notifier).reconcileStreak();
    final progress = container.read(progressProvider);

    expect(progress.streakFreezeWatermark, 7);
    expect(progress.streakFreezes, 1);
  });

  test('the milestone award does not repeat on a later call at the same streak', () async {
    final sevenDayStreak = {for (var i = 0; i < 7; i++) daysAgo(i)};
    final container = ProviderContainer(
      overrides: [
        progressProvider.overrideWith(() => _SeededProgress(
          activityDates: sevenDayStreak,
          streakFreezes: 0,
        )),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(progressProvider.notifier);
    await notifier.reconcileStreak();
    await notifier.reconcileStreak();

    expect(container.read(progressProvider).streakFreezes, 1);
  });
}

/// A [ProgressNotifier] seeded directly with a starting state, bypassing
/// Hive restoration so each test controls exactly the dates involved.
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
