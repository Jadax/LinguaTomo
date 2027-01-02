import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum ExperienceMode { visualExplorer, standard, comfort }

enum WordCategory {
  greetings,
  home,
  people,
  food,
  activities,
  places,
  nature,
  animals,
}

extension WordCategoryX on WordCategory {
  String get label => switch (this) {
    WordCategory.greetings => 'Greetings & Phrases',
    WordCategory.home => 'Home & Daily Life',
    WordCategory.people => 'People & Family',
    WordCategory.food => 'Food & Drink',
    WordCategory.activities => 'Activities & Sports',
    WordCategory.places => 'Places & Travel',
    WordCategory.nature => 'Nature & World',
    WordCategory.animals => 'Animals & Pets',
  };

  IconData get icon => switch (this) {
    WordCategory.greetings => Icons.waving_hand_rounded,
    WordCategory.home => Icons.home_rounded,
    WordCategory.people => Icons.family_restroom_rounded,
    WordCategory.food => Icons.restaurant_rounded,
    WordCategory.activities => Icons.sports_soccer_rounded,
    WordCategory.places => Icons.flight_takeoff_rounded,
    WordCategory.nature => Icons.public_rounded,
    WordCategory.animals => Icons.pets_rounded,
  };
}

enum DifficultyTier { starter, elementary, intermediate, advanced, expert }

extension DifficultyTierX on DifficultyTier {
  String get label => switch (this) {
    DifficultyTier.starter => 'Starter',
    DifficultyTier.elementary => 'Elementary',
    DifficultyTier.intermediate => 'Intermediate',
    DifficultyTier.advanced => 'Advanced',
    DifficultyTier.expert => 'Expert',
  };

  String get description => switch (this) {
    DifficultyTier.starter =>
      'Your first words — greetings, home, food and animals',
    DifficultyTier.elementary =>
      'Everyday life — family, places, activities and nature',
    DifficultyTier.intermediate =>
      'Conversations — feelings, descriptions and daily routines',
    DifficultyTier.advanced =>
      'Complex topics — abstract ideas and detailed expression',
    DifficultyTier.expert =>
      'Nuanced language — formal registers and specialist vocabulary',
  };

  IconData get icon => switch (this) {
    DifficultyTier.starter => Icons.menu_book_rounded,
    DifficultyTier.elementary => Icons.auto_stories_rounded,
    DifficultyTier.intermediate => Icons.school_rounded,
    DifficultyTier.advanced => Icons.workspace_premium_rounded,
    DifficultyTier.expert => Icons.emoji_events_rounded,
  };

  int get wordCount => switch (this) {
    DifficultyTier.starter => 40,
    DifficultyTier.elementary => 40,
    DifficultyTier.intermediate => 40,
    DifficultyTier.advanced => 40,
    DifficultyTier.expert => 40,
  };
}

enum NestEnvironment {
  fireside,
  springVeranda,
  nightTrain,
  snowLodge,
  japanHome,
  rainyLibrary,
}

extension NestEnvironmentX on NestEnvironment {
  String get label => switch (this) {
    NestEnvironment.fireside => 'Fireside Nest',
    NestEnvironment.springVeranda => 'Sakura Veranda',
    NestEnvironment.nightTrain => 'Night Train Nook',
    NestEnvironment.snowLodge => 'Snow-country Lodge',
    NestEnvironment.japanHome => 'Home in Japan',
    NestEnvironment.rainyLibrary => 'Rainy Reading Room',
  };

  String get asset => switch (this) {
    NestEnvironment.fireside => 'assets/branding/nest-home-pixel.webp',
    NestEnvironment.springVeranda => 'assets/branding/nest-spring-pixel.webp',
    NestEnvironment.nightTrain => 'assets/branding/nest-journey-pixel.webp',
    NestEnvironment.snowLodge => 'assets/branding/nest-winter-pixel.webp',
    NestEnvironment.japanHome => 'assets/branding/nest-japan-pixel.webp',
    NestEnvironment.rainyLibrary => 'assets/branding/leo-nest-room.webp',
  };
}

enum JourneyStart { starter, elementary, intermediate, advanced, expert }

extension JourneyStartX on JourneyStart {
  String get label => switch (this) {
    JourneyStart.starter => 'Starter',
    JourneyStart.elementary => 'Elementary',
    JourneyStart.intermediate => 'Intermediate',
    JourneyStart.advanced => 'Advanced',
    JourneyStart.expert => 'Expert',
  };

  String get guide => switch (this) {
    JourneyStart.starter => 'I am beginning with kana and first conversations.',
    JourneyStart.elementary => 'I know some basics and may be around JLPT N5.',
    JourneyStart.intermediate =>
      'I can manage daily topics and may be around N4 or N3.',
    JourneyStart.advanced =>
      'I can follow detailed Japanese and may be around N2.',
    JourneyStart.expert =>
      'I am preparing for N1 and professional working ability.',
  };

  int get suggestedPlacementSkip => switch (this) {
    JourneyStart.starter => 0,
    JourneyStart.elementary => 2,
    JourneyStart.intermediate => 6,
    JourneyStart.advanced => 12,
    JourneyStart.expert => 16,
  };
}

@immutable
class LearnerProfile {
  const LearnerProfile({this.start, this.onboardingComplete = false});

  final JourneyStart? start;
  final bool onboardingComplete;
}

extension ExperienceModeX on ExperienceMode {
  String get label => switch (this) {
    ExperienceMode.visualExplorer => 'Visual Explorer',
    ExperienceMode.standard => 'Standard',
    ExperienceMode.comfort => 'Comfort',
  };

  String get description => switch (this) {
    ExperienceMode.visualExplorer =>
      'Large visuals, narration, and minimal typing',
    ExperienceMode.standard => 'The complete cosy, animated experience',
    ExperienceMode.comfort =>
      'Large type, strong contrast, reduced motion and lighter animations',
  };
}

enum ProficiencyStage {
  kittenSteps,
  firstEncounters,
  dailyLife,
  independent,
  connected,
  professional,
}

extension ProficiencyStageX on ProficiencyStage {
  String get label => switch (this) {
    ProficiencyStage.kittenSteps => 'Kitten Steps',
    ProficiencyStage.firstEncounters => 'First Encounters',
    ProficiencyStage.dailyLife => 'Daily Life',
    ProficiencyStage.independent => 'Independent Japan',
    ProficiencyStage.connected => 'Connected Japan',
    ProficiencyStage.professional => 'Professional Japan',
  };

  String get jlpt => switch (this) {
    ProficiencyStage.kittenSteps => 'Pre-N5',
    ProficiencyStage.firstEncounters => 'N5',
    ProficiencyStage.dailyLife => 'N4',
    ProficiencyStage.independent => 'N3',
    ProficiencyStage.connected => 'N2',
    ProficiencyStage.professional => 'N1+',
  };

  String get cefr => switch (this) {
    ProficiencyStage.kittenSteps => 'Pre-A1',
    ProficiencyStage.firstEncounters => 'A1',
    ProficiencyStage.dailyLife => 'A2',
    ProficiencyStage.independent => 'B1',
    ProficiencyStage.connected => 'B2',
    ProficiencyStage.professional => 'C1',
  };

  String get ilr => switch (this) {
    ProficiencyStage.kittenSteps => 'ILR 0',
    ProficiencyStage.firstEncounters => 'ILR 0+',
    ProficiencyStage.dailyLife => 'ILR 1',
    ProficiencyStage.independent => 'ILR 1+/2',
    ProficiencyStage.connected => 'ILR 2',
    ProficiencyStage.professional => 'ILR 2+/3',
  };
}

enum SkillArea { listening, speaking, reading, writing, interaction, culture }

extension SkillAreaX on SkillArea {
  String get label => name[0].toUpperCase() + name.substring(1);

  IconData get icon => switch (this) {
    SkillArea.listening => Icons.headphones_rounded,
    SkillArea.speaking => Icons.mic_rounded,
    SkillArea.reading => Icons.menu_book_rounded,
    SkillArea.writing => Icons.draw_rounded,
    SkillArea.interaction => Icons.forum_rounded,
    SkillArea.culture => Icons.temple_buddhist_rounded,
  };
}

@immutable
class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.district,
    required this.canDo,
    required this.stage,
    required this.skills,
    required this.phrase,
    required this.reading,
    required this.translation,
    required this.options,
    required this.correctOption,
    required this.cultureNote,
    required this.reward,
    required this.rewardEmoji,
    this.prerequisite,
    this.xp = 50,
  });

  final String id;
  final String title;
  final String district;
  final String canDo;
  final ProficiencyStage stage;
  final Set<SkillArea> skills;
  final String phrase;
  final String reading;
  final String translation;
  final List<String> options;
  final int correctOption;
  final String cultureNote;
  final String reward;
  final String rewardEmoji;
  final String? prerequisite;
  final int xp;
}

@immutable
class DailyPostcard {
  const DailyPostcard({
    required this.id,
    required this.location,
    required this.emoji,
    required this.words,
    required this.phrase,
    required this.translation,
    required this.cultureNote,
  });

  final String id;
  final String location;
  final String emoji;
  final List<String> words;
  final String phrase;
  final String translation;
  final String cultureNote;
}

@immutable
class LearnerProgress {
  const LearnerProgress({
    this.completedMissions = const {},
    this.placedOutMissions = const {},
    this.completedPostcards = const {},
    this.unlockedRewards = const {'Welcome cushion'},
    this.skillEvidence = const {},
    this.activityDates = const {},
    this.xp = 0,
    this.dailyXp = 0,
    this.dailyXpDate = '',
    this.streakFreezes = 2,
    this.frozenDates = const {},
    this.streakFreezeWatermark = 0,
  });

  final Set<String> completedMissions;
  final Set<String> placedOutMissions;
  final Set<String> completedPostcards;
  final Set<String> unlockedRewards;
  final Map<SkillArea, int> skillEvidence;
  final Set<String> activityDates;
  final int xp;

  /// XP earned on [dailyXpDate], reset the first time XP is added on a new
  /// local day. The dashboard goal must show real XP, not an estimate from
  /// lesson history (which counted older lessons and over-reported a 40 XP
  /// first lesson as 50/50).
  final int dailyXp;
  final String dailyXpDate;
  final int streakFreezes;

  /// Calendar days a streak freeze bridged instead of real activity — see
  /// [ProgressNotifier.reconcileStreak]. Kept separate from [activityDates]
  /// so a frozen day is never mistaken for genuine practice in learning
  /// stats, while still counting toward [streak] itself.
  final Set<String> frozenDates;

  /// The highest streak length (in whole weeks) a freeze has already been
  /// awarded for, so the weekly bonus in [ProgressNotifier.reconcileStreak]
  /// grants once per milestone rather than once per app launch.
  final int streakFreezeWatermark;

  LearnerProgress copyWith({
    Set<String>? completedMissions,
    Set<String>? placedOutMissions,
    Set<String>? completedPostcards,
    Set<String>? unlockedRewards,
    Map<SkillArea, int>? skillEvidence,
    Set<String>? activityDates,
    int? xp,
    int? dailyXp,
    String? dailyXpDate,
    int? streakFreezes,
    Set<String>? frozenDates,
    int? streakFreezeWatermark,
  }) => LearnerProgress(
    completedMissions: completedMissions ?? this.completedMissions,
    placedOutMissions: placedOutMissions ?? this.placedOutMissions,
    completedPostcards: completedPostcards ?? this.completedPostcards,
    unlockedRewards: unlockedRewards ?? this.unlockedRewards,
    skillEvidence: skillEvidence ?? this.skillEvidence,
    activityDates: activityDates ?? this.activityDates,
    xp: xp ?? this.xp,
    dailyXp: dailyXp ?? this.dailyXp,
    dailyXpDate: dailyXpDate ?? this.dailyXpDate,
    streakFreezes: streakFreezes ?? this.streakFreezes,
    frozenDates: frozenDates ?? this.frozenDates,
    streakFreezeWatermark: streakFreezeWatermark ?? this.streakFreezeWatermark,
  );

  /// Value equality keeps Riverpod from rebuilding — and the cloud debounce
  /// from re-syncing — when a merge or restore produces identical progress.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LearnerProgress &&
          setEquals(completedMissions, other.completedMissions) &&
          setEquals(placedOutMissions, other.placedOutMissions) &&
          setEquals(completedPostcards, other.completedPostcards) &&
          setEquals(unlockedRewards, other.unlockedRewards) &&
          mapEquals(skillEvidence, other.skillEvidence) &&
          setEquals(activityDates, other.activityDates) &&
          xp == other.xp &&
          dailyXp == other.dailyXp &&
          dailyXpDate == other.dailyXpDate &&
          streakFreezes == other.streakFreezes &&
          setEquals(frozenDates, other.frozenDates) &&
          streakFreezeWatermark == other.streakFreezeWatermark;

  @override
  int get hashCode => Object.hash(
    completedMissions.length,
    placedOutMissions.length,
    completedPostcards.length,
    unlockedRewards.length,
    skillEvidence.length,
    activityDates.length,
    xp,
    dailyXp,
    dailyXpDate,
    streakFreezes,
    frozenDates.length,
    streakFreezeWatermark,
  );

  int get verifiedCanDos => completedMissions.length;

  /// XP earned today only. A stored value from an earlier day reads as 0.
  int get xpToday => dailyXpDate == dateKey(DateTime.now()) ? dailyXp : 0;

  /// A day a streak freeze bridged counts the same as a day of real
  /// practice for the visible streak count — that is the entire point of
  /// spending a freeze.
  int get streak => consecutiveDayStreak({...activityDates, ...frozenDates});

  int get level => (xp / 100).floor();

  String get levelTitle => switch (level) {
    < 5 => 'Explorer',
    < 10 => 'Traveller',
    < 20 => 'Scholar',
    < 35 => 'Sage',
    < 50 => 'Master',
    _ => 'Grand Master',
  };

  ProficiencyStage _stageFor(int count) {
    if (count >= 18) return ProficiencyStage.professional;
    if (count >= 14) return ProficiencyStage.connected;
    if (count >= 10) return ProficiencyStage.independent;
    if (count >= 6) return ProficiencyStage.dailyLife;
    if (count >= 2) return ProficiencyStage.firstEncounters;
    return ProficiencyStage.kittenSteps;
  }

  /// Content scope: includes missions placed out at onboarding so a learner
  /// who starts at a higher tier still gets matching writing and photo targets.
  ProficiencyStage get stage =>
      _stageFor({...completedMissions, ...placedOutMissions}.length);

  /// Evidence for the Passport: placed-out missions unlock content but are not
  /// proof of ability, so they must never lift a displayed study stage.
  ProficiencyStage get evidenceStage => _stageFor(completedMissions.length);
}

@immutable
class HandwritingRecord {
  const HandwritingRecord({
    required this.character,
    required this.score,
    required this.accuracy,
    required this.balance,
    required this.createdAt,
    required this.evidenceMode,
  });

  final String character;
  final int score;
  final int accuracy;
  final int balance;
  final DateTime createdAt;
  final String evidenceMode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HandwritingRecord &&
          character == other.character &&
          score == other.score &&
          accuracy == other.accuracy &&
          balance == other.balance &&
          createdAt == other.createdAt &&
          evidenceMode == other.evidenceMode;

  @override
  int get hashCode =>
      Object.hash(character, score, accuracy, balance, createdAt, evidenceMode);
}

@immutable
class Word {
  const Word({
    required this.id,
    required this.japanese,
    required this.romaji,
    required this.english,
    required this.category,
    required this.tier,
    required this.emoji,
    this.exampleSentence,
    this.exampleTranslation,
  });

  final String id;
  final String japanese;
  final String romaji;
  final String english;
  final WordCategory category;
  final DifficultyTier tier;
  final String emoji;
  final String? exampleSentence;
  final String? exampleTranslation;

  bool get hasExample => exampleSentence != null && exampleSentence!.isNotEmpty;
}

/// The canonical `YYYY-MM-DD` key for a local calendar day. Every streak,
/// activity set and daily goal in the app must use this one function, so a
/// day recorded by one feature is always the same day to every other.
String dateKey(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

/// Counts back from today over consecutive days present in [activityDates].
///
/// A learner who has not studied yet today keeps yesterday's streak, so the
/// number never drops until a whole day has genuinely been missed.
int consecutiveDayStreak(Set<String> activityDates) {
  if (activityDates.isEmpty) return 0;
  var cursor = DateTime.now();
  var count = 0;
  while (activityDates.contains(dateKey(cursor))) {
    count++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  if (count == 0) {
    cursor = DateTime.now().subtract(const Duration(days: 1));
    while (activityDates.contains(dateKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
  }
  return count;
}
