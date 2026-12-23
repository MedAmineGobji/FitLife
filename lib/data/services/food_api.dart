import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/food.dart';

enum FoodFailure { offline, timeout, busy, unavailable }

class FoodApiException implements Exception {
  const FoodApiException(this.failure, [this.cause]);

  final FoodFailure failure;
  final Object? cause;

  @override
  String toString() => 'FoodApiException(${failure.name}): $cause';
}

/// Client REST d'Open Food Facts, sans clé.
///
/// Conditions du service : s'identifier, citer la source (licence ODbL) et
/// rester sous 10 recherches par minute. La recherche part donc à la
/// validation, jamais à chaque lettre.
class FoodApi {
  FoodApi([Dio? dio]) : _dio = dio ?? Dio(options);

  static final options = BaseOptions(
    baseUrl: 'https://search.openfoodfacts.org',
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 12),
    headers: {
      'Accept': 'application/json',
      // Un navigateur interdit de changer cet en-tête. Le service demande
      // aussi une adresse de contact : ajoutez la vôtre ici.
      if (!kIsWeb) 'User-Agent': 'FitLife/1.0 (com.fitlife.fitlife)',
    },
  );

  final Dio _dio;

  /// Échoue avec une [FoodApiException].
  Future<List<Food>> search(String query, List<String> languages) async {
    try {
      final response = await _dio.get<Object?>(
        '/search',
        queryParameters: {
          'q': query,
          'langs': languages.join(','),
          'page_size': 30,
          'fields': [
            'code',
            'product_name',
            for (final language in languages) 'product_name_$language',
            'brands',
            'nutriments',
          ].join(','),
        },
      );
      final data = response.data;
      final hits = data is Map ? data['hits'] : null;
      if (hits is! List) {
        throw FoodApiException(
          FoodFailure.unavailable,
          'Réponse inattendue : ${data.runtimeType}',
        );
      }
      final seen = <String>{};
      return [
        for (final hit in hits)
          if (Food.fromOpenFoodFacts(hit, languages) case final food?)
            if (seen.add(food.id)) food,
      ];
    } on DioException catch (error) {
      throw FoodApiException(_failureOf(error), error.message ?? error.type);
    }
  }

  static FoodFailure _failureOf(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => FoodFailure.timeout,
    DioExceptionType.connectionError => FoodFailure.offline,
    DioExceptionType.badResponse => switch (error.response?.statusCode) {
      429 || 503 => FoodFailure.busy,
      _ => FoodFailure.unavailable,
    },
    _ => FoodFailure.unavailable,
  };
}
