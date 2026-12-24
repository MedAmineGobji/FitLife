import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_router.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/repositories/exercise_repository.dart';
import 'package:fitlife/features/auth/screens/login_screen.dart';
import 'package:fitlife/features/goals/screens/goals_screen.dart';
import 'package:fitlife/features/home/screens/home_screen.dart';
import 'package:fitlife/features/settings/providers/locale_provider.dart';
import 'package:fitlife/features/workouts/screens/active_workout_screen.dart';
import 'package:fitlife/features/workouts/screens/exercise_details_screen.dart';
import 'package:fitlife/features/workouts/screens/exercise_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _exercises = [
  Exercise(
    id: 'squats',
    nameKey: 'exerciseSquats',
    descriptionKey: 'exerciseSquatsDesc',
    category: ExerciseCategory.strength,
    muscleGroups: [MuscleGroup.quads],
    difficulty: Difficulty.beginner,
    durationMinutes: 5,
    defaultSets: 3,
    defaultReps: 15,
  ),
  Exercise(
    id: 'burpees',
    nameKey: 'exerciseBurpees',
    descriptionKey: 'exerciseBurpeesDesc',
    category: ExerciseCategory.cardio,
    muscleGroups: [MuscleGroup.fullBody],
    difficulty: Difficulty.advanced,
    durationMinutes: 8,
    defaultSets: 3,
    defaultReps: 10,
  ),
];

class _FakeRepository implements ExerciseRepository {
  _FakeRepository({this.failures = 0});

  int failures;

  @override
  Future<List<Exercise>> fetchAll() async {
    if (failures-- > 0) throw Exception('hors ligne');
    return _exercises;
  }
}

Future<void> _open(
  WidgetTester tester, {
  String route = AppRoutes.home,
  ExerciseRepository? repository,
}) async {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    FitLifeApp(
      key: UniqueKey(),
      preferences: preferences,
      data: AppData(
        local: DataSource.local(
          preferences,
          exercises: repository ?? _FakeRepository(),
        ),
      ),
      initialRoute: route,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inBottomBar(String label) => find.descendant(
  of: find.byType(BottomNavigationBar),
  matching: find.text(label),
);

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({'preferredLanguage': 'fr'}),
  );

  testWidgets('splash, connexion, puis mode démo', (tester) async {
    await _open(tester, route: AppRoutes.splash);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.ensureVisible(find.text('Explorer en mode démo'));
    await tester.pump();
    await tester.tap(find.text('Explorer en mode démo'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('la connexion valide, sans simuler une réussite', (tester) async {
    await _open(tester, route: AppRoutes.login);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text("L'email est requis."), findsOneWidget);
    expect(find.text('Le mot de passe est requis.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'a@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'secret12');
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('un onglet conserve son état', (tester) async {
    await _open(tester);
    await tester.tap(_inBottomBar('Entraînements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cardio'));
    await tester.pumpAndSettle();
    expect(find.text('Burpees'), findsOneWidget);
    expect(find.text('Squats'), findsNothing);

    await tester.tap(_inBottomBar('Accueil'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(_inBottomBar('Entraînements'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseListScreen), findsOneWidget);
  });

  testWidgets('recherche, détails, puis séance', (tester) async {
    await _open(tester);
    await tester.ensureVisible(find.text('Exercices'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exercices'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun exercice trouvé'), findsOneWidget);
    await tester.tap(find.text('Effacer les filtres'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Squats'));
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseDetailsScreen), findsOneWidget);
    await tester.tap(find.text("Démarrer l'exercice"));
    // Un minuteur tourne : pumpAndSettle n'aurait pas de fin.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester
          .widget<ActiveWorkoutScreen>(find.byType(ActiveWorkoutScreen))
          .exerciseIds,
      ['squats'],
    );
  });

  testWidgets('le bouton retour Android remonte les écrans', (tester) async {
    await _open(tester);
    await tester.tap(_inBottomBar('Entraînements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cardio'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Catégories'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('le menu latéral ouvre un écran', (tester) async {
    await _open(tester);
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Objectifs'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GoalsScreen), findsOneWidget);
  });

  testWidgets('erreur de chargement puis nouvel essai', (tester) async {
    await _open(
      tester,
      route: AppRoutes.workouts,
      repository: _FakeRepository(failures: 1),
    );
    expect(find.text('Un problème est survenu'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Musculation'), findsOneWidget);
  });

  testWidgets('thème et langue persistent, RTL en arabe', (tester) async {
    await _open(tester, route: AppRoutes.settings);
    BuildContext context() => tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context()).brightness, Brightness.dark);
    expect(Directionality.of(context()), TextDirection.ltr);

    await tester.tap(find.text('Clair'));
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);

    // Redémarrage : nouvelle application, mêmes préférences enregistrées.
    await _open(tester);
    expect(Theme.of(context()).brightness, Brightness.light);
    expect(Directionality.of(context()), TextDirection.rtl);
  });

  testWidgets('route inconnue ou argument manquant sans plantage', (
    tester,
  ) async {
    for (final route in ['/inconnue', AppRoutes.activeWorkout]) {
      await _open(tester, route: route);
      expect(find.byType(NotFoundScreen), findsOneWidget);
    }
  });

  test('langue du téléphone, sinon français', () {
    Locale resolve(String code) =>
        LocaleProvider.resolve([Locale(code)], const []);
    expect(resolve('ar'), const Locale('ar'));
    expect(resolve('de'), const Locale('fr'));
  });
}
