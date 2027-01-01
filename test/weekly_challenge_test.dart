import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/models/app_models.dart';
import 'package:linguatomo/providers/app_state.dart';
import 'package:linguatomo/providers/weekly_challenge_state.dart';
import 'package:linguatomo/views/weekly_challenge_view.dart';

/// The Speed Round and Memory Test challenge types advertised distinct
/// mechanics ("60 seconds", "without hints") but silently ran the exact same
/// 10-word multiple-choice format as every other challenge type. These pin
/// the two behaviors that now make them genuinely different: a real
/// countdown that ends the round, and hint-free question cards.
void main() {
  WeeklyChallenge buildSeed(ChallengeType type) => WeeklyChallenge(
    challengeType: type,
    weekStart: DateTime.now(),
    completed: false,
    streakWeeks: 0,
    bestScore: 0,
  );

  testWidgets('a speed round ends itself when the 60-second timer runs out', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weeklyChallengeProvider.overrideWith(
            () => _SeededChallenge(buildSeed(ChallengeType.speed)),
          ),
        ],
        child: const MaterialApp(home: WeeklyChallengeView()),
      ),
    );
    await tester.pump();

    expect(find.textContaining('s left'), findsOneWidget);

    await tester.pump(const Duration(seconds: 61));

    expect(find.text("Time's up!"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('comfort mode turns off the speed round countdown', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weeklyChallengeProvider.overrideWith(
            () => _SeededChallenge(buildSeed(ChallengeType.speed)),
          ),
          experienceProvider.overrideWith(_ComfortExperience.new),
        ],
        child: const MaterialApp(home: WeeklyChallengeView()),
      ),
    );
    await tester.pump();

    expect(find.textContaining('s left'), findsNothing);
    expect(find.textContaining('no countdown'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
    expect(find.text("Time's up!"), findsNothing);
    expect(find.text('Weekly Challenge · 1/15'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a memory round shows no category hint', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weeklyChallengeProvider.overrideWith(
            () => _SeededChallenge(buildSeed(ChallengeType.memory)),
          ),
        ],
        child: const MaterialApp(home: WeeklyChallengeView()),
      ),
    );
    await tester.pump();

    expect(find.text('Recall from memory — no hints'), findsOneWidget);
    expect(find.textContaining('/8'), findsOneWidget);
  });
}

class _SeededChallenge extends WeeklyChallengeNotifier {
  _SeededChallenge(this._initial);
  final WeeklyChallenge _initial;

  @override
  WeeklyChallenge build() => _initial;
}

class _ComfortExperience extends ExperienceNotifier {
  @override
  ExperienceMode build() => ExperienceMode.comfort;
}
