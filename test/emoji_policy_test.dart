import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The app uses Material icons for its visual language. Emoji glyphs render
/// differently on each Android skin and make the interface feel less finished,
/// so presentation code must not fall back to them.
void main() {
  test('presentation code contains no emoji glyphs', () {
    final emoji = RegExp(
      r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
      unicode: true,
    );
    final hits = <String>[];
    for (final dir in ['lib/views', 'lib/widgets']) {
      final root = Directory(dir);
      expect(root.existsSync(), isTrue, reason: 'Missing $dir');
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (emoji.hasMatch(lines[i])) {
            hits.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
    }
    expect(
      hits,
      isEmpty,
      reason:
          'Use Material icons instead of emoji in app UI:\n${hits.join('\n')}',
    );
  });
}
