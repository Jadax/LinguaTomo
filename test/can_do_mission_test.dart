import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/curriculum_data.dart';
import 'package:linguatomo/views/can_do_mission_view.dart';

/// The translation used to sit above the answer options, so the "best
/// meaning" check gave its answer away. It must stay hidden until checked.
void main() {
  testWidgets('mission hides the translation until the learner answers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mission = missions.first;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: CanDoMissionView(mission: mission)),
      ),
    );
    await tester.pump();

    expect(find.text(mission.phrase), findsOneWidget);
    // The translation is also the correct option, so before answering it
    // should appear only once (in the options), not again above them.
    expect(find.text(mission.translation), findsOneWidget);
    expect(find.text('Hear the phrase'), findsOneWidget);

    await tester.tap(find.text(mission.options[mission.correctOption]));
    await tester.pump();
    await tester.ensureVisible(find.text('Check answer'));
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(find.text(mission.translation), findsNWidgets(2));
    expect(find.textContaining('Can-Do complete!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
