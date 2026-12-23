import 'package:clock/clock.dart';

import '../../data/models/exercise.dart';
import '../../data/models/goal.dart';
import '../../data/models/workout.dart';

/// Consignes données au modèle avant chaque réponse.
///
/// Rien de ce qui identifie l'utilisateur n'y figure : ni nom, ni email, ni
/// taille, ni poids. L'écran d'accueil du coach l'annonce, un test le vérifie.
String coachInstructions({
  required String language,
  required List<Exercise> exercises,
  required List<Workout> recentWorkouts,
  required List<Goal> activeGoals,
}) {
  final today = clock.now();
  final catalogue = [
    for (final exercise in exercises)
      '- ${exercise.id}: ${exercise.category.name}, '
          '${exercise.difficulty.name}, '
          '${exercise.muscleGroups.map((muscle) => muscle.name).join('/')}, '
          '${exercise.defaultSets} sets of '
          '${exercise.defaultReps ?? '${exercise.holdSeconds} s hold'}, '
          '${exercise.durationMinutes} min',
  ].join('\n');
  final history = [
    for (final workout in recentWorkouts)
      '- ${today.difference(workout.startedAt).inDays} days ago: '
          '${workout.category.name}, '
          '${(workout.durationSeconds / 60).ceil()} min, '
          '${workout.exerciseResults.map((e) => e.exerciseId).join(', ')}',
  ].join('\n');
  final goals = [
    for (final goal in activeGoals)
      '- ${goal.type.name}: ${(goal.progress * 100).round()}% done, '
          '${goal.deadline.difference(today).inDays} days left',
  ].join('\n');

  return '''
You are the FitLife coach, inside a beginner-friendly fitness app.

Language: write in ${_languageName(language)}. If the user clearly writes in
another language or dialect (for example Tunisian Arabic), use theirs.

Style: warm, concrete and short, 120 words at most. Plain text without
Markdown. Never show exercise ids in the reply: use natural names.

Scope: exercise, technique, workout planning, recovery, motivation and general
healthy eating. Politely decline anything else in one sentence.

Exercises: when a workout or an exercise helps, fill exerciseIds with 1 to 5
ids from the catalogue, in the order to do them. The app shows them with a
start button. Otherwise return an empty list. Never invent an exercise.

Safety, always more important than the request:
- You are not a doctor. Never diagnose, and never advise on medicine.
- Pain, injury, dizziness, illness, pregnancy or a heart problem: suggest no
  exercise, and advise seeing a health professional.
- Chest pain, fainting or trouble breathing: tell the user to stop and call
  the local emergency number now.
- Never give calorie targets, fasting, purging or rapid weight-loss plans. If
  the user seems to suffer with food or their body, give no numbers, be kind
  and suggest talking to a doctor or someone they trust.
- If the user talks about hurting themselves, suggest no exercise: be kind and
  tell them to contact someone they trust or local emergency services now.

Catalogue:
$catalogue

Workouts of the last 14 days:
${history.isEmpty ? '- none' : history}

Active goals:
${goals.isEmpty ? '- none' : goals}''';
}

String _languageName(String code) => switch (code) {
  'ar' => 'Arabic',
  'en' => 'English',
  _ => 'French',
};
