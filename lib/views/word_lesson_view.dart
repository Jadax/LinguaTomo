import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/word_bank.dart';
import '../models/app_models.dart';
import '../providers/app_state.dart';
import '../providers/word_progress_state.dart';
import '../providers/word_review_state.dart';
import '../services/haptics_service.dart';
import '../services/sound_service.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/achievement_banner.dart';
import '../widgets/leo_sprite.dart';

class WordLessonView extends ConsumerStatefulWidget {
  const WordLessonView({
    super.key,
    this.words,
    this.filterCategory,
    this.filterTier,
  });

  final List<Word>? words;
  final WordCategory? filterCategory;
  final DifficultyTier? filterTier;

  @override
  ConsumerState<WordLessonView> createState() => _WordLessonViewState();
}

class _WordLessonViewState extends ConsumerState<WordLessonView> {
  // Not `final`: a lesson that falls below the pass gate replaces this with
  // just the missed words for a focused retry (see `_retryFailed`). A `final`
  // field would throw `LateInitializationError` on that reassignment.
  late List<Word> _words;
  var _currentIndex = 0;
  var _phase = _LessonPhase.intro;
  var _correctCount = 0;
  var _answered = false;
  var _selectedOption = -1;
  late List<String> _options;
  late List<bool> _answerResults;

  /// Every word in this lesson as first presented. `_words` is replaced by the
  /// missed subset during a retry, but words the learner already answered
  /// correctly in the first pass still belong to the lesson: they must be
  /// credited as learned and counted in the final score/XP when it finishes.
  late List<Word> _lessonWords;

  /// Word IDs answered correctly in an earlier attempt of this same lesson.
  final Set<String> _masteredEarlier = {};
  var _isRetry = false;
  final _speech = SpeechService();
  final _rng = math.Random();
  late final bool _showIntro;
  late final bool _isFirstLesson;
  late final bool _isReverseQuiz;

  /// Advanced+ lessons ask the learner to type the romaji from memory rather
  /// than recognise it among options — production recall is a meaningfully
  /// harder and more useful test than multiple choice, and the app had no
  /// quiz format anywhere that demanded it.
  late final bool _isTypedQuiz;
  final _typedController = TextEditingController();
  var _typedWasCorrect = false;

  /// Elementary-tier forward quizzes hide the meaning emoji, leaving only
  /// the auto-played audio to identify the word by. Without this the emoji
  /// gives the meaning away visually before the learner ever needs to
  /// listen, so a "recognition" quiz that always shows the answer's own
  /// picture was never actually testing listening comprehension.
  late final bool _isListeningQuiz;

  /// True for a word already learned that was mixed into this lesson purely
  /// for spaced-repetition practice (see [_interleaveDueReviews]). A review
  /// word skips the introduce phase entirely — the learner already met it —
  /// and goes straight to a quiz rep, which is what interleaving new and
  /// review material actually means rather than blocking them into separate
  /// screens.
  late List<bool> _isReviewWord;

  // Review words contribute one step (quiz only); new words contribute two
  // (introduce, then quiz).
  int get _totalSteps => _isReviewWord.isEmpty
      ? 0
      : List.generate(
          _words.length,
          (i) => _isReviewWord[i] ? 1 : 2,
        ).reduce((a, b) => a + b);
  int get _missedCount {
    var missed = 0;
    for (var i = 0; i < _words.length && i < _answerResults.length; i++) {
      if (!_answerResults[i]) missed++;
    }
    return missed;
  }

  int get _currentStep {
    var steps = 0;
    for (var i = 0; i < _currentIndex && i < _isReviewWord.length; i++) {
      steps += _isReviewWord[i] ? 1 : 2;
    }
    if (_phase == _LessonPhase.quiz &&
        _currentIndex < _isReviewWord.length &&
        !_isReviewWord[_currentIndex]) {
      steps += 1;
    }
    return steps;
  }

  @override
  void initState() {
    super.initState();
    if (widget.words != null) {
      _words = widget.words!;
      _showIntro = false;
    } else if (widget.filterCategory != null && widget.filterTier != null) {
      _words = _generateFilteredLesson(
        category: widget.filterCategory!,
        tier: widget.filterTier!,
      );
      _showIntro = false;
    } else {
      _words = ref.read(wordProgressProvider.notifier).generateLesson();
      _showIntro = true;
    }
    final wp = ref.read(wordProgressProvider);
    _isFirstLesson = wp.wordsLearned == 0;
    // Interleaving new material with material that is actually due for
    // review beats blocking them into separate sessions — but only for the
    // app's own recommended lesson. A themed lesson stays exactly what was
    // asked for, though it may already contain learned words as filler (see
    // _generateFilteredLesson) once a category runs low on new ones.
    if (_showIntro) {
      _words = [..._words, ..._interleaveDueReviews(wp)];
    }
    // A word the learner has already completed skips straight to the quiz —
    // there is nothing to re-teach, and testing recall is the point of a
    // review rep. This applies uniformly, so the dashboard's dedicated
    // "practise due words" button (which passes only already-learned words)
    // also skips the redundant re-teach step, not just interleaved words.
    _isReviewWord = _words
        .map((w) => wp.completedWords.contains(w.id))
        .toList();
    _lessonWords = List<Word>.unmodifiable(_words);
    // Reverse quiz (English prompt → pick Japanese) for intermediate+ tiers.
    final highestTier = _words.isEmpty
        ? DifficultyTier.starter
        : _words.map((w) => w.tier).reduce((a, b) => a.index > b.index ? a : b);
    _isReverseQuiz =
        highestTier.index >= DifficultyTier.intermediate.index &&
        !_isFirstLesson;
    _isTypedQuiz =
        highestTier.index >= DifficultyTier.advanced.index && !_isFirstLesson;
    _isListeningQuiz =
        highestTier == DifficultyTier.elementary && !_isFirstLesson;
    if (_showIntro) {
      _phase = _LessonPhase.intro;
    } else {
      _phase = _isReviewWord.isNotEmpty && _isReviewWord[0]
          ? _LessonPhase.quiz
          : _LessonPhase.introduce;
    }
    _answerResults = List.filled(_words.length, false);
    _prepareQuiz();
    // Listen-first intro for lessons that begin directly on a word.
    if (!_showIntro && _words.isNotEmpty) {
      _autoPlay(_words[0].japanese);
    }
  }

  /// Up to two words that are already learned and genuinely due for review
  /// (via [wordReviewProvider]'s FSRS schedule), chosen to mix into a new
  /// lesson. Never pulls in a word already present in this lesson.
  List<Word> _interleaveDueReviews(WordProgress wp) {
    final dueIds = ref.read(wordReviewProvider).dueAmong(wp.completedWords);
    final freshIds = _words.map((w) => w.id).toSet();
    final candidates = dueIds.where((id) => !freshIds.contains(id)).toList()
      ..shuffle(_rng);
    return candidates
        .take(2)
        .map((id) => wordBankById[id])
        .whereType<Word>()
        .toList();
  }

  List<Word> _generateFilteredLesson({
    required WordCategory category,
    required DifficultyTier tier,
  }) {
    final allWords = wordsForTierInOrder(
      tier,
    ).where((word) => word.category == category).toList(growable: false);
    final completed = ref.read(wordProgressProvider).completedWords;
    final incomplete = allWords
        .where((w) => !completed.contains(w.id))
        .toList();
    if (incomplete.length >= 5) {
      return incomplete.take(5).toList();
    }
    final alreadyLearned = allWords
        .where((w) => completed.contains(w.id))
        .toList();
    final pool = [...incomplete, ...alreadyLearned];
    return pool.take(5).toList();
  }

  @override
  void dispose() {
    _speech.dispose();
    _typedController.dispose();
    super.dispose();
  }

  // Listen-first: a young or pre-reading learner should hear each new word
  // as soon as it appears, without hunting for the speaker icon. Safe to call
  // repeatedly; speech simply restarts the latest word.
  void _autoPlay(String japanese) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speech.speakJapanese(japanese);
    });
  }

  void _prepareQuiz() {
    if (_currentIndex >= _words.length) return;
    final current = _words[_currentIndex];
    _answered = false;
    _selectedOption = -1;
    _typedController.clear();
    if (_isTypedQuiz) return;
    if (_isReverseQuiz) {
      // Reverse: show English, pick the correct Japanese.
      final correctAnswer = current.japanese;
      final distractors = _distractorWords(
        current,
      ).map((word) => word.japanese).toList();
      _options = [correctAnswer, ...distractors]..shuffle(_rng);
    } else {
      // Forward: show Japanese, pick the correct English.
      final correctAnswer = current.english;
      final distractors = _distractorWords(
        current,
      ).map((word) => word.english).toList();
      _options = [correctAnswer, ...distractors]..shuffle(_rng);
    }
  }

  /// Plausible alternatives make recall meaningful: start in the same lesson
  /// theme and tier, then widen only as needed. Never use duplicate labels.
  List<Word> _distractorWords(Word current) {
    final pools = <Iterable<Word>>[
      wordBank.where(
        (word) =>
            word.id != current.id &&
            word.category == current.category &&
            word.tier == current.tier,
      ),
      wordBank.where(
        (word) => word.id != current.id && word.category == current.category,
      ),
      wordBank.where(
        (word) => word.id != current.id && word.tier == current.tier,
      ),
    ];
    final selected = <Word>[];
    final labels = <String>{current.english.toLowerCase()};
    for (final pool in pools) {
      final shuffled = pool.toList()..shuffle(_rng);
      for (final word in shuffled) {
        if (labels.add(word.english.toLowerCase())) selected.add(word);
        if (selected.length == 3) return selected;
      }
    }
    return selected;
  }

  void _startQuizPhase() {
    setState(() => _phase = _LessonPhase.quiz);
  }

  void _checkAnswer(int index) {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selectedOption = index;
    });
    final current = _words[_currentIndex];
    final correctAnswer = _isReverseQuiz ? current.japanese : current.english;
    final isCorrect = _options[index] == correctAnswer;
    if (isCorrect) {
      _correctCount++;
      SoundService().playCorrect();
      HapticsService.correct();
    } else {
      SoundService().playWrong();
      HapticsService.wrong();
    }
    _answerResults[_currentIndex] = isCorrect;
    // Every answer is a genuine recall event, whether the word is brand new
    // or interleaved in for review — this is what actually schedules the
    // word's next appearance, not just the growth-stage counter.
    ref.read(wordReviewProvider.notifier).rate(current.id, correct: isCorrect);
  }

  /// Normalises romaji for comparison: case and stray whitespace should
  /// never be the reason a correct answer is marked wrong.
  String _normalizeRomaji(String input) =>
      input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  void _checkTypedAnswer() {
    if (_answered) return;
    final current = _words[_currentIndex];
    final isCorrect =
        _normalizeRomaji(_typedController.text) ==
        _normalizeRomaji(current.romaji);
    setState(() {
      _answered = true;
      _typedWasCorrect = isCorrect;
    });
    if (isCorrect) {
      _correctCount++;
      SoundService().playCorrect();
      HapticsService.correct();
    } else {
      SoundService().playWrong();
      HapticsService.wrong();
    }
    _answerResults[_currentIndex] = isCorrect;
    ref.read(wordReviewProvider.notifier).rate(current.id, correct: isCorrect);
  }

  void _nextWord() {
    setState(() {
      _currentIndex++;
      if (_currentIndex < _words.length) {
        _phase = _isReviewWord[_currentIndex]
            ? _LessonPhase.quiz
            : _LessonPhase.introduce;
        _prepareQuiz();
        _autoPlay(_words[_currentIndex].japanese);
      }
    });
  }

  void _retryFailed() {
    final retryWords = <Word>[];
    for (var i = 0; i < _words.length; i++) {
      if (_answerResults[i]) {
        // Remember the words already mastered in this attempt; a retry only
        // replaces `_words` with the missed ones, so without this the
        // learner's earlier correct answers were never marked as learned.
        _masteredEarlier.add(_words[i].id);
      } else {
        retryWords.add(_words[i]);
      }
    }
    // Every wrong word is already known, so there is nothing left to retry.
    // This only happens on a short lesson (see `_passThreshold`) that the
    // learner answered perfectly; treat it as a pass rather than clearing
    // `_words` down to empty and landing on a dead "no words available" view.
    if (retryWords.isEmpty) {
      _finish();
      return;
    }
    setState(() {
      _words = retryWords;
      _currentIndex = 0;
      _correctCount = 0;
      _answered = false;
      _selectedOption = -1;
      _answerResults = List.filled(retryWords.length, false);
      // A missed word gets the full introduce step again regardless of
      // whether it was new or an interleaved review — it clearly needs the
      // reminder.
      _isReviewWord = List.filled(retryWords.length, false);
      _isRetry = true;
      _phase = _LessonPhase.introduce;
      _prepareQuiz();
    });
  }

  void _finish() {
    // Across a retry the lesson's words are the original list, not just the
    // retried subset; correctness is everything mastered earlier plus what
    // was answered correctly in the current attempt.
    final wordIds = <String>{
      for (final word in _lessonWords) word.id,
      for (final word in _words) word.id,
    }.toList();
    final correctIds = <String>{..._masteredEarlier};
    for (var i = 0; i < _words.length; i++) {
      if (_answerResults[i]) correctIds.add(_words[i].id);
    }
    final totalWords = wordIds.length;
    final totalCorrect = correctIds.length;
    ref
        .read(wordProgressProvider.notifier)
        .completeLesson(
          wordIds: wordIds,
          correctCount: totalCorrect,
          correctWordIds: correctIds.toList(),
        );
    // XP: 10 per correct + 15 bonus for perfect + streak bonus.
    final perfect = totalWords > 0 && totalCorrect == totalWords;
    final streak = ref.read(wordProgressProvider).wordStreak;
    final xpEarned = _lessonXp(
      correct: totalCorrect,
      total: totalWords,
      streak: streak,
    );
    ref.read(progressProvider.notifier).addXp(xpEarned);
    if (perfect) SoundService().playLessonComplete();
    if (mounted) {
      AchievementBanner.showLessonComplete(
        context,
        title: perfect ? 'Perfect! +$xpEarned XP' : 'Well done! +$xpEarned XP',
        icon: perfect ? Icons.workspace_premium_rounded : Icons.star_rounded,
      );
      Navigator.of(context).pop(
        LessonResult(
          totalWords: totalWords,
          correctCount: totalCorrect,
          xpEarned: xpEarned,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Word Lesson')),
        body: const Center(
          child: Text('No words available. Try a different tier.'),
        ),
      );
    }
    if (_phase == _LessonPhase.intro) return _buildIntro();
    if (_currentIndex >= _words.length) return _buildResults();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Step ${_currentStep + 1} of $_totalSteps',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: _currentStep / _totalSteps,
            minHeight: 4,
            backgroundColor: AppColors.bambooMist,
          ),
        ),
      ),
      body: _phase == _LessonPhase.introduce ? _buildIntroduce() : _buildQuiz(),
      bottomNavigationBar: _phase == _LessonPhase.quiz && _answered
          ? _buildNextButtonBar()
          : null,
    );
  }

  /// Keeps the primary lesson action visible on short desktop and landscape
  /// viewports instead of letting it sit partly clipped below the fold.
  Widget _buildNextButtonBar() => SafeArea(
    top: false,
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _nextWord,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: Text(
              _currentIndex < _words.length - 1 ? 'Next word' : 'See results',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    ),
  );

  // ── INTRO PHASE ──────────────────────────────────────────────────
  // Friendly start screen before the lesson begins.
  Widget _buildIntro() {
    final tier = ref.read(wordProgressProvider).currentTier;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          fillHeight: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Center(
                child: LeoSprite(
                  pose: _isFirstLesson ? LeoPose.celebrate : LeoPose.smile,
                  size: 160,
                ),
              ),
              const SizedBox(height: 28),
              if (_isFirstLesson) ...[
                Text(
                  'Your first lesson!',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '5 ${tier.label} words coming your way!',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Leo shows you each word, then quizzes you.\nTap the speaker to hear it aloud.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                Text(
                  'Next: 5 ${tier.label} words',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'See the word, learn it, then quiz.',
                  style: TextStyle(fontSize: 15, color: AppColors.muted),
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(flex: 3),
              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: FilledButton(
                  onPressed: () => setState(() {
                    _phase = _isReviewWord.isNotEmpty && _isReviewWord[0]
                        ? _LessonPhase.quiz
                        : _LessonPhase.introduce;
                    if (_words.isNotEmpty) _autoPlay(_words[0].japanese);
                  }),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: const Text(
                    "Let's go!",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── INTRODUCE PHASE ────────────────────────────────────────────────
  // Show the word with emoji, reading, meaning and audio.
  // Context-first: show example sentence to teach the word in use.
  Widget _buildIntroduce() {
    final word = _words[_currentIndex];
    return ResponsiveContent(
      fillHeight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(flex: 2),
          Center(
            child: _SoundTap(
              onTap: () => _speech.speakJapanese(word.japanese),
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.sakura.withValues(alpha: .25),
                  shape: BoxShape.circle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      word.category.icon,
                      color: AppColors.persimmon,
                      size: 64,
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.volume_up_rounded,
                      color: AppColors.persimmon,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _speech.voiceAvailable,
            builder: (context, available, _) {
              if (available) return const SizedBox.shrink();
              return const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'No Japanese voice found in this browser. Read the romaji below, or open the app in Chrome or Edge for audio.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.persimmon),
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          Center(
            child: Text(
              word.japanese,
              style: Theme.of(
                context,
              ).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              word.romaji,
              style: const TextStyle(
                fontSize: 20,
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Context sentence — shown first for context-first learning.
          if (word.hasExample) ...[
            const SizedBox(height: 20),
            _ContextSentence(
              sentence: word.exampleSentence!,
              translation: word.exampleTranslation!,
              onTap: () => _speech.speakJapanese(word.exampleSentence!),
            ),
          ],
          const SizedBox(height: 12),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.matcha.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                word.english,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.matcha,
                ),
              ),
            ),
          ),
          if (_isFirstLesson) ...[
            const SizedBox(height: 16),
            _TutorialBubble(text: 'Tap the speaker to hear it!'),
            const SizedBox(height: 24),
          ],
          const Spacer(flex: 3),
          Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: FilledButton(
              onPressed: _startQuizPhase,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              child: const Text(
                'Got it!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── QUIZ PHASE ─────────────────────────────────────────────────────
  // Forward: show emoji + speaker, pick English meaning.
  // Reverse: show English meaning, pick the Japanese word.
  Widget _buildQuiz() {
    final word = _words[_currentIndex];
    if (_isTypedQuiz) return _buildTypedQuiz(word);
    if (_isReverseQuiz) return _buildReverseQuiz(word);
    return ResponsiveContent(
      fillHeight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Center(
            child: _SoundTap(
              onTap: () => _speech.speakJapanese(word.japanese),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.sakura.withValues(alpha: .25),
                  shape: BoxShape.circle,
                ),
                child: _isListeningQuiz && !_answered
                    ? const Center(
                        child: Icon(
                          Icons.headphones_rounded,
                          color: AppColors.persimmon,
                          size: 48,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _answered
                                ? word.category.icon
                                : Icons.volume_up_rounded,
                            color: AppColors.persimmon,
                            size: _answered ? 40 : 44,
                          ),
                          if (_answered) ...[
                            const SizedBox(height: 2),
                            const Icon(
                              Icons.volume_up_rounded,
                              color: AppColors.persimmon,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedOpacity(
            opacity: _answered ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Center(
              child: Text(
                word.japanese,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedOpacity(
            opacity: _answered ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Center(
              child: Text(
                word.romaji,
                style: const TextStyle(fontSize: 16, color: AppColors.muted),
              ),
            ),
          ),
          const SizedBox(height: 28),
          if (!_answered)
            Text(
              _isListeningQuiz
                  ? 'Listen carefully, then choose the meaning!'
                  : 'Tap the speaker to listen!',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.persimmon),
              textAlign: TextAlign.center,
            ),
          if (_isFirstLesson && !_answered) ...[
            _TutorialBubble(text: 'Pick the right meaning!'),
            const SizedBox(height: 12),
          ],
          Text(
            'What does this mean?',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AnswerOption(
                text: _options[i],
                selected: _selectedOption == i,
                correct: _answered && _options[i] == word.english,
                wrong:
                    _answered &&
                    _selectedOption == i &&
                    _options[i] != word.english,
                enabled: !_answered,
                onTap: () => _checkAnswer(i),
              ),
            ),
          const Spacer(),
          if (_answered && word.hasExample) ...[
            _ContextSentence(
              sentence: word.exampleSentence!,
              translation: word.exampleTranslation!,
              onTap: () => _speech.speakJapanese(word.exampleSentence!),
            ),
            const SizedBox(height: 8),
          ],
          if (_answered)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LeoSprite(
                    pose: _answerResults[_currentIndex]
                        ? LeoPose.smile
                        : LeoPose.meow,
                    size: 44,
                    semanticLabel: _answerResults[_currentIndex]
                        ? 'Leo is happy with your answer'
                        : 'Leo encourages you to try again',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _answerResults[_currentIndex] ? 'Yes!' : 'Almost!',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _answerResults[_currentIndex]
                          ? AppColors.matcha
                          : AppColors.persimmon,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── REVERSE QUIZ PHASE ────────────────────────────────────────────
  // For intermediate+: show English meaning, pick the Japanese word.
  Widget _buildReverseQuiz(Word word) {
    return ResponsiveContent(
      fillHeight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          // Show English as the prompt.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.matcha.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  word.english,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.matcha,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  word.category.label,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'What is the Japanese for this?',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < _options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AnswerOption(
                text: _options[i],
                selected: _selectedOption == i,
                correct: _answered && _options[i] == word.japanese,
                wrong:
                    _answered &&
                    _selectedOption == i &&
                    _options[i] != word.japanese,
                enabled: !_answered,
                onTap: () => _checkAnswer(i),
              ),
            ),
          const Spacer(),
          if (_answered && word.hasExample) ...[
            _ContextSentence(
              sentence: word.exampleSentence!,
              translation: word.exampleTranslation!,
              onTap: () => _speech.speakJapanese(word.exampleSentence!),
            ),
            const SizedBox(height: 8),
          ],
          if (_answered)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LeoSprite(
                    pose: _answerResults[_currentIndex]
                        ? LeoPose.smile
                        : LeoPose.meow,
                    size: 44,
                    semanticLabel: _answerResults[_currentIndex]
                        ? 'Leo is happy with your answer'
                        : 'Leo encourages you to try again',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _answerResults[_currentIndex] ? 'Yes!' : 'Almost!',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _answerResults[_currentIndex]
                          ? AppColors.matcha
                          : AppColors.persimmon,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── TYPED QUIZ PHASE ──────────────────────────────────────────────
  // For advanced+: show English meaning, type the Japanese romaji from
  // memory. Production recall, not recognition among options.
  Widget _buildTypedQuiz(Word word) {
    return ResponsiveContent(
      fillHeight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.matcha.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  word.english,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.matcha,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  word.category.label,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Type the romaji from memory',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _typedController,
            enabled: !_answered,
            autofocus: true,
            textAlign: TextAlign.center,
            textInputAction: TextInputAction.done,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: 'e.g. konnichiwa',
              filled: true,
              fillColor: _answered
                  ? (_typedWasCorrect
                        ? AppColors.matcha.withValues(alpha: .12)
                        : AppColors.persimmon.withValues(alpha: .1))
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onSubmitted: (_) => _checkTypedAnswer(),
          ),
          if (!_answered) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _checkTypedAnswer,
              child: const Text(
                'Check',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
          if (_answered) ...[
            const SizedBox(height: 16),
            Text(
              _typedWasCorrect ? 'Correct!' : 'The answer: ${word.romaji}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _typedWasCorrect
                    ? AppColors.matcha
                    : AppColors.persimmon,
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: GestureDetector(
                onTap: () => _speech.speakJapanese(word.japanese),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      word.japanese,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.volume_up_rounded,
                      color: AppColors.persimmon,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const Spacer(),
          if (_answered && word.hasExample) ...[
            _ContextSentence(
              sentence: word.exampleSentence!,
              translation: word.exampleTranslation!,
              onTap: () => _speech.speakJapanese(word.exampleSentence!),
            ),
            const SizedBox(height: 8),
          ],
          if (_answered)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LeoSprite(
                    pose: _typedWasCorrect ? LeoPose.smile : LeoPose.meow,
                    size: 44,
                    semanticLabel: _typedWasCorrect
                        ? 'Leo is happy with your answer'
                        : 'Leo encourages you to try again',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _typedWasCorrect ? 'Yes!' : 'Almost!',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _typedWasCorrect
                          ? AppColors.matcha
                          : AppColors.persimmon,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── RESULTS ────────────────────────────────────────────────────────
  Widget _buildResults() {
    // After a retry `_words` only holds the retried subset; show the whole
    // lesson's totals so the result line and XP match what `_finish` awards.
    final displayTotal = _isRetry ? _lessonWords.length : _words.length;
    final displayCorrect = _isRetry
        ? _masteredEarlier.length + _correctCount
        : _correctCount;
    final percentage = displayTotal == 0
        ? 0
        : ((displayCorrect / displayTotal) * 100).round();
    // Standard lessons need 3 of 5. A shorter lesson — the review deck can
    // hand this view as few as one due word — must still be passable on a
    // perfect score rather than requiring more correct answers than exist.
    final passed = _isRetry || _correctCount >= math.min(3, _words.length);
    final missedCount = _missedCount;
    // Mirror what `_finish` will award, including a streak bonus unlocked by
    // today's lesson, so the results line and the XP added on the dashboard
    // always agree.
    final predictedStreak = consecutiveDayStreak({
      ...ref.read(wordProgressProvider).wordActivityDates,
      dateKey(DateTime.now()),
    });
    final xpPreview = _lessonXp(
      correct: displayCorrect,
      total: displayTotal,
      streak: predictedStreak,
    );
    final xpParts = <String>['$displayCorrect × 10 XP'];
    if (displayTotal > 0 && displayCorrect == displayTotal) {
      xpParts.add('15 perfect');
    }
    if (predictedStreak >= 3) {
      xpParts.add('${predictedStreak * 2} streak bonus');
    }
    final xpLine = '${xpParts.join(' + ')} = $xpPreview XP';
    return Scaffold(
      body: SafeArea(
        child: ResponsiveContent(
          fillHeight: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: LeoSprite(
                  pose: passed
                      ? (percentage >= 80 ? LeoPose.celebrate : LeoPose.smile)
                      : LeoPose.meow,
                  size: 160,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                passed
                    ? (percentage >= 80
                          ? 'Brilliant!'
                          : percentage >= 50
                          ? 'Good work!'
                          : 'Well done!')
                    : 'Keep going!',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (!passed) ...[
                const SizedBox(height: 8),
                Text(
                  'Let\'s try the tricky ones again!',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  '$displayCorrect of $displayTotal correct',
                  style: const TextStyle(fontSize: 15, color: AppColors.muted),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                const SizedBox(height: 8),
                Text(
                  '$displayCorrect of $displayTotal correct',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  xpLine,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.persimmon,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (percentage == 100) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Perfect lesson!',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
              const Spacer(),
              if (!passed) ...[
                FilledButton(
                  onPressed: _retryFailed,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: const Text(
                    'Try again',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
              ] else ...[
                if (missedCount > 0) ...[
                  OutlinedButton.icon(
                    onPressed: _retryFailed,
                    icon: const Icon(Icons.replay_rounded),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    label: Text(
                      missedCount == 1
                          ? 'Retry 1 missed word'
                          : 'Retry $missedCount missed words',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                FilledButton(
                  onPressed: _finish,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

enum _LessonPhase { intro, introduce, quiz }

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.text,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.enabled,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final bool correct;
  final bool wrong;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;
    if (correct) {
      bgColor = AppColors.matcha.withValues(alpha: .15);
      borderColor = AppColors.matcha;
    } else if (wrong) {
      bgColor = AppColors.persimmon.withValues(alpha: .1);
      borderColor = AppColors.persimmon;
    } else if (selected) {
      bgColor = AppColors.sakura.withValues(alpha: .2);
      borderColor = AppColors.sakura;
    } else {
      bgColor = Colors.white;
      borderColor = AppColors.charcoal.withValues(alpha: .12);
    }
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: correct || wrong
                      ? FontWeight.w800
                      : FontWeight.w600,
                ),
              ),
            ),
            if (correct)
              const Icon(Icons.check_circle_rounded, color: AppColors.matcha),
            if (wrong)
              const Icon(Icons.cancel_rounded, color: AppColors.persimmon),
          ],
        ),
      ),
    );
  }
}

/// Lesson XP: 10 per correct answer, 15 for a perfect lesson, and a small
/// streak bonus from a three-day streak onward.
int _lessonXp({required int correct, required int total, required int streak}) {
  var xp = correct * 10;
  if (total > 0 && correct == total) xp += 15;
  if (streak >= 3) xp += streak * 2;
  return xp;
}

class LessonResult {
  const LessonResult({
    required this.totalWords,
    required this.correctCount,
    required this.xpEarned,
  });

  final int totalWords;
  final int correctCount;
  final int xpEarned;
}

class _TutorialBubble extends StatelessWidget {
  const _TutorialBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7E8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.persimmon.withValues(alpha: .2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.pets_rounded,
              size: 18,
              color: AppColors.persimmon,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.charcoal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows a Japanese example sentence in context with its translation.
/// Inspired by JPDB and Migaku's context-first learning approach.
class _ContextSentence extends StatelessWidget {
  const _ContextSentence({
    required this.sentence,
    required this.translation,
    this.onTap,
  });

  final String sentence;
  final String translation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F4FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD0DBF0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    size: 16,
                    color: Color(0xFF5B7AB5),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'In context',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF5B7AB5).withValues(alpha: .8),
                    ),
                  ),
                  if (onTap != null) ...[
                    const Spacer(),
                    const Icon(
                      Icons.volume_up_rounded,
                      size: 16,
                      color: Color(0xFF5B7AB5),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                sentence,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.charcoal,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                translation,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.muted.withValues(alpha: .85),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gives the big speaker circle a small press bounce so taps feel responsive.
class _SoundTap extends StatefulWidget {
  const _SoundTap({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_SoundTap> createState() => _SoundTapState();
}

class _SoundTapState extends State<_SoundTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    lowerBound: 0.88,
    upperBound: 1.0,
    value: 1.0,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0.88);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _handleTap,
    child: ScaleTransition(scale: _controller, child: widget.child),
  );
}
