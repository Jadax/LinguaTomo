import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/character_data.dart';
import '../models/character_entry.dart';
import '../services/haptics_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/leo_sprite.dart';

/// Hiragana and katakana were browse-only: a learner could look every
/// character up, but nothing ever tested whether they could actually recall
/// it. Recognition tables feel like progress without producing it — this is
/// the same "does looking at it count as learning it" gap the typed-recall
/// word quiz closed, applied to the alphabet itself. A quick multiple-choice
/// drill is enough here: the kana sets are small and closed, so what they
/// need is repeated retrieval practice, not a long-term FSRS schedule.
class KanaQuizView extends StatefulWidget {
  const KanaQuizView({required this.set, super.key, this.onCompleted});

  final CharacterSet set;

  /// Called once when the final question is answered, with the raw score.
  final void Function(int correct, int total)? onCompleted;

  @override
  State<KanaQuizView> createState() => _KanaQuizViewState();
}

class _KanaQuizViewState extends State<KanaQuizView> {
  static const _questionCount = 10;
  final _rng = math.Random();
  late final List<_KanaQuestion> _questions;
  var _index = 0;
  var _correct = 0;
  int? _selected;
  var _answered = false;

  @override
  void initState() {
    super.initState();
    final pool = [...characterLibrary[widget.set]!]..shuffle(_rng);
    final chosen = pool.take(_questionCount).toList();
    _questions = chosen.map((entry) {
      final distractors =
          (pool.where((other) => other.symbol != entry.symbol).toList()
                ..shuffle(_rng))
              .take(3)
              .map((other) => other.reading)
              .toList();
      return _KanaQuestion(
        entry: entry,
        options: [entry.reading, ...distractors]..shuffle(_rng),
      );
    }).toList();
  }

  void _select(int optionIndex) {
    if (_answered) return;
    final question = _questions[_index];
    final isCorrect = question.options[optionIndex] == question.entry.reading;
    setState(() {
      _answered = true;
      _selected = optionIndex;
      if (isCorrect) _correct++;
    });
    if (isCorrect) {
      SoundService().playCorrect();
      HapticsService.correct();
    } else {
      SoundService().playWrong();
      HapticsService.wrong();
    }
  }

  void _next() {
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _answered = false;
        _selected = null;
      });
    } else {
      widget.onCompleted?.call(_correct, _questions.length);
      setState(() => _index = _questions.length);
    }
  }

  String get _setLabel => switch (widget.set) {
    CharacterSet.hiragana => 'Hiragana',
    CharacterSet.katakana => 'Katakana',
    CharacterSet.kanjiN5 ||
    CharacterSet.kanjiN4 ||
    CharacterSet.kanjiN3 => 'Kanji',
  };

  @override
  Widget build(BuildContext context) {
    if (_index >= _questions.length) return _buildResults();
    final question = _questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('$_setLabel quiz · ${_index + 1}/${_questions.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: _index / _questions.length,
            minHeight: 4,
            backgroundColor: AppColors.bambooMist,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          fillHeight: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: AppColors.sakura.withValues(alpha: .25),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    question.entry.symbol,
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'What is the reading?',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _KanaOption(
                    text: question.options[i],
                    selected: _selected == i,
                    correct:
                        _answered &&
                        question.options[i] == question.entry.reading,
                    wrong:
                        _answered &&
                        _selected == i &&
                        question.options[i] != question.entry.reading,
                    enabled: !_answered,
                    onTap: () => _select(i),
                  ),
                ),
              const Spacer(),
              if (_answered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(
                      _index < _questions.length - 1 ? 'Next' : 'See results',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    final percentage = (_correct / _questions.length * 100).round();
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
                  pose: percentage >= 80
                      ? LeoPose.celebrate
                      : percentage >= 50
                      ? LeoPose.smile
                      : LeoPose.meow,
                  size: 150,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                percentage >= 80
                    ? 'Brilliant!'
                    : percentage >= 50
                    ? 'Good work!'
                    : 'Keep practising!',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '$_correct of ${_questions.length} correct',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: const Text(
                    'Done',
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
}

class _KanaQuestion {
  const _KanaQuestion({required this.entry, required this.options});
  final CharacterEntry entry;
  final List<String> options;
}

class _KanaOption extends StatelessWidget {
  const _KanaOption({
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
    final color = correct
        ? AppColors.matcha
        : wrong
        ? AppColors.persimmon
        : selected
        ? AppColors.teal
        : AppColors.muted.withValues(alpha: .3);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(14),
          color: (correct || wrong)
              ? color.withValues(alpha: .1)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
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
