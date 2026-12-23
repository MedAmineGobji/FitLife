import 'package:fitlife/core/utils/search_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la recherche ignore accents, majuscules et voyelles arabes', () {
    expect(searchKey('  Étirement des Épaules '), 'etirement des epaules');
    expect(searchKey('E\u0301tirement'), 'etirement');
    expect(searchKey('وضعيّة'), searchKey('وضعيه'));
    expect(searchKey('الأمامي'), searchKey('الامامي'));
  });
}
