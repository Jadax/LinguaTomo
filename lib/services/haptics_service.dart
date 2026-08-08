import 'package:flutter/services.dart';

/// A thin, always-safe wrapper around [HapticFeedback]. Haptics are pure
/// delight — a platform without vibration support, or a call that throws for
/// any reason, must never interrupt a lesson the way an unhandled exception
/// would.
abstract final class HapticsService {
  static Future<void> correct() => _guard(HapticFeedback.lightImpact);

  static Future<void> wrong() => _guard(HapticFeedback.mediumImpact);

  static Future<void> celebrate() => _guard(HapticFeedback.heavyImpact);

  static Future<void> selection() => _guard(HapticFeedback.selectionClick);

  static Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Best-effort only.
    }
  }
}
