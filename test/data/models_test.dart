import 'dart:convert';
import 'dart:io';

import 'package:fitlife/data/models/app_notification.dart';
import 'package:fitlife/data/models/device_token.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/models/goal.dart';
import 'package:fitlife/data/models/nutrition_entry.dart';
import 'package:fitlife/data/models/user_profile.dart';
import 'package:fitlife/data/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

final _date = DateTime.utc(2026, 12, 22, 8);

Goal goal({double start = 75, double target = 70, double current = 72}) => Goal(
  id: 'one',
  userId: 'alice',
  type: GoalType.weight,
  startValue: start,
  targetValue: target,
  currentValue: current,
  deadline: _date.add(const Duration(days: 60)),
  status: GoalStatus.active,
  createdAt: _date,
);

final samples = <String, Map<String, dynamic>>{
  'users': UserProfile(
    id: 'alice',
    displayName: 'Alice',
    email: 'alice@example.com',
    heightCm: 168,
    weightKg: 65,
    preferredLanguage: 'ar',
    themeMode: 'dark',
    createdAt: _date,
  ).toMap(),
  'workouts': Workout(
    id: 'one',
    userId: 'alice',
    title: 'Pompes',
    category: ExerciseCategory.strength,
    startedAt: _date,
    completedAt: _date.add(const Duration(minutes: 5)),
    durationSeconds: 300,
    estimatedCalories: 35,
    status: WorkoutStatus.completed,
    exerciseResults: const [
      ExerciseResult(
        exerciseId: 'push_ups',
        completedSets: 3,
        targetSets: 3,
        reps: 15,
      ),
    ],
  ).toMap(),
  'goals': goal().toMap(),
  'nutrition_entries': NutritionEntry(
    id: 'one',
    userId: 'alice',
    mealType: MealType.lunch,
    foodName: 'Couscous',
    calories: 450,
    quantity: 1.5,
    consumedAt: _date,
  ).toMap(),
  'notifications': AppNotification(
    id: 'one',
    userId: 'alice',
    title: 'Séance enregistrée',
    body: 'Bravo !',
    type: NotificationType.workoutCompleted,
    targetRoute: '/workout-summary',
    targetId: 'one',
    isRead: false,
    createdAt: _date,
  ).toMap(),
  'device_tokens': DeviceToken(
    id: 'one',
    userId: 'alice',
    token: 'jeton-de-test',
    platform: 'android',
    updatedAt: _date,
  ).toMap(),
};

String _encode(Object? value) =>
    const JsonEncoder.withIndent('  ')
        .convert(jsonDecode(jsonEncode(value, toEncodable: _dates)));

Object? _dates(Object? value) => (value! as DateTime).toIso8601String();

void main() {
  test('les exemples partagés avec le test des règles sont à jour', () {
    // Après un changement voulu de modèle :
    // UPDATE_SAMPLES=1 flutter test test/data/models_test.dart
    final file = File('firebase/samples.json');
    if (Platform.environment['UPDATE_SAMPLES'] == '1') {
      file.writeAsStringSync('${_encode(samples)}\n');
    }
    expect(jsonDecode(file.readAsStringSync()), jsonDecode(_encode(samples)));
  });

  test('chaque modèle se relit à l’identique, depuis dates et JSON', () {
    final readers =
        <String, Map<String, dynamic> Function(Map<String, dynamic>)>{
          'users': (map) => UserProfile.fromMap('alice', map).toMap(),
          'workouts': (map) => Workout.fromMap('one', map).toMap(),
          'goals': (map) => Goal.fromMap('one', map).toMap(),
          'nutrition_entries': (map) =>
              NutritionEntry.fromMap('one', map).toMap(),
          'notifications': (map) => AppNotification.fromMap('one', map).toMap(),
          'device_tokens': (map) => DeviceToken.fromMap('one', map).toMap(),
        };
    expect(readers.keys.toSet(), samples.keys.toSet());
    for (final MapEntry(key: name, value: read) in readers.entries) {
      final sample = samples[name]!;
      final json = jsonDecode(_encode(sample)) as Map<String, dynamic>;
      expect(read(sample), sample, reason: name);
      expect(read(json), sample, reason: '$name (JSON)');
    }
  });

  test('avancement d’un objectif, à la hausse comme à la baisse', () {
    expect(goal().progress, closeTo(0.6, 0.001));
    expect(goal(start: 0, target: 10, current: 4).progress, 0.4);
    expect(goal(current: 80).progress, 0);
    expect(goal(current: 60).progress, 1);
    expect(goal(start: 70).progress, 1);
  });
}
