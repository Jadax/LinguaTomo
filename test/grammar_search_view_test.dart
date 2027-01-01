import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/providers/grammar_state.dart';
import 'package:linguatomo/views/grammar_library_view.dart';

/// AppTesters feedback: searching ように in N5 showed a match with no visible
/// connection to the query, and level tabs gave no clue where the other
/// matches were. Search should show counts per level and explain hidden hits.
void main() {
  testWidgets('grammar search shows matched counts and snippet context', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(
      () => container.read(grammarCatalogueProvider.future),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GrammarLibraryView()),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'ように');
    await tester.pump();

    expect(find.text('N5 (1)'), findsOneWidget);
    expect(find.text('N4 (8)'), findsOneWidget);
    expect(find.text('1 lesson'), findsOneWidget);
    expect(find.textContaining('Match:'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
