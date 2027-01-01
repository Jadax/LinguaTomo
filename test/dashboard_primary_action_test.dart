import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/providers/grammar_state.dart';
import 'package:linguatomo/views/dashboard_view.dart';

/// Tester feedback: the Continue learning button is the main action and must be
/// visible on the first screen without scrolling past the Nest artwork.
void main() {
  testWidgets('Continue learning is visible on the first screen', (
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
        child: const MaterialApp(home: Scaffold(body: DashboardView())),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    final button = find.widgetWithText(FilledButton, 'Continue learning');
    expect(button, findsOneWidget);
    final rect = tester.getRect(button);
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(844));
    expect(find.text('JAPAN EXAM PATH'), findsOneWidget);
  });
}
