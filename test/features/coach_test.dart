import 'dart:async';

import 'package:clock/clock.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:fitlife/app.dart';
import 'package:fitlife/core/routing/app_routes.dart';
import 'package:fitlife/data/data_source.dart';
import 'package:fitlife/data/models/coach_message.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/models/goal.dart';
import 'package:fitlife/data/models/workout.dart';
import 'package:fitlife/data/services/coach_service.dart';
import 'package:fitlife/data/services/gemini_coach_service.dart';
import 'package:fitlife/features/coach/coach_prompt.dart';
import 'package:fitlife/features/coach/screens/coach_screen.dart';
import 'package:fitlife/features/workouts/screens/active_workout_screen.dart';
import 'package:fitlife/features/workouts/screens/exercise_details_screen.dart';
import 'package:fitlife/features/workouts/widgets/exercise_tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeCoach implements CoachService {
  CoachFailure? failure;
  CoachMessage answer = const CoachMessage.coach('Voici une séance courte.', [
    'squats',
    'plank',
  ]);
  Completer<void>? gate;
  final requests = <List<CoachMessage>>[];
  String? instructions;

  @override
  Future<CoachMessage> reply({
    required String instructions,
    required List<CoachMessage> conversation,
    required List<String> exerciseIds,
  }) async {
    requests.add(conversation);
    this.instructions = instructions;
    await gate?.future;
    if (failure case final failure?) throw CoachException(failure);
    return answer;
  }
}

Future<void> _open(
  WidgetTester tester,
  CoachService? coach, {
  String route = AppRoutes.home,
}) async {
  rootBundle.clear();
  SharedPreferences.setMockInitialValues({'preferredLanguage': 'fr'});
  tester.view
    // Haut : la police de test est très large.
    ..physicalSize = const Size(1080, 4200)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    FitLifeApp(
      preferences: preferences,
      data: AppData(local: DataSource.local(preferences)),
      coach: coach,
      initialRoute: route,
    ),
  );
  // Lecture réelle des exercices embarqués.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pumpAndSettle();
}

/// Les figures animées bouclent : `pumpAndSettle` n'aboutirait pas.
Future<void> _pump(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets('accord, question, séance proposée, puis lancement', (
    tester,
  ) async {
    final coach = FakeCoach();
    await _open(tester, coach);
    await tester.tap(find.text('Coach IA'));
    await tester.pumpAndSettle();

    // Rien ne part avant l'accord.
    expect(find.byType(TextField), findsNothing);
    await tester.ensureVisible(find.text('Accepter et commencer'));
    await tester.tap(find.text('Accepter et commencer'));
    await tester.pumpAndSettle();
    expect(coach.requests, isEmpty);

    coach.gate = Completer();
    await tester.tap(find.text('Propose-moi une séance de 10 minutes'));
    await tester.pump();
    expect(find.text('Le coach réfléchit…'), findsOneWidget);
    // Pas de double envoi pendant la réponse.
    await tester.enterText(find.byType(TextField), 'Encore');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(coach.requests, hasLength(1));
    coach.gate!.complete();
    await _pump(tester);

    expect(find.text('Voici une séance courte.'), findsOneWidget);
    expect(find.byType(ExerciseTile), findsNWidgets(2));

    await tester.tap(find.byType(ExerciseTile).first);
    await _pump(tester);
    expect(find.byType(ExerciseDetailsScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await _pump(tester);
    expect(find.byType(CoachScreen), findsOneWidget);

    await tester.tap(find.text('Démarrer la séance (2 exercices)'));
    await _pump(tester);
    expect(
      tester
          .widget<ActiveWorkoutScreen>(find.byType(ActiveWorkoutScreen))
          .exerciseIds,
      ['squats', 'plank'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('erreur, nouvel essai, puis nouvelle conversation', (
    tester,
  ) async {
    final coach = FakeCoach()..failure = CoachFailure.offline;
    await _open(tester, coach, route: AppRoutes.coach);
    await tester.ensureVisible(find.text('Accepter et commencer'));
    await tester.tap(find.text('Accepter et commencer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Bonjour');
    await tester.tap(find.byTooltip('Envoyer'));
    await tester.pumpAndSettle();
    expect(find.text('Pas de connexion Internet.'), findsOneWidget);

    coach
      ..failure = null
      ..answer = const CoachMessage.coach('Bonjour !');
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour !'), findsOneWidget);
    expect(find.text('Pas de connexion Internet.'), findsNothing);
    // La question n'est pas envoyée en double.
    expect(coach.requests.last, hasLength(1));

    await tester.tap(find.byTooltip('Nouvelle conversation'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour !'), findsNothing);
    expect(find.text('Que voulez-vous savoir ?'), findsOneWidget);
  });

  testWidgets('le début d’une longue réponse reste visible', (tester) async {
    final coach = FakeCoach()
      ..answer = const CoachMessage.coach('Début de la réponse', [
        'squats',
        'plank',
        'push_ups',
        'lunges',
        'burpees',
      ]);
    await _open(tester, coach, route: AppRoutes.coach);
    await tester.tap(find.text('Accepter et commencer'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1080, 2100);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Une séance');
    await tester.tap(find.byTooltip('Envoyer'));
    await _pump(tester);
    expect(find.text('Début de la réponse').hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sans Firebase, le coach est masqué', (tester) async {
    await _open(tester, null);
    expect(find.text('Coach IA'), findsNothing);
    await tester.tap(find.byTooltip('Ouvrir le menu'));
    await tester.pumpAndSettle();
    expect(find.text('Coach IA'), findsNothing);
  });

  test('les consignes ne contiennent ni identité, ni poids', () {
    final now = DateTime(2026, 12, 23, 12);
    final text = withClock(
      Clock.fixed(now),
      () => coachInstructions(
        language: 'ar',
        exercises: const [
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
        ],
        recentWorkouts: [
          Workout(
            id: 'w1',
            userId: 'utilisateur-secret',
            title: 'Titre',
            category: ExerciseCategory.strength,
            startedAt: now.subtract(const Duration(days: 2)),
            durationSeconds: 600,
            estimatedCalories: 777,
            status: WorkoutStatus.completed,
            exerciseResults: const [
              ExerciseResult(
                exerciseId: 'squats',
                completedSets: 3,
                targetSets: 3,
              ),
            ],
          ),
        ],
        activeGoals: [
          Goal(
            id: 'g1',
            userId: 'utilisateur-secret',
            type: GoalType.weight,
            startValue: 91,
            targetValue: 81,
            currentValue: 86,
            deadline: now.add(const Duration(days: 30)),
            status: GoalStatus.active,
            createdAt: now,
          ),
        ],
      ),
    );
    expect(text, contains('write in Arabic'));
    expect(text, contains('2 days ago: strength, 10 min, squats'));
    expect(text, contains('weight: 50% done, 30 days left'));
    for (final secret in ['utilisateur-secret', '91', '81', '86', '777']) {
      expect(text, isNot(contains(secret)));
    }
  });

  test('une réponse du modèle est contrôlée avant affichage', () {
    const ids = ['squats', 'plank'];
    final reply = GeminiCoachService.parseReply(
      '{"reply":" **Allez** ! ","exerciseIds":["plank","inconnu","plank",3]}',
      ids,
    );
    expect(reply.text, 'Allez !');
    expect(reply.exerciseIds, ['plank']);
    for (final bad in [null, '', 'texte', '[]', '{"reply":""}', '{"a":1}']) {
      expect(
        () => GeminiCoachService.parseReply(bad, ids),
        throwsFormatException,
        reason: '$bad',
      );
    }
  });

  test('chaque panne donne le bon message', () {
    CoachFailure of(Object error) => GeminiCoachService.failureOf(error);
    expect(of(TimeoutException('')), CoachFailure.timeout);
    expect(of(QuotaExceeded('quota')), CoachFailure.busy);
    expect(of(ServiceApiNotEnabled('projects/x')), CoachFailure.notConfigured);
    expect(
      of(ServerException('Firebase App Check token is invalid.')),
      CoachFailure.notConfigured,
    );
    expect(
      of(ServerException('Permission denied on the service.')),
      CoachFailure.notConfigured,
    );
    expect(
      of(Exception('ClientException with SocketException')),
      CoachFailure.offline,
    );
    expect(
      of(FirebaseAIException('Response was blocked due to safety')),
      CoachFailure.refused,
    );
    expect(of(const FormatException()), CoachFailure.unavailable);
  });
}
