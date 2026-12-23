import 'package:clock/clock.dart';
import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/models/workout.dart';
import 'package:fitlife/data/repositories/data_exception.dart';
import 'package:fitlife/data/repositories/exercise_repository.dart';
import 'package:fitlife/data/repositories/user_record_repository.dart';
import 'package:fitlife/features/workouts/screens/active_workout_screen.dart';
import 'package:fitlife/features/workouts/screens/workout_summary_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Exercises implements ExerciseRepository {
  @override
  Future<List<Exercise>> fetchAll() async => const [
    Exercise(
      id: 'squats',
      nameKey: 'exerciseSquats',
      descriptionKey: 'exerciseSquatsDesc',
      category: ExerciseCategory.strength,
      muscleGroups: [MuscleGroup.quads],
      difficulty: Difficulty.beginner,
      durationMinutes: 5,
      defaultSets: 2,
      defaultReps: 15,
    ),
  ];
}

/// Stockage local dont l'écriture peut échouer.
class _Unreliable implements UserRecordRepository<Workout> {
  _Unreliable(this._inner);

  final UserRecordRepository<Workout> _inner;
  bool failing = false;

  @override
  Future<SaveResult> save(Workout record) => failing
      ? Future.error(const DataException(DataFailure.unknown, 'test'))
      : _inner.save(record);

  @override
  String newId() => _inner.newId();
  @override
  Stream<List<Workout>> watch(String userId, {DateTime? from, DateTime? to}) =>
      _inner.watch(userId, from: from, to: to);
  @override
  Future<Workout?> find(String id) => _inner.find(id);
  @override
  Future<SaveResult> delete(String id) => _inner.delete(id);
}

void main() {
  late _Unreliable workouts;

  Future<void> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'preferredLanguage': 'fr'});
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final preferences = await SharedPreferences.getInstance();
    final local = DataSource.local(preferences, exercises: _Exercises());
    workouts = _Unreliable(local.workouts);
    await tester.pumpWidget(
      FitLifeApp(
        preferences: preferences,
        data: AppData(
          local: DataSource(
            users: local.users,
            exercises: local.exercises,
            workouts: workouts,
            goals: local.goals,
            nutrition: local.nutrition,
            notifications: local.notifications,
            deviceTokens: local.deviceTokens,
          ),
        ),
        initialRoute: AppRoutes.home,
      ),
    );
    await tester.pumpAndSettle();
  }

  // Hors de l'horloge simulée, où ce flux ne rendrait jamais la main.
  Future<List<Workout>> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => workouts.watch('local').first))!;

  Future<void> step(WidgetTester tester, [int seconds = 1]) async {
    for (var i = 0; i < seconds * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> start(WidgetTester tester) async {
    await tester.tap(find.text("Voir l'exercice"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Démarrer l'exercice"));
    await step(tester);
    expect(find.byType(ActiveWorkoutScreen), findsOneWidget);
  }

  testWidgets('séance complète, résumé, historique et accueil', (tester) async {
    await open(tester);
    expect(find.text('0 / 3 séances'), findsOneWidget);
    await start(tester);
    expect(find.text('Préparez-vous'), findsOneWidget);
    await step(tester, 6);
    expect(find.text('répétitions'), findsOneWidget);
    await step(tester, 60);
    await tester.tap(find.text('Série terminée'));
    await step(tester);
    expect(find.text('Repos'), findsOneWidget);
    await tester.tap(find.text('Passer'));
    await step(tester);
    await tester.tap(find.text('Série terminée'));
    await step(tester, 2);

    expect(find.byType(WorkoutSummaryScreen), findsOneWidget);
    expect(find.text('Séance terminée !'), findsOneWidget);
    expect(find.text('Séance enregistrée'), findsOneWidget);
    expect(find.text('Exercices terminés : 1/1'), findsOneWidget);
    expect((await saved(tester)).single.durationSeconds, greaterThan(60));

    await tester.tap(find.text('Voir la progression'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Squats'));
    await tester.pumpAndSettle();
    expect(find.text('Résumé de la séance'), findsOneWidget);
    expect(find.text('Séance terminée !'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3 séances'), findsOneWidget);
  });

  testWidgets('enregistrement en échec, puis nouvel essai', (tester) async {
    await open(tester);
    await start(tester);
    workouts.failing = true;
    await tester.tap(find.text('Passer'));
    await step(tester);
    await tester.tap(find.text('Série terminée'));
    await step(tester);
    await tester.tap(find.text('Terminer'));
    await step(tester);
    await tester.tap(find.text('Terminer').last);
    await step(tester, 2);
    expect(find.text("L'enregistrement a échoué."), findsOneWidget);
    await tester.scrollUntilVisible(find.text('1/2 séries terminées'), 150);
    await tester.scrollUntilVisible(find.text('Réessayer'), -150);

    workouts.failing = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Séance enregistrée'), findsOneWidget);
    expect(await saved(tester), hasLength(1));
  });

  testWidgets('retour Android : confirmation, pause, puis abandon', (
    tester,
  ) async {
    await open(tester);
    await start(tester);
    await step(tester, 6);
    await tester.binding.handlePopRoute();
    await step(tester);
    expect(find.text('Terminer la séance ?'), findsOneWidget);
    expect(find.textContaining('rien ne sera enregistré'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    await step(tester);
    expect(find.text('En pause'), findsNothing);

    await tester.binding.handlePopRoute();
    await step(tester);
    await tester.tap(find.text('Terminer').last);
    await step(tester, 2);
    expect(find.byType(ActiveWorkoutScreen), findsNothing);
    expect(find.byType(WorkoutSummaryScreen), findsNothing);
    expect(await saved(tester), isEmpty);
  });

  testWidgets('la semaine commence le lundi', (tester) async {
    await withClock(Clock.fixed(DateTime(2026, 12, 23, 12)), () async {
      await open(tester);
      for (final (id, day) in [('lundi', 21), ('dimanche', 20)]) {
        await workouts.save(
          Workout(
            id: id,
            userId: 'local',
            title: id,
            category: ExerciseCategory.strength,
            startedAt: DateTime(2026, 12, day, 0, 1),
            completedAt: DateTime(2026, 12, day, 0, 30),
            durationSeconds: 1740,
            estimatedCalories: 100,
            status: WorkoutStatus.completed,
            exerciseResults: const [],
          ),
        );
      }
      await tester.pumpAndSettle();
    });
    expect(find.text('1 / 3 séances'), findsOneWidget);
  });
}
