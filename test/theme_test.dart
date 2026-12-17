import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/models/app_models.dart';
import 'package:linguatomo/theme/app_theme.dart';

void main() {
  test('every themed text slot has an explicit dark colour on mobile', () {
    for (final mode in ExperienceMode.values) {
      final textTheme = AppTheme.lightFor(mode).textTheme;
      for (final style in [
        textTheme.displayLarge,
        textTheme.displayMedium,
        textTheme.displaySmall,
        textTheme.headlineLarge,
        textTheme.headlineMedium,
        textTheme.headlineSmall,
        textTheme.titleLarge,
        textTheme.titleMedium,
        textTheme.titleSmall,
        textTheme.bodyLarge,
        textTheme.bodyMedium,
        textTheme.bodySmall,
        textTheme.labelLarge,
        textTheme.labelMedium,
        textTheme.labelSmall,
      ]) {
        // A null colour falls back to white on Android/Skia and becomes
        // invisible on the cream background.
        expect(style?.color, isNotNull, reason: mode.name);
        expect(style?.color, AppColors.charcoal, reason: mode.name);
      }
    }
  });
}
