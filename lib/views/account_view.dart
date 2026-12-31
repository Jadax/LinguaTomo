import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_info.dart';
import '../config/cloud_config.dart';
import '../data/achievement_data.dart';
import '../providers/achievement_state.dart';
import '../providers/app_state.dart';
import '../providers/membership_state.dart';
import '../providers/sync_state.dart';
import '../services/cloud_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../views/plus_view.dart';
import '../widgets/leo_sprite.dart';

class AccountView extends ConsumerStatefulWidget {
  const AccountView({super.key});

  @override
  ConsumerState<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends ConsumerState<AccountView> {
  final _emailController = TextEditingController();
  final _nicknameController = TextEditingController();
  final CloudService _cloud = const CloudService();
  bool _sending = false;
  String? _message;
  StreamSubscription<dynamic>? _authSubscription;
  bool _leaderboardOptIn = false;
  bool _savingProfile = false;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    if (_cloud.isConfigured) {
      _authSubscription = _cloud.authChanges.listen((event) async {
        if (!mounted) return;
        ref.read(syncProvider.notifier).refreshAuth();
        if (event.session != null) {
          await ref.read(syncProvider.notifier).syncNow();
          await _loadProfile();
        }
      });
      if (_cloud.currentUser != null) _loadProfile();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _resendTimer?.cancel();
    _emailController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _cloud.loadOwnProfile();
      if (!mounted || profile == null) return;
      final nickname = '${profile['display_name'] ?? ''}';
      final optIn = profile['leaderboard_opt_in'] == true;
      setState(() {
        _nicknameController.text = nickname;
        _leaderboardOptIn = optIn;
      });
      await ref.read(leaderboardPrefsProvider.notifier).save(nickname, optIn);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Profile settings will be available after the latest cloud schema is applied.',
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    final nickname = _nicknameController.text.trim();
    if (nickname.length < 2 || nickname.length > 24) {
      setState(
        () => _message = 'Choose a nickname between 2 and 24 characters.',
      );
      return;
    }
    setState(() {
      _savingProfile = true;
      _message = null;
    });
    final progress = ref.read(progressProvider);
    final snapshot = ref.read(achievementSnapshotProvider);
    try {
      await _cloud.updatePublicProfile(
        displayName: nickname,
        leaderboardOptIn: _leaderboardOptIn,
        achievementCount: achievements
            .where((item) => item.unlocked(snapshot))
            .length,
        xp: progress.xp,
      );
      await ref
          .read(leaderboardPrefsProvider.notifier)
          .save(nickname, _leaderboardOptIn);
      if (mounted) {
        setState(
          () => _message = _leaderboardOptIn
              ? 'Nickname saved. You are visible on the cosy board.'
              : 'Nickname saved. Your profile remains private.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Profile settings could not be saved. Your learning progress is still safe.',
        );
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _sendLink() async {
    if (_resendSeconds > 0) return;
    if (!_emailController.text.contains('@')) {
      setState(() => _message = 'Enter a valid email address.');
      return;
    }
    setState(() {
      _sending = true;
      _message = null;
    });
    try {
      await _cloud.sendMagicLink(_emailController.text);
      if (mounted) {
        setState(
          () => _message =
              'A secure sign-in link is on its way. Check your inbox and spam folder.',
        );
        _startResendCountdown();
      }
    } on ArgumentError catch (error) {
      if (mounted) setState(() => _message = error.message?.toString());
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'The sign-in link could not be sent. Your local progress is unaffected.',
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _confirmDeleteCloudData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete cloud data?'),
        content: const Text(
          'This permanently removes your synced progress and profile from '
          'our servers and signs you out. Your local learning on this '
          'device is not affected and keeps working offline. This cannot '
          'be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.persimmon),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete cloud data'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _message = 'Deleting your cloud data…');
    try {
      await _cloud.deleteCloudData();
      await ref.read(syncProvider.notifier).forgetCloudState();
      if (mounted) {
        setState(
          () => _message =
              'Your cloud data has been deleted. Local learning is unaffected.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Could not delete cloud data right now. Please try again, or '
              'email astraiva.apps@gmail.com for help.',
        );
      }
    }
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 45);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _resendSeconds <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendSeconds = 0);
        return;
      }
      setState(() => _resendSeconds--);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(syncProvider);
    final membership = ref.watch(membershipProvider);
    final user = _cloud.currentUser;
    final isPlus = membership.isPlus;
    return Scaffold(
      appBar: AppBar(title: const Text('Account & Sync')),
      body: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Local first, cloud optional',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const LeoSprite(pose: LeoPose.sit, size: 40),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'LinguaTomo works fully without an account. Signing in only adds backup and cross-device continuity.',
            ),
            const SizedBox(height: 14),
            _PlusCard(membership: membership),
            const SizedBox(height: 12),
            if (!CloudConfig.isConfigured)
              const _CloudSetupCard()
            else if (user == null && !isPlus) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.cloud_sync_rounded,
                            color: AppColors.persimmon,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Cloud backup & sync',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Back up your progress and pick it up on another device with LinguaTomo Plus. Your local learning stays free and private either way.',
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: () => openPlus(context),
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: const Text('Explore LinguaTomo Plus'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (user == null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Sign in without a password',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.done,
                        autocorrect: false,
                        onSubmitted: (_) => _sendLink(),
                        decoration: const InputDecoration(
                          labelText: 'Email address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: _sending || _resendSeconds > 0
                            ? null
                            : _sendLink,
                        icon: const Icon(Icons.mark_email_read_outlined),
                        label: Text(
                          _sending
                              ? 'Sending…'
                              : _resendSeconds > 0
                              ? 'Resend in $_resendSeconds seconds'
                              : 'Email me a sign-in link',
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'The link is valid for one sign-in. If it does not arrive after a minute, check spam, then resend it here.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Card(
                color: AppColors.bambooMist,
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person_rounded),
                  ),
                  title: Text(user.email ?? 'LinguaTomo learner'),
                  subtitle: const Text(
                    'Your local learning remains the source of truth.',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Nickname and cosy board',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Your email is never shown. Joining the achievement board is optional and available only to adult accounts.',
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _nicknameController,
                        maxLength: 24,
                        decoration: const InputDecoration(
                          labelText: 'Public nickname',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _leaderboardOptIn,
                        onChanged: (value) =>
                            setState(() => _leaderboardOptIn = value),
                        title: const Text('Join the cosy achievement board'),
                        subtitle: const Text(
                          'Nickname, achievement count and XP only.',
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _savingProfile ? null : _saveProfile,
                        icon: const Icon(Icons.save_rounded),
                        label: Text(
                          _savingProfile ? 'Saving…' : 'Save profile choice',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (isPlus)
                FilledButton.icon(
                  onPressed: sync.status == SyncStatus.syncing
                      ? null
                      : ref.read(syncProvider.notifier).syncNow,
                  icon: const Icon(Icons.cloud_sync_rounded),
                  label: Text(
                    sync.status == SyncStatus.syncing
                        ? 'Syncing…'
                        : 'Back up progress now',
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: () => openPlus(context),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Back up with LinguaTomo Plus'),
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    _syncStatusIcon(sync.status),
                    size: 16,
                    color: _syncStatusColor(sync.status),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _syncStatusLabel(sync),
                      style: TextStyle(
                        fontSize: 12,
                        color: _syncStatusColor(sync.status),
                      ),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () async {
                  await ref.read(syncProvider.notifier).syncNow();
                  await _cloud.signOut();
                  await ref.read(syncProvider.notifier).forgetCloudState();
                },
                child: const Text('Sign out'),
              ),
              TextButton(
                onPressed: _confirmDeleteCloudData,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.persimmon,
                ),
                child: const Text('Delete my cloud data'),
              ),
            ],
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_message!),
              ),
            if (sync.message != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(sync.message!),
              ),
            const SizedBox(height: 16),
            const _PrivacyCard(),
            const SizedBox(height: 12),
            const _SoundSettingsCard(),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppInfo.versionLabel,
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    SizedBox(height: 4),
                    Text('Created by Tushant Sharma'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [SyncStatus] carried distinct copy for offline and error already, but the
/// button and its surrounding text never actually changed appearance for
/// them — an offline learner and one mid-sync error looked identical to a
/// learner who had simply never touched the backup button.
IconData _syncStatusIcon(SyncStatus status) => switch (status) {
  SyncStatus.synced => Icons.cloud_done_rounded,
  SyncStatus.syncing => Icons.cloud_sync_rounded,
  SyncStatus.offline => Icons.cloud_off_rounded,
  SyncStatus.error => Icons.error_outline_rounded,
  SyncStatus.plusRequired => Icons.lock_outline_rounded,
  SyncStatus.localOnly ||
  SyncStatus.signedOut ||
  SyncStatus.ready => Icons.cloud_outlined,
};

Color _syncStatusColor(SyncStatus status) => switch (status) {
  SyncStatus.synced => AppColors.matcha,
  SyncStatus.offline || SyncStatus.error => AppColors.persimmon,
  SyncStatus.syncing ||
  SyncStatus.plusRequired ||
  SyncStatus.localOnly ||
  SyncStatus.signedOut ||
  SyncStatus.ready => AppColors.muted,
};

String _syncStatusLabel(SyncState sync) {
  if (sync.status == SyncStatus.plusRequired) {
    return 'Cloud backup & sync is paused until LinguaTomo Plus is active.';
  }
  if (sync.status == SyncStatus.offline) {
    return 'Offline — will back up once reconnected.';
  }
  if (sync.status == SyncStatus.error) {
    return 'Last backup attempt failed. Your local progress is safe.';
  }
  if (sync.status == SyncStatus.syncing) return 'Backing up now…';
  final lastSync = sync.lastSync;
  if (lastSync == null) return 'Not backed up yet.';
  return 'Last backed up ${_relativeTime(lastSync)}.';
}

String _relativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  final days = diff.inDays;
  return '$days day${days == 1 ? '' : 's'} ago';
}

class _PlusCard extends StatelessWidget {
  const _PlusCard({required this.membership});

  final MembershipState membership;

  @override
  Widget build(BuildContext context) {
    final isPlus = membership.isPlus;
    return Card(
      color: isPlus ? AppColors.bambooMist : const Color(0xFFFFEEE5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: isPlus ? AppColors.matcha : AppColors.persimmon,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isPlus
                        ? membership.lifetime
                              ? 'LinguaTomo Plus — lifetime member'
                              : 'LinguaTomo Plus — active member'
                        : 'LinguaTomo Plus',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              isPlus
                  ? 'Unlimited photo checks, cloud backup and a supporter badge are active. Thank you for keeping LinguaTomo independent.'
                  : 'The core course is free forever. Plus is optional: unlimited photo checks, cloud backup & sync, and a supporter badge on your Passport. No ads, no tracking.',
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => openPlus(context),
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(isPlus ? 'Manage membership' : 'Explore Plus'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoundSettingsCard extends StatefulWidget {
  const _SoundSettingsCard();

  @override
  State<_SoundSettingsCard> createState() => _SoundSettingsCardState();
}

class _SoundSettingsCardState extends State<_SoundSettingsCard> {
  late bool _muted;

  @override
  void initState() {
    super.initState();
    _muted = SoundService().isMuted;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SwitchListTile(
          value: !_muted,
          onChanged: (value) async {
            setState(() => _muted = !value);
            await SoundService().setMuted(!value);
            if (value) SoundService().playTap();
          },
          title: const Text('Play sounds'),
          subtitle: const Text(
            'Gentle chimes for correct answers and rewards.',
          ),
          secondary: Icon(
            _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            color: AppColors.persimmon,
          ),
        ),
      ),
    );
  }
}

class _CloudSetupCard extends StatelessWidget {
  const _CloudSetupCard();
  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.bambooMist,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.cloud_off_rounded, color: AppColors.matcha),
              SizedBox(width: 10),
              Text(
                'Running in private local mode',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Cloud backup is not configured for this build.'),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.charcoal,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const SelectableText(
              'Cloud backup can be added in a future private build.',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'monospace',
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  static final _privacyUrl = Uri.parse(
    'https://astraiva.app/privacy/linguatomo.html',
  );

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, color: AppColors.matcha),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Handwriting photos stay on this device by default. Public profiles, direct messages, and community posting are disabled for child-mode accounts in the cloud security policy.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () =>
                launchUrl(_privacyUrl, mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('Read the Privacy Policy'),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              'Questions or a data-deletion request: astraiva.apps@gmail.com',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
        ],
      ),
    ),
  );
}
