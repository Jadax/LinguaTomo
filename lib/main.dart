import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'config/storage_keys.dart';
import 'data/achievement_data.dart';
import 'models/app_models.dart';
import 'providers/achievement_state.dart';
import 'providers/app_state.dart';
import 'providers/level_prefs_state.dart';
import 'providers/membership_state.dart';
import 'providers/sync_state.dart';
import 'providers/word_progress_state.dart';
import 'services/cloud_service.dart';
import 'services/sound_service.dart';
import 'services/speech_service.dart';
import 'theme/app_theme.dart';
import 'views/dashboard_view.dart';
import 'views/learning_hub_view.dart';
import 'views/passport_view.dart';
import 'views/snap_grade_view.dart';
import 'views/writing_canvas_view.dart';
import 'views/account_view.dart';
import 'views/welcome_journey_view.dart';
import 'widgets/achievement_banner.dart';
import 'widgets/leo_sprite.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    final userBox = await Hive.openBox<dynamic>(StorageKeys.userData);
    final legacyBox = await Hive.openBox<dynamic>(StorageKeys.legacyUserData);
    if (userBox.isEmpty && legacyBox.isNotEmpty) {
      await userBox.putAll(legacyBox.toMap());
    }
  } catch (e) {
    // Hive initialisation can fail on corrupt files or unsupported platforms.
    // The app stores null-safe fallbacks in every provider's _box getter, so
    // learning continues in memory-only mode until the next launch.
  }
  try {
    await CloudBootstrap.initialize();
  } catch (_) {
    // Account services are an optional enhancement. A transient network or
    // platform failure must never stop a learner opening their local course.
  }
  runApp(const ProviderScope(child: LinguaTomoApp()));
}

class LinguaTomoApp extends ConsumerStatefulWidget {
  const LinguaTomoApp({super.key});

  @override
  ConsumerState<LinguaTomoApp> createState() => _LinguaTomoAppState();
}

class _LinguaTomoAppState extends ConsumerState<LinguaTomoApp> {
  var _ready = false;
  var _showLoading = true;
  var _prepared = false;
  DifficultyTier? _loadingTier;

  @override
  void initState() {
    super.initState();
    // Warm browser/device text-to-speech before the learner taps a speaker.
    unawaited(SpeechService().warmUp());
    unawaited(SoundService().init());
    // Reconcile the cached Plus entitlement with the store in the background.
    ref.read(membershipProvider);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prepared) return;
    _prepared = true;
    _prepare();
  }

  /// The loading screen stays up until the app is genuinely ready: core
  /// artwork is cached, the first frames have rendered, and a short minimum
  /// dwell has passed so Leo's garden walk never feels cut short.
  Future<void> _prepare() async {
    final minimum = Future<void>.delayed(const Duration(milliseconds: 2400));
    final artwork = _precacheArtwork();
    await Future.wait(<Future<void>>[minimum, artwork]);
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _precacheArtwork() async {
    try {
      await Future.wait(<Future<void>>[
        for (final environment in NestEnvironment.values)
          precacheImage(AssetImage(environment.asset), context),
        precacheImage(
          const AssetImage('assets/branding/leo-face-icon.webp'),
          context,
        ),
      ]).timeout(const Duration(milliseconds: 1200), onTimeout: () => <void>[]);
    } catch (_) {
      // Artwork caching is best-effort; the app must always open.
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(experienceProvider);
    final scale = switch (mode) {
      ExperienceMode.visualExplorer => 1.10,
      ExperienceMode.standard => 1.0,
      ExperienceMode.comfort => 1.18,
    };
    final onboardingComplete = ref
        .watch(learnerProfileProvider)
        .onboardingComplete;
    return MaterialApp(
      title: 'LinguaTomo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightFor(mode),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: _showLoading
          ? LeoLoadingScreen(
              reduceMotion: mode == ExperienceMode.comfort,
              ready: _ready,
              needsLevelChoice: !onboardingComplete,
              onTierSelected: (tier) => _loadingTier = tier,
              onFinished: () async {
                if (!mounted) return;
                final tier = _loadingTier;
                // A returning learner has nothing new to apply — the loading
                // screen is just a splash for them, never a repeat of setup.
                if (tier != null) {
                  await ref.read(wordProgressProvider.notifier).setTier(tier);
                  await ref.read(levelPrefsProvider.notifier).setLevel(tier);
                  final start = JourneyStart.values[tier.index];
                  await ref
                      .read(learnerProfileProvider.notifier)
                      .chooseStart(start);
                  if (start != JourneyStart.starter) {
                    await ref
                        .read(progressProvider.notifier)
                        .applyPlacement(start.suggestedPlacementSkip);
                  }
                }
                if (mounted) setState(() => _showLoading = false);
              },
            )
          : onboardingComplete
          ? const AppShell()
          : const WelcomeJourneyView(),
    );
  }
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;
  Timer? _syncDebounce;
  Timer? _boardDebounce;

  @override
  void initState() {
    super.initState();
    AppNavigation.goTo = _selectPage;
    ref.read(progressProvider.notifier).reconcileStreak();
    ref.listenManual(progressProvider, (_, _) => _scheduleSync());
    ref.listenManual(handwritingHistoryProvider, (_, _) => _scheduleSync());
    ref.listenManual(wordProgressProvider, (_, _) => _scheduleSync());
    ref.listenManual(unlockedAchievementsProvider, (previous, next) {
      if (previous?.length == next.length) return;
      _scheduleBoardSync(next.length);
      _celebrateNewUnlocks(previous ?? const [], next);
    });
  }

  /// Every one of the app's 85 achievements used to unlock in complete
  /// silence. Newly unlocked achievements (there is almost always exactly
  /// one, but a big XP jump could cross two thresholds at once) get a
  /// celebration banner each, shown one after another rather than clobbering
  /// each other in the same SnackBar slot.
  void _celebrateNewUnlocks(
    List<AchievementDefinition> previous,
    List<AchievementDefinition> next,
  ) {
    final previousIds = previous.map((item) => item.id).toSet();
    final newlyUnlocked = next
        .where((item) => !previousIds.contains(item.id))
        .toList();
    if (newlyUnlocked.isEmpty) return;
    for (var i = 0; i < newlyUnlocked.length; i++) {
      Future.delayed(Duration(milliseconds: i * 5200), () {
        if (!mounted) return;
        AchievementBanner.showAchievementUnlocked(context, newlyUnlocked[i]);
      });
    }
  }

  @override
  void dispose() {
    _syncDebounce?.cancel();
    _boardDebounce?.cancel();
    if (AppNavigation.goTo == _selectPage) AppNavigation.goTo = null;
    super.dispose();
  }

  void _selectPage(int value) => setState(() => _selectedIndex = value);

  void _scheduleSync() {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(seconds: 3), () {
      ref.read(syncProvider.notifier).syncNow();
    });
  }

  /// Quietly refreshes the learner's public achievement count whenever it
  /// changes — only for adults who explicitly joined the cosy board. The
  /// board shows nickname, count and XP; email is never shared.
  void _scheduleBoardSync(int achievementCount) {
    final prefs = ref.read(leaderboardPrefsProvider);
    const cloud = CloudService();
    if (!prefs.optIn ||
        prefs.nickname.trim().length < 2 ||
        !cloud.isConfigured ||
        cloud.currentUser == null) {
      return;
    }
    _boardDebounce?.cancel();
    _boardDebounce = Timer(const Duration(seconds: 5), () async {
      try {
        await cloud.updatePublicProfile(
          displayName: prefs.nickname,
          leaderboardOptIn: true,
          achievementCount: achievementCount,
          xp: ref.read(progressProvider).xp,
        );
      } catch (_) {
        // The board is a gentle extra; learning is never blocked by it.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(experienceProvider);
    final pages = <Widget>[
      const DashboardView(),
      const LearningHubView(),
      const WritingCanvasView(),
      const SnapGradeView(),
      const PassportView(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.asset(
                'assets/branding/leo-face-icon.webp',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                semanticLabel: 'Leo',
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LinguaTomo',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  'Learn with Leo the cat',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Account and sync',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AccountView())),
            icon: Icon(
              ref.watch(syncProvider).status == SyncStatus.synced
                  ? Icons.cloud_done_rounded
                  : Icons.cloud_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Experience: ${mode.label}',
            onPressed: () => _showExperienceSettings(context),
            icon: const Icon(Icons.accessibility_new_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            // Hidden tabs keep their state but pause their animations, so
            // the Nest's gentle weather never drains the battery elsewhere.
            for (var index = 0; index < pages.length; index++)
              TickerMode(enabled: index == _selectedIndex, child: pages[index]),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectPage,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Nest',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school_rounded),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.draw_outlined),
            selectedIcon: Icon(Icons.draw_rounded),
            label: 'Write',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt_rounded),
            label: 'Photo',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge_rounded),
            label: 'Passport',
          ),
        ],
      ),
    );
  }

  void _showExperienceSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (context) {
        final selected = ref.read(experienceProvider);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Choose your experience',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Text(
                  'This changes presentation, never access to learning.',
                ),
                const SizedBox(height: 12),
                for (final mode in ExperienceMode.values)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: RadioListTile<ExperienceMode>(
                      value: mode,
                      // ignore: deprecated_member_use
                      groupValue: selected,
                      // ignore: deprecated_member_use
                      onChanged: (value) {
                        if (value == null) return;
                        ref.read(experienceProvider.notifier).setMode(value);
                        Navigator.pop(context);
                      },
                      title: Text(
                        mode.label,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(mode.description),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
