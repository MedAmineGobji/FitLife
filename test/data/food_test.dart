import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fitlife/data/models/food.dart';
import 'package:fitlife/data/repositories/food_repository.dart';
import 'package:fitlife/data/services/food_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// Remplace le réseau : répond ou échoue comme le test le demande.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.respond);

  Future<ResponseBody> Function(RequestOptions request) respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, [int status = 200]) => ResponseBody.fromString(
  body is String ? body : jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAdapter adapter;
  FoodRepository repository(
    Future<ResponseBody> Function(RequestOptions request) respond,
  ) {
    adapter = FakeAdapter(respond);
    return FoodRepository(
      api: FoodApi(Dio(FoodApi.options)..httpClientAdapter = adapter),
    );
  }

  test('requête et lecture des formats rencontrés', () async {
    final foods = repository(
      (_) async => _json({
        'hits': [
          {
            'code': '1',
            'product_name': 'Yaourt',
            'brands': 'A, B',
            'nutriments': {'energy-kcal_100g': 61},
          },
          {
            'code': '2',
            'product_name': {'main': 'x', 'fr': 'Riz'},
            'brands': ['C'],
            'nutriments': {'energy-kcal_100g': '130.5'},
          },
          {
            'code': '3',
            'product_name': 'En kJ',
            'nutriments': {'energy_100g': 418.4},
          },
          {'code': '1', 'product_name': 'Doublon', 'nutriments': {}},
          {'code': '4', 'product_name': 'Sans énergie', 'nutriments': {}},
          {
            'code': '5',
            'product_name': 'Aberrant',
            'nutriments': {'energy-kcal_100g': 5000},
          },
          {'code': '6', 'product_name': ' ', 'nutriments': null},
          'illisible',
        ],
      }),
    );
    final result = await foods.search('  yaourt: "bio" -x ', 'fr');
    expect(result.failure, isNull);
    expect(
      [for (final food in result.foods) (food.name, food.kcalPer100g.round())],
      [('Yaourt', 61), ('Riz', 131), ('En kJ', 100)],
    );
    expect(result.foods[0].brand, 'A');
    expect(result.foods[1].brand, 'C');
    final request = adapter.requests.single;
    expect(request.uri.host, 'search.openfoodfacts.org');
    expect(request.queryParameters['q'], 'yaourt bio x');
    expect(request.headers['User-Agent'], contains('FitLife'));
  });

  test('marques lisibles', () {
    String? brand(Object? value) => Food.fromOpenFoodFacts(
      {
        'product_name': 'Yaourt',
        'brands': value,
        'nutriments': {'energy-kcal_100g': 60},
      },
      ['fr'],
    )!.brand;
    expect(brand(['xx:carrefour-bio']), 'Carrefour bio');
    expect(brand('xx:Maison Bordier'), 'Maison Bordier');
    expect(brand('Coca-Cola, Autre'), 'Coca-Cola');
    expect(brand('xx:'), isNull);
    expect(brand(null), isNull);
  });

  test('même recherche : une seule requête', () async {
    final foods = repository((_) async => _json({'hits': []}));
    await foods.search('pomme', 'fr');
    expect((await foods.search('POMME ', 'fr')).foods, isEmpty);
    expect(adapter.requests, hasLength(1));
  });

  test('trop court : aucune requête', () async {
    final foods = repository((_) async => _json({'hits': []}));
    expect((await foods.search(' a! ', 'fr')).foods, isEmpty);
    expect(adapter.requests, isEmpty);
  });

  test('en panne : aliments embarqués, avec la cause', () async {
    Never fail(RequestOptions request, DioExceptionType type) =>
        throw DioException(requestOptions: request, type: type);
    final cases = <FoodFailure, Future<ResponseBody> Function(RequestOptions)>{
      FoodFailure.offline: (request) async =>
          fail(request, DioExceptionType.connectionError),
      FoodFailure.timeout: (request) async =>
          fail(request, DioExceptionType.receiveTimeout),
      FoodFailure.busy: (_) async => _json({}, 429),
      FoodFailure.unavailable: (_) async => _json({}, 500),
    };
    for (final MapEntry(key: failure, value: respond) in cases.entries) {
      final result = await repository(respond).search('oeuf', 'fr');
      expect(result.failure, failure);
      expect(result.foods.single.name, 'Œuf dur');
      await expectLater(
        repository(respond).search('zzzz', 'fr'),
        throwsA(
          isA<FoodApiException>().having((e) => e.failure, 'cause', failure),
        ),
      );
    }
  });

  test('réponse inattendue : erreur comprise, sans plantage', () async {
    for (final body in ['[]', '"texte"', '{"hits": null}', '{oups']) {
      final foods = repository((_) async => _json(body));
      await expectLater(
        foods.search('zzzz', 'fr'),
        throwsA(isA<FoodApiException>()),
        reason: body,
      );
    }
  });

  test('aliments embarqués complets dans les trois langues', () {
    final items =
        jsonDecode(File('assets/seed/foods.json').readAsStringSync()) as List;
    for (final item in items.cast<Map>()) {
      for (final language in ['fr', 'en', 'ar']) {
        expect(item[language], isNotEmpty, reason: '${item['id']}');
      }
      expect(item['kcalPer100g'], inInclusiveRange(1, 900));
    }
  });

  test('calories selon la quantité', () {
    const food = Food(id: '1', name: 'Riz', kcalPer100g: 130);
    expect(food.caloriesFor(150), 195);
  });
}
