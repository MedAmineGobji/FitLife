import '../../data/models/goal.dart';
import '../../data/models/workout.dart';

/// Valeur atteinte. Les objectifs de séances et de minutes se calculent depuis
/// les séances faites après leur création ; le poids est saisi à la main.
double goalCurrentValue(Goal goal, Iterable<Workout> workouts) {
  if (goal.type == GoalType.weight) return goal.currentValue;
  final since = [
    for (final workout in workouts)
      if (!workout.startedAt.isBefore(goal.createdAt)) workout,
  ];
  return switch (goal.type) {
    GoalType.workouts => since.length.toDouble(),
    _ =>
      (since.fold(0, (sum, workout) => sum + workout.durationSeconds) ~/ 60)
          .toDouble(),
  };
}

/// Objectif mis à jour, terminé dès que la cible est atteinte.
Goal withCurrentValue(Goal goal, double value) {
  final updated = goal.copyWith(currentValue: value);
  return updated.progress >= 1
      ? updated.copyWith(status: GoalStatus.completed)
      : updated;
}

/// Sous un IMC de 18,5, un objectif de perte de poids n'est pas proposé.
bool isTooLowForHeight(double targetKg, double? heightCm) {
  if (heightCm == null) return false;
  final height = heightCm / 100;
  return targetKg / (height * height) < 18.5;
}
