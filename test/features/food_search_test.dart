import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/food.dart';
import 'package:fitlife/data/repositories/food_repository.dart';
import 'package:fitlife/data/services/food_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi extends FoodApi {
  FoodFailure? failure;
  List<Food> foods = const [];

  @override
  Future<List<Food>> search(String query, List<String> languages) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (failure case final failure?) throw FoodApiException(failure);
    return foods;
  }
}

void main() {
  testWidgets('chargement, vide, erreur, repli, puis choix d’un aliment', (
    tester,
  ) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'preferredLanguage': 'fr'});
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final preferences = await SharedPreferences.getInstance();
    final api = _FakeApi();
    await tester.pumpWidget(
      FitLifeApp(
        preferences: preferences,
        data: AppData(local: DataSource.local(preferences)),
        foods: FoodRepository(api: api),
        initialRoute: AppRoutes.nutritionForm,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rechercher un aliment'));
    await tester.pumpAndSettle();
    expect(find.text('Aliments courants, valeurs moyennes'), findsOneWidget);
    expect(find.text('Pomme'), findsOneWidget);

    Future<void> search(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
    }

    await search('a');
    expect(find.text('Saisissez au moins 2 lettres.'), findsOneWidget);

    await search('inconnu');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Aucun aliment trouvé'), findsOneWidget);

    api.failure = FoodFailure.timeout;
    await search('zzzz');
    await tester.pumpAndSettle();
    expect(
      find.text('Le service met trop de temps à répondre.'),
      findsOneWidget,
    );

    api.failure = FoodFailure.offline;
    await search('riz');
    await tester.pumpAndSettle();
    expect(find.textContaining('Voici nos aliments courants'), findsOneWidget);
    expect(find.text('Riz blanc cuit'), findsOneWidget);

    api
      ..failure = null
      ..foods = const [
        Food(id: '1', name: 'Yaourt grec', brand: 'Marque', kcalPer100g: 97),
      ];
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Open Food Facts'), findsOneWidget);
    expect(find.text('Marque · 97 kcal pour 100 g'), findsOneWidget);

    await tester.tap(find.text('Yaourt grec'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '150');
    await tester.pump();
    expect(find.text('146 kcal'), findsOneWidget);
    await tester.tap(find.text('Choisir'));
    await tester.pumpAndSettle();
    expect(find.text('Yaourt grec (150 g)'), findsOneWidget);
    expect(find.text('146'), findsOneWidget);
  });
}
