import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/grammar_repository.dart';
import 'package:linguatomo/models/grammar_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads the complete attributed N5 to N1 grammar corpus', () async {
    final catalogue = await const GrammarRepository().load();

    expect(catalogue.points, hasLength(828));
    expect(catalogue.countFor('N5'), 136);
    expect(catalogue.countFor('N4'), 124);
    expect(catalogue.countFor('N3'), 132);
    expect(catalogue.countFor('N2'), 191);
    expect(catalogue.countFor('N1'), 245);
    expect(
      catalogue.points.every((point) => point.examples.isNotEmpty),
      isTrue,
    );
  });

  test('grammar titles are unique inside each JLPT level', () async {
    final catalogue = await const GrammarRepository().load();

    for (final level in GrammarRepository.levels) {
      final titles = catalogue.points
          .where((point) => point.level == level)
          .map((point) => point.title.replaceAll(RegExp(r'\s+'), ''))
          .toList();
      expect(
        titles.toSet(),
        hasLength(titles.length),
        reason: 'duplicate lesson titles in $level',
      );
    }
  });

  test('grammar example sentences are unique across the corpus', () async {
    final catalogue = await const GrammarRepository().load();

    final seen = <String, GrammarPoint>{};
    for (final point in catalogue.points) {
      for (final example in point.examples) {
        final key = example.japanese.replaceAll(RegExp(r'\s+'), '');
        final previous = seen[key];
        expect(
          previous,
          isNull,
          reason:
              'example "${example.japanese}" appears in both '
              '${previous?.id} and ${point.id}',
        );
        seen[key] = point;
      }
    }
  });

  test(
    'formation tables never use nonstandard na-adjective or noun endings',
    () async {
      final catalogue = await const GrammarRepository().load();

      // These endings were present in the imported Hanabira corpus. Keep them
      // out so errors such as "な-Adjective + だように" cannot return.
      const banned = [
        'だように',
        'だおかげで',
        'だかわりに',
        'だかなあ',
        'だかもしれない',
        'だらしい',
        'だわけではない',
        'だわりには',
        'だに決まっている',
        'だとおり',
        'だからには',
        'だ ばかり',
        'だばかり',
        'だにしても',
        'だといったらない',
      ];

      for (final point in catalogue.points) {
        final text = [
          point.formation,
          ...point.examples.map((example) => example.japanese),
        ].join(' ');
        for (final pattern in banned) {
          expect(
            text.contains(pattern),
            isFalse,
            reason: '${point.id} (${point.title}) contains "$pattern"',
          );
        }
      }
    },
  );

  test(
    'search matches explain why a lesson matched and level counts help',
    () async {
      final catalogue = await const GrammarRepository().load();
      final n4Matches = catalogue.points
          .where(
            (point) => point.level == 'N4' && point.searchText.contains('ように'),
          )
          .toList();
      final n5Matches = catalogue.points
          .where(
            (point) => point.level == 'N5' && point.searchText.contains('ように'),
          )
          .toList();

      expect(n4Matches, hasLength(8));
      expect(n5Matches, isNotEmpty);
      for (final point in [...n5Matches, ...n4Matches]) {
        final visible =
            point.title.toLowerCase().contains('ように') ||
            point.summary.toLowerCase().contains('ように');
        if (!visible) {
          expect(
            point.matchSnippet('ように'),
            isNotNull,
            reason: '${point.title} matched only hidden text without a snippet',
          );
        }
      }
    },
  );

  test('the three N3 ように lessons are labelled and formed correctly', () async {
    final catalogue = await const GrammarRepository().load();
    final youni = catalogue.points
        .where((point) => point.level == 'N3' && point.title.contains('ように'))
        .where((point) => point.title.startsWith('～ように '))
        .toList();

    expect(youni.map((point) => point.title), [
      '～ように (so that / in order to) (〜you ni)',
      '～ように (like / as) (〜you ni)',
      '～ように (in a way that) (〜you ni)',
    ]);
    expect(youni[0].formation, contains('な-Adjective + に + なる + ように'));
    expect(youni[1].formation, contains('な-Adjective + な + ように'));
    expect(youni[2].formation, contains('な-Adjective + な + ように'));
    expect(youni.every((point) => point.formation.contains('だように')), isFalse);
    expect(
      youni.every((point) => point.formation.contains('な-Adjective + に,')),
      isFalse,
    );
  });
}
