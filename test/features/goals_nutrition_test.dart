import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/models/goal.dart';
import 'package:fitlife/data/models/workout.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DataSource local;

  Future<void> open(WidgetTester tester, String route) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'preferredLanguage': 'fr'});
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final preferences = await SharedPreferences.getInstance();
    local = DataSource.local(preferences);
    await tester.pumpWidget(
      FitLifeApp(
        preferences: preferences,
        data: AppData(local: local),
        initialRoute: route,
      ),
    );
    await tester.pumpAndSettle();
  }

  Workout workout(DateTime start) => Workout(
    id: local.workouts.newId(),
    userId: 'local',
    title: 'Squats',
    category: ExerciseCategory.strength,
    startedAt: start,
    completedAt: start,
    durationSeconds: 1200,
    estimatedCalories: 90,
    status: WorkoutStatus.completed,
    exerciseResults: const [],
  );

  Future<List<Goal>> goals(WidgetTester tester) async =>
      (await tester.runAsync(() => local.goals.watch('local').first))!;

  testWidgets('objectif de séances : créé, avance seul, puis atteint', (
    tester,
  ) async {
    await open(tester, AppRoutes.goals);
    await tester.tap(find.text('Nouvel objectif'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Saisissez un nombre entier positif.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '2');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Faire 2 séances'), findsOneWidget);
    expect(find.text('0 / 2'), findsOneWidget);

    final later = DateTime.now().add(const Duration(seconds: 1));
    await local.workouts.save(workout(later));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    expect((await goals(tester)).single.currentValue, 1);

    await local.workouts.save(workout(later));
    await tester.pumpAndSettle();
    expect(find.text('Atteints'), findsOneWidget);
    expect((await goals(tester)).single.status, GoalStatus.completed);
  });

  testWidgets('objectif de poids : contrôles, mise à jour, suppression', (
    tester,
  ) async {
    await open(tester, AppRoutes.goalForm);
    await tester.tap(find.byType(DropdownButtonFormField<GoalType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Poids').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '75');
    await tester.enterText(find.byType(TextFormField).at(1), '75');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Le poids visé doit être différent.'), findsOneWidget);
  });

  testWidgets('poids : mise à jour puis suppression confirmée', (tester) async {
    await open(tester, AppRoutes.goals);
    await local.goals.save(
      Goal(
        id: 'g',
        userId: 'local',
        type: GoalType.weight,
        startValue: 75,
        targetValue: 70,
        currentValue: 75,
        deadline: DateTime(2020),
        status: GoalStatus.active,
        createdAt: DateTime.now(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('En retard'), findsOneWidget);
    await tester.tap(find.text('Mettre à jour mon poids'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '72,5');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('72,5 kg · départ 75 kg'), findsOneWidget);

    await tester.tap(find.byTooltip("Plus d'options"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(await goals(tester), hasLength(1));
    await tester.tap(find.byTooltip("Plus d'options"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun objectif'), findsOneWidget);
  });

  testWidgets('nutrition : ajout, total, autre jour, modification', (
    tester,
  ) async {
    await open(tester, AppRoutes.nutrition);
    await tester.tap(find.text('Ajouter un aliment'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text("L'aliment est requis."), findsOneWidget);
    expect(find.text('Entre 1 et 10 000 kcal.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Couscous');
    await tester.enterText(find.byType(TextFormField).at(1), '500');
    await tester.enterText(find.byType(TextFormField).at(2), '1,5');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Couscous'), findsOneWidget);
    expect(find.text('500 kcal · Quantité : 1,5'), findsOneWidget);
    expect(find.textContaining('25'), findsWidgets);

    await tester.tap(find.byTooltip('Jour précédent'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun repas ce jour-là'), findsOneWidget);
    await tester.tap(find.byTooltip('Jour suivant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Couscous'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '650');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('650 kcal'), findsOneWidget);
  });

  testWidgets('élément introuvable : message, sans plantage', (tester) async {
    await open(tester, AppRoutes.home);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    for (final (route, arguments) in [
      (AppRoutes.goalForm, const GoalFormArgs(goalId: 'x')),
      (AppRoutes.nutritionForm, const NutritionFormArgs(entryId: 'x')),
    ]) {
      navigator.pushNamed(route, arguments: arguments);
      await tester.pumpAndSettle();
      expect(find.textContaining('introuvable'), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('progression : bilan, graphique et barre touchée', (
    tester,
  ) async {
    await open(tester, AppRoutes.progress);
    final now = DateTime.now();
    await local.workouts.save(workout(now));
    await tester.pumpAndSettle();
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('20 min'), findsOneWidget);
    // Les barres partent toutes de la base, et la plus haute atteint l'axe.
    final empty = tester.getRect(find.byKey(const ValueKey('bar-0')));
    final today = tester.getRect(find.byKey(const ValueKey('bar-6')));
    expect(today.bottom, empty.bottom);
    expect(today.height, 150);

    await tester.tap(find.text('Calories (est.)'));
    await tester.pumpAndSettle();
    expect(find.text('90 kcal'), findsOneWidget);
    // Première barre, il y a six jours : aucune séance.
    await tester.tapAt(empty.bottomCenter - const Offset(0, 20));
    await tester.pumpAndSettle();
    expect(find.text('0 kcal'), findsOneWidget);
  });
}
