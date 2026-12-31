import 'package:flutter/material.dart';

import '../data/achievement_data.dart';
import '../services/haptics_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';

class AchievementBanner {
  static void show(
    BuildContext context, {
    required String eyebrow,
    required String title,
    required IconData icon,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, size: 30, color: AppColors.persimmon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppColors.persimmon,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.celebration, color: AppColors.persimmon, size: 22),
          ],
        ),
        backgroundColor: const Color(0xFFFFF3E0),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: duration,
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        closeIconColor: AppColors.muted,
        showCloseIcon: true,
      ),
    );
  }

  /// The routine "you finished a lesson" notice. Deliberately lighter than
  /// [showAchievementUnlocked] — this fires every single lesson, so it must
  /// never claim to be the rarer, bigger moment.
  static void showLessonComplete(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    HapticsService.selection();
    show(context, eyebrow: 'Lesson complete', title: title, icon: icon);
  }

  /// A genuine achievement unlock. Every one of the app's 85 achievements
  /// used to unlock in complete silence — no banner, no sound, nothing
  /// distinguished it from routine progress — which throws away the exact
  /// kind of surprise reward moment that makes a learner want to come back.
  static void showAchievementUnlocked(
    BuildContext context,
    AchievementDefinition achievement,
  ) {
    HapticsService.celebrate();
    SoundService().playAchievement();
    show(
      context,
      eyebrow: 'Achievement unlocked!',
      title: '${achievement.title} — ${achievement.reward}',
      icon: Icons.emoji_events_rounded,
      duration: const Duration(seconds: 5),
    );
  }
}
