import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/providers/app_state.dart';
import 'package:linguatomo/providers/grammar_state.dart';
import 'package:linguatomo/views/dashboard_view.dart';

/// AppTesters feedback: a 40 XP first lesson showed 40 XP but the daily goal
/// claimed 50/50 from an estimate. The goal must reflect real XP earned today.
void main() {
  testWidgets('daily goal shows real XP earned today', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(progressProvider.notifier).addXp(40);
    await tester.runAsync(
      () => container.read(grammarCatalogueProvider.future),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: DashboardView())),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('40/50'), findsOneWidget);
    expect(find.text('Daily goal reached!'), findsNothing);
    expect(find.text('Daily goal: 50 XP'), findsOneWidget);
  });
}
