import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/character_data.dart';
import 'package:linguatomo/models/character_entry.dart';

void main() {
  test('basic syllabaries contain all 46 distinct characters', () {
    for (final set in [CharacterSet.hiragana, CharacterSet.katakana]) {
      final entries = characterLibrary[set]!;
      expect(entries, hasLength(46));
      expect(entries.map((entry) => entry.symbol).toSet(), hasLength(46));
      expect(entries.every((entry) => entry.reading.isNotEmpty), isTrue);
    }
  });

  test('isolated characters do not contain fabricated pitch data', () {
    for (final entries in characterLibrary.values) {
      for (final entry in entries) {
        expect(entry.toString().contains('pitchPattern'), isFalse);
      }
    }
  });

  test('N5 kanji set has unique symbols and complete fields', () {
    final entries = characterLibrary[CharacterSet.kanjiN5]!;
    // The set only had 12 kanji, a small fraction of the standard N5 list;
    // this pins the expanded content so it can never silently regress.
    expect(entries.length, greaterThanOrEqualTo(100));
    expect(entries.map((e) => e.symbol).toSet(), hasLength(entries.length));
    for (final entry in entries) {
      expect(entry.symbol, isNotEmpty);
      expect(entry.reading, isNotEmpty);
      expect(entry.meaning, isNotEmpty);
      expect(entry.examples, isNotEmpty);
    }
  });

  test('N4 kanji set has unique symbols and complete fields', () {
    final entries = characterLibrary[CharacterSet.kanjiN4]!;
    expect(entries.length, greaterThanOrEqualTo(50));
    expect(entries.map((e) => e.symbol).toSet(), hasLength(entries.length));
    for (final entry in entries) {
      expect(entry.symbol, isNotEmpty);
      expect(entry.reading, isNotEmpty);
      expect(entry.meaning, isNotEmpty);
      expect(entry.examples, isNotEmpty);
    }
  });

  test('no kanji symbol is taught at both N5 and N4', () {
    final n5 = characterLibrary[CharacterSet.kanjiN5]!.map((e) => e.symbol);
    final n4 = characterLibrary[CharacterSet.kanjiN4]!.map((e) => e.symbol);
    expect(n5.toSet().intersection(n4.toSet()), isEmpty);
  });
}
