import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/data/models/goal.dart';
import 'package:fitlife/data/models/workout.dart';
import 'package:fitlife/features/goals/goal_progress.dart';
import 'package:fitlife/features/progress/progress_period.dart';
import 'package:flutter_test/flutter_test.dart';

Workout _workout(DateTime start, {int seconds = 600}) => Workout(
  id: '$start',
  userId: 'u',
  title: 't',
  category: ExerciseCategory.cardio,
  startedAt: start,
  completedAt: start,
  durationSeconds: seconds,
  estimatedCalories: 50,
  status: WorkoutStatus.completed,
  exerciseResults: const [],
);

Goal _goal(GoalType type, {double start = 0, double target = 2}) => Goal(
  id: 'g',
  userId: 'u',
  type: type,
  startValue: start,
  targetValue: target,
  currentValue: start,
  deadline: DateTime(2027),
  status: GoalStatus.active,
  createdAt: DateTime(2026, 12, 20, 12),
);

void main() {
  final now = DateTime(2026, 12, 23, 10);

  test('semaine, mois et année ont toutes leurs barres', () {
    final workouts = [
      _workout(DateTime(2026, 12, 23, 0)),
      _workout(DateTime(2026, 12, 17, 23, 59)),
      _workout(DateTime(2026, 12, 16, 23, 59)),
      _workout(DateTime(2026, 1, 1)),
      _workout(DateTime(2025, 12, 31)),
    ];
    List<int> counts(ProgressPeriod period) => [
      for (final bucket in progressBuckets(period, workouts, now))
        bucket.workouts.length,
    ];
    expect(counts(ProgressPeriod.week), [1, 0, 0, 0, 0, 0, 1]);
    expect(counts(ProgressPeriod.month), hasLength(30));
    expect(counts(ProgressPeriod.month).reduce((a, b) => a + b), 3);
    expect(counts(ProgressPeriod.year), [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3]);
  });

  test('valeurs d’une barre et haut de l’axe', () {
    final bucket = progressBuckets(ProgressPeriod.week, [
      _workout(now, seconds: 90),
      _workout(now, seconds: 90),
    ], now).last;
    expect(bucket.value(ProgressMetric.minutes), 3);
    expect(bucket.value(ProgressMetric.calories), 100);
    expect(niceMaximum(0), 1);
    expect(niceMaximum(3), 5);
    expect(niceMaximum(21), 25);
    expect(niceMaximum(100), 100);
    expect(niceMaximum(101), 200);
  });

  test(
    'objectifs automatiques : seulement les séances après leur création',
    () {
      final workouts = [
        _workout(DateTime(2026, 12, 20, 11)),
        _workout(DateTime(2026, 12, 21), seconds: 100),
        _workout(DateTime(2026, 12, 22), seconds: 100),
      ];
      expect(goalCurrentValue(_goal(GoalType.workouts), workouts), 2);
      expect(goalCurrentValue(_goal(GoalType.activeMinutes), workouts), 3);
    },
  );

  test('un objectif atteint est terminé', () {
    final goal = _goal(GoalType.weight, start: 75, target: 70);
    expect(withCurrentValue(goal, 72).status, GoalStatus.active);
    expect(withCurrentValue(goal, 69.5).status, GoalStatus.completed);
  });

  test('poids visé trop bas pour la taille', () {
    expect(isTooLowForHeight(50, 175), isTrue);
    expect(isTooLowForHeight(60, 175), isFalse);
    expect(isTooLowForHeight(50, null), isFalse);
  });
}
