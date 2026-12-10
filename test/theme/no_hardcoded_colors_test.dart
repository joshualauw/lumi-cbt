import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// AT-012: colors outside lib/theme/ must come from the theme so both
// brightnesses stay right.
final _forbidden = RegExp(
  r'Color\(0x|Colors\.(?!transparent\b)|Color\.fromARGB|Color\.fromRGBO',
);

void main() {
  test('no hard-coded colors outside lib/theme', () {
    final hits = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (path.startsWith('lib/theme/')) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        if (_forbidden.hasMatch(line)) {
          hits.add('$path:${i + 1}: ${line.trim()}');
        }
      }
    }
    expect(
      hits,
      isEmpty,
      reason:
          'Take colors from Theme.of(context).colorScheme. Fixed colors '
          'belong in lib/theme/.\n${hits.join('\n')}',
    );
  });
}
