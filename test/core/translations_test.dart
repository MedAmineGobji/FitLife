import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('les trois langues ont les mêmes clés, sans texte vide', () {
    Map<String, String> read(String code) {
      final map =
          jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map;
      return {
        for (final entry in map.entries)
          if (!(entry.key as String).startsWith('@'))
            entry.key as String: entry.value as String,
      };
    }

    final fr = read('fr');
    for (final code in ['en', 'ar']) {
      final other = read(code);
      expect(other.keys.toSet(), fr.keys.toSet(), reason: code);
      expect(other.values.where((text) => text.trim().isEmpty), isEmpty);
    }
  });
}
