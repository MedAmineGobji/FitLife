/// Aliment proposé par la recherche, avec son énergie pour 100 g.
class Food {
  const Food({
    required this.id,
    required this.name,
    required this.kcalPer100g,
    this.brand,
  });

  final String id;
  final String name;
  final String? brand;
  final double kcalPer100g;

  int caloriesFor(double grams) => (kcalPer100g * grams / 100).round();

  /// Produit Open Food Facts, ou `null` s'il est inutilisable.
  ///
  /// La base est collaborative : un champ peut manquer, ou arriver en texte
  /// au lieu d'un nombre, ou en liste au lieu d'un texte.
  static Food? fromOpenFoodFacts(Object? json, List<String> languages) {
    if (json is! Map) return null;
    String? name;
    for (final language in languages) {
      name ??= _text(json['product_name_$language'], languages);
    }
    name ??= _text(json['product_name'], languages);
    final nutriments = json['nutriments'];
    if (name == null || nutriments is! Map) return null;
    final kilojoules = _number(nutriments['energy_100g']);
    final kcal =
        _number(nutriments['energy-kcal_100g']) ??
        (kilojoules == null ? null : kilojoules / 4.184);
    // Aucun aliment ne dépasse 900 kcal pour 100 g (graisse pure).
    if (kcal == null || kcal <= 0 || kcal > 900) return null;
    return Food(
      id: '${json['code'] ?? name}',
      name: name,
      brand: _brand(_text(json['brands'], languages)),
      kcalPer100g: kcal,
    );
  }

  /// Le service renvoie parfois un identifiant (`xx:carrefour-bio`) à la place
  /// du nom de la marque.
  static String? _brand(String? value) {
    var brand = value?.split(',').first.trim() ?? '';
    final prefix = RegExp('^[a-z]{2}:').firstMatch(brand);
    if (prefix != null) {
      brand = brand.substring(prefix.end).replaceAll('-', ' ').trim();
    }
    if (brand.isEmpty) return null;
    return brand[0].toUpperCase() + brand.substring(1);
  }

  static double? _number(Object? value) => switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };

  static String? _text(Object? value, List<String> languages) {
    switch (value) {
      case final String text:
        final trimmed = text.trim();
        return trimmed.isEmpty ? null : trimmed;
      case final List<Object?> list:
        return list.isEmpty ? null : _text(list.first, languages);
      case final Map<Object?, Object?> map:
        for (final key in [...languages, 'main']) {
          if (_text(map[key], languages) case final text?) return text;
        }
        return null;
      default:
        return null;
    }
  }
}
