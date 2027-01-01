import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../data/achievement_data.dart';
import '../models/app_models.dart';
import '../providers/achievement_state.dart';
import '../providers/app_state.dart';
import '../providers/membership_state.dart';
import '../theme/app_theme.dart';
import 'leaderboard_view.dart';

/// Frame colours granted by unlocked profile-style achievements. The most
/// recently earned frame in catalogue order is worn around Leo's portrait.
const _frameColours = <String, Color>{
  'connected': Color(0xFF5C6BC0),
  'ink_glow': AppColors.charcoal,
  'living_language': AppColors.matcha,
  'memory_master': Color(0xFF8E7CC3),
  'season_keeper': AppColors.persimmon,
  'long_journey': Color(0xFF35506B),
};

class PassportView extends ConsumerWidget {
  const PassportView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final stage = progress.evidenceStage;
    final isPlus = ref.watch(membershipProvider).isPlus;
    final unlocked = ref.watch(unlockedAchievementsProvider);
    final styles = unlocked
        .where((item) => item.rewardType == AchievementRewardType.profileStyle)
        .toList();
    final frame = styles.reversed
        .where((item) => _frameColours.containsKey(item.id))
        .firstOrNull;
    final title = styles.reversed
        .where((item) => item.reward.toLowerCase().endsWith('title'))
        .firstOrNull;
    return ResponsiveContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Proficiency Passport',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          const Text(
            'Real abilities are tracked separately and never flattened into one “fluency” score.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.persimmon, Color(0xFFE77862)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: frame == null
                          ? Colors.white.withValues(alpha: .55)
                          : _frameColours[frame.id]!,
                      width: 3.5,
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 46,
                    backgroundColor: Colors.white,
                    backgroundImage: AssetImage(
                      'assets/branding/leo-face-icon.webp',
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LINGUATOMO PASSPORT',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.3,
                        ),
                      ),
                      Text(
                        stage.label,
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(color: Colors.white),
                      ),
                      Text(
                        '${progress.verifiedCanDos} verified Can-Dos',
                        style: const TextStyle(color: Colors.white),
                      ),
                      if (title != null)
                        Text(
                          'Title earned: ${title.reward.replaceAll(RegExp(' title\$'), '')}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      if (isPlus) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                color: Colors.white,
                                size: 12,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Plus supporter',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _LevelCard(
                  label: 'JLPT study target',
                  value: stage.jlpt,
                  note: 'Completed Can-Dos only',
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _LevelCard(
                  label: 'CEFR / JF',
                  value: stage.cefr,
                  note: 'Evidence-based reference',
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _LevelCard(
                  label: 'ILR-oriented',
                  value: stage.ilr,
                  note: 'Functional target',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Skill evidence',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: SkillArea.values
                    .map(
                      (skill) => _SkillRow(
                        skill: skill,
                        evidence: progress.skillEvidence[skill] ?? 0,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => SharePlus.instance.share(
              ShareParams(
                title: 'My LinguaTomo Passport',
                text:
                    'I have verified ${progress.verifiedCanDos} real-world Japanese Can-Dos and reached ${stage.label} (${stage.cefr}) in LinguaTomo.',
              ),
            ),
            icon: const Icon(Icons.ios_share_rounded),
            label: const Text('Share a privacy-safe milestone'),
          ),
          const SizedBox(height: 9),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const LeaderboardView())),
            icon: const Icon(Icons.emoji_events_outlined),
            label: const Text('Open the cosy achievement board'),
          ),
          const SizedBox(height: 14),
          const Card(
            color: AppColors.bambooMist,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.matcha),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'JLPT, CEFR and ILR measure different abilities. Study targets here come only from completed Can-Dos, not placed-out missions or an official exam. Placed-out missions unlock content but never count as evidence. Speaking and writing stay separate from JLPT readiness.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.label,
    required this.value,
    required this.note,
  });
  final String label;
  final String value;
  final String note;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.muted),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.matcha),
          ),
          const SizedBox(height: 3),
          Text(
            note,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 9, color: AppColors.muted),
          ),
        ],
      ),
    ),
  );
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.skill, required this.evidence});
  final SkillArea skill;
  final int evidence;
  @override
  Widget build(BuildContext context) {
    final value = (evidence / 6).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(skill.icon, color: AppColors.matcha),
          const SizedBox(width: 10),
          SizedBox(width: 82, child: Text(skill.label)),
          Expanded(
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$evidence',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
