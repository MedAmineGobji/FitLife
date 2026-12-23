import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/utils/search_text.dart';
import '../models/food.dart';
import '../services/food_api.dart';

/// [failure] est renseigné quand l'API n'a pas répondu et que les aliments
/// viennent de la liste embarquée.
class FoodSearchResult {
  const FoodSearchResult(this.foods, {this.failure});

  final List<Food> foods;
  final FoodFailure? failure;
}

class FoodRepository {
  FoodRepository({FoodApi? api, AssetBundle? bundle})
    : _api = api ?? FoodApi(),
      _bundle = bundle ?? rootBundle;

  static const minimumLength = 2;

  final FoodApi _api;
  final AssetBundle _bundle;
  final _cache = <String, List<Food>>{};

  /// Aliments courants embarqués, dans la langue demandée.
  Future<List<Food>> common(String language) async {
    final source = await _bundle.loadString('assets/seed/foods.json');
    return [
      for (final item in (jsonDecode(source) as List).cast<Map>())
        Food(
          id: item['id'] as String,
          name: (item[language] ?? item['en']) as String,
          kcalPer100g: (item['kcalPer100g'] as num).toDouble(),
        ),
    ];
  }

  /// Interroge l'API, puis la liste embarquée en cas d'échec. Échoue avec une
  /// [FoodApiException] seulement si aucune des deux ne donne de résultat.
  Future<FoodSearchResult> search(String input, String language) async {
    // Retire la ponctuation, qui a un sens particulier pour le moteur.
    final query = input
        .replaceAll(RegExp(r"[^\p{L}\p{M}\p{N}\s']", unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (query.length < minimumLength) return const FoodSearchResult([]);
    final languages = {language, 'fr', 'en'}.toList();
    final key = '$language/${searchKey(query)}';
    if (_cache[key] case final foods?) return FoodSearchResult(foods);
    try {
      final foods = await _api.search(query, languages);
      _cache[key] = foods;
      return FoodSearchResult(foods);
    } on FoodApiException catch (error) {
      debugPrint('$error');
      final words = searchKey(query).split(' ');
      final local = [
        for (final food in await common(language))
          if (words.every(searchKey(food.name).contains)) food,
      ];
      if (local.isEmpty) rethrow;
      return FoodSearchResult(local, failure: error.failure);
    }
  }
}
