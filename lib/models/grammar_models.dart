import 'package:flutter/foundation.dart';

@immutable
class GrammarExample {
  const GrammarExample({
    required this.japanese,
    required this.romaji,
    required this.english,
  });

  final String japanese;
  final String romaji;
  final String english;
}

@immutable
class GrammarPoint {
  const GrammarPoint({
    required this.id,
    required this.level,
    required this.order,
    required this.title,
    required this.summary,
    required this.explanation,
    required this.formation,
    required this.examples,
  });

  final String id;
  final String level;
  final int order;
  final String title;
  final String summary;
  final String explanation;
  final String formation;
  final List<GrammarExample> examples;

  String get searchText => [
    title,
    summary,
    explanation,
    formation,
    ...examples.expand((item) => [item.japanese, item.romaji, item.english]),
  ].join(' ').toLowerCase();

  /// When a search match lives outside the title and summary shown on the
  /// atlas row, returns the line that explains the match so a result never
  /// looks unrelated to the query.
  String? matchSnippet(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return null;
    bool has(String value) => value.toLowerCase().contains(needle);
    if (has(title) || has(summary)) return null;
    if (has(explanation)) return explanation;
    if (has(formation)) return formation;
    for (final example in examples) {
      if (has(example.japanese) ||
          has(example.romaji) ||
          has(example.english)) {
        return '${example.japanese}: ${example.english}';
      }
    }
    return null;
  }
}

@immutable
class GrammarCatalogue {
  const GrammarCatalogue(this.points);

  final List<GrammarPoint> points;

  int countFor(String level) =>
      points.where((point) => point.level == level).length;
}
