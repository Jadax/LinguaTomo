import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/character_data.dart';
import '../models/character_entry.dart';
import '../providers/app_state.dart';
import '../providers/exam_path_state.dart';
import '../providers/kanji_garden_state.dart';
import '../services/sound_service.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../views/kana_quiz_view.dart';
import '../views/writing_canvas_view.dart';
import '../widgets/leo_sprite.dart';

bool _isKanjiSet(CharacterSet set) => switch (set) {
  CharacterSet.kanjiN5 || CharacterSet.kanjiN4 || CharacterSet.kanjiN3 => true,
  CharacterSet.hiragana || CharacterSet.katakana => false,
};

@immutable
class GridFilterState {
  const GridFilterState({this.set = CharacterSet.hiragana, this.query = ''});

  final CharacterSet set;
  final String query;

  GridFilterState copyWith({CharacterSet? set, String? query}) =>
      GridFilterState(set: set ?? this.set, query: query ?? this.query);
}

class GridFilterNotifier extends Notifier<GridFilterState> {
  @override
  GridFilterState build() => const GridFilterState();

  void selectSet(CharacterSet value) => state = state.copyWith(set: value);
  void search(String value) =>
      state = state.copyWith(query: value.trim().toLowerCase());
}

final gridFilterProvider =
    NotifierProvider<GridFilterNotifier, GridFilterState>(
      GridFilterNotifier.new,
    );

class KanaGridView extends ConsumerStatefulWidget {
  const KanaGridView({super.key});

  @override
  ConsumerState<KanaGridView> createState() => _KanaGridViewState();
}

class _KanaGridViewState extends ConsumerState<KanaGridView> {
  final SpeechService _speech = SpeechService();
  String? _playing;

  @override
  void dispose() {
    _speech.dispose();
    super.dispose();
  }

  Future<void> _play(CharacterEntry entry) async {
    setState(() => _playing = entry.symbol);
    try {
      await _speech.speakJapanese(entry.symbol);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Audio is unavailable just now. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _playing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(gridFilterProvider);
    final entries = characterLibrary[filter.set]!.where((entry) {
      return '${entry.symbol} ${entry.reading} ${entry.meaning}'
          .toLowerCase()
          .contains(filter.query);
    }).toList();
    final kanjiDue = ref.watch(kanjiGardenProvider).dueCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Kana and kanji studio')),
      body: SafeArea(
        child: ResponsiveContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Meet the characters',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              const Text(
                'Learn the basic syllabaries, then connect kanji to useful words.',
              ),
              if (kanjiDue > 0) ...[
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  color: AppColors.bambooMist,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.eco_rounded, color: AppColors.matcha),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '$kanjiDue kanji ready in the Memory Garden',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SegmentedButton<CharacterSet>(
                segments: const [
                  ButtonSegment(
                    value: CharacterSet.hiragana,
                    label: Text('Hiragana'),
                  ),
                  ButtonSegment(
                    value: CharacterSet.katakana,
                    label: Text('Katakana'),
                  ),
                  ButtonSegment(
                    value: CharacterSet.kanjiN5,
                    label: Text('N5 Kanji'),
                  ),
                  ButtonSegment(
                    value: CharacterSet.kanjiN4,
                    label: Text('N4 Core'),
                  ),
                  ButtonSegment(
                    value: CharacterSet.kanjiN3,
                    label: Text('N3 Core'),
                  ),
                ],
                selected: {filter.set},
                showSelectedIcon: false,
                onSelectionChanged: (value) => ref
                    .read(gridFilterProvider.notifier)
                    .selectSet(value.first),
              ),
              if (filter.set == CharacterSet.kanjiN4 ||
                  filter.set == CharacterSet.kanjiN3) ...[
                const SizedBox(height: 6),
                Text(
                  'A curated set of the most useful ${filter.set == CharacterSet.kanjiN4 ? 'N4' : 'N3'} kanji, not the complete official list.',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
              if (filter.set == CharacterSet.hiragana ||
                  filter.set == CharacterSet.katakana) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    final set = filter.set;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => KanaQuizView(
                          set: set,
                          onCompleted: (correct, total) async {
                            final newlyPassed = await ref
                                .read(examPathProvider.notifier)
                                .recordKanaResult(set, correct, total);
                            if (newlyPassed) {
                              await ref
                                  .read(progressProvider.notifier)
                                  .addXp(10);
                            }
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.quiz_rounded),
                  label: Text(
                    'Quiz me on ${filter.set == CharacterSet.hiragana ? 'Hiragana' : 'Katakana'}',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                onChanged: ref.read(gridFilterProvider.notifier).search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search a character, reading or meaning',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${entries.length} characters',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (entries.isEmpty)
                const _EmptyResults()
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 520
                        ? 5
                        : constraints.maxWidth >= 380
                        ? 4
                        : 3;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: entries.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: .86,
                      ),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return _CharacterCard(
                          entry: entry,
                          playing: _playing == entry.symbol,
                          onAudio: () => _play(entry),
                          onOpen: () => _showDetails(
                            entry,
                            isKanji: _isKanjiSet(filter.set),
                          ),
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(CharacterEntry entry, {required bool isKanji}) {
    SoundService().playOpen();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (_) => _CharacterDetails(
        entry: entry,
        isKanji: isKanji,
        onAudio: () => _play(entry),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.entry,
    required this.playing,
    required this.onAudio,
    required this.onOpen,
  });
  final CharacterEntry entry;
  final bool playing;
  final VoidCallback onAudio;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: FittedBox(
                child: Text(
                  entry.symbol,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            Text(
              entry.reading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            if (entry.meaning != entry.reading)
              Text(
                entry.meaning,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            SizedBox(
              height: 34,
              child: IconButton(
                tooltip: 'Play ${entry.reading}',
                visualDensity: VisualDensity.compact,
                onPressed: playing ? null : onAudio,
                icon: playing
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.volume_up_rounded,
                        size: 20,
                        color: AppColors.teal,
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CharacterDetails extends ConsumerWidget {
  const _CharacterDetails({
    required this.entry,
    required this.isKanji,
    required this.onAudio,
  });
  final CharacterEntry entry;
  final bool isKanji;
  final VoidCallback onAudio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garden = isKanji ? ref.watch(kanjiGardenProvider) : null;
    final planted = garden?.isPlanted(entry.symbol) ?? false;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  entry.symbol,
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.reading,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        entry.meaning,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton.filled(
                  onPressed: onAudio,
                  icon: const Icon(Icons.volume_up_rounded),
                  tooltip: 'Play pronunciation',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Writing practice',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: SizedBox(
                height: 210,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _StrokeOrderGuide(symbol: entry.symbol),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: AppColors.teal.withValues(alpha: .08),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Pitch accent belongs to whole words and can vary by word and region. LinguaTomo teaches it with verified word audio, never as an invented property of an isolated character.',
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        WritingCanvasView(initialCharacter: entry.symbol),
                  ),
                );
              },
              icon: const Icon(Icons.draw_rounded),
              label: const Text('Practise writing'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            if (isKanji) ...[
              const SizedBox(height: 12),
              if (planted)
                const Chip(
                  avatar: Icon(Icons.eco_rounded, size: 18),
                  label: Text('In Memory Garden'),
                )
              else
                FilledButton.icon(
                  onPressed: () async {
                    await ref
                        .read(kanjiGardenProvider.notifier)
                        .plant(entry.symbol);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Planted. Leo will bring this kanji back before it fades.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.eco_rounded),
                  label: const Text('Plant in Memory Garden'),
                ),
            ],
            if (entry.examples.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Example words',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              for (final example in entry.examples)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.peach,
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: AppColors.coral,
                      size: 19,
                    ),
                  ),
                  title: Text(example),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const LeoSprite(
            pose: LeoPose.curious,
            size: 72,
            semanticLabel: 'Leo looks around, puzzled',
          ),
          const SizedBox(height: 8),
          Text(
            'Leo could not find that one.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Text('Try a character, romaji reading or English meaning.'),
        ],
      ),
    ),
  );
}

class _StrokeOrderGuide extends StatelessWidget {
  const _StrokeOrderGuide({required this.symbol});
  final String symbol;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Writing guide for $symbol',
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          symbol,
          style: const TextStyle(fontSize: 82, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        const Text(
          'Trace this shape in the writing studio. Leo will keep your practice calm and focused.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
