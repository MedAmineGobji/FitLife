import '../../data/models/workout.dart';

enum ProgressPeriod { week, month, year }

enum ProgressMetric { minutes, calories }

/// Un jour, ou un mois pour la vue annuelle. [end] est exclu.
class ProgressBucket {
  const ProgressBucket(this.start, this.end, this.workouts);

  final DateTime start;
  final DateTime end;
  final List<Workout> workouts;

  double value(ProgressMetric metric) => switch (metric) {
    ProgressMetric.minutes =>
      workouts.fold(0, (sum, workout) => sum + workout.durationSeconds) / 60,
    ProgressMetric.calories =>
      workouts
          .fold(0, (sum, workout) => sum + workout.estimatedCalories)
          .toDouble(),
  };
}

/// 7 derniers jours, 30 derniers jours ou 12 derniers mois, du plus ancien au
/// plus récent. Les périodes sans séance sont présentes, avec zéro.
List<ProgressBucket> progressBuckets(
  ProgressPeriod period,
  Iterable<Workout> workouts,
  DateTime now,
) {
  // DateTime normalise les jours et mois négatifs, et tient compte des
  // changements d'heure, contrairement à une soustraction de durées.
  final starts = switch (period) {
    ProgressPeriod.week => [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ],
    ProgressPeriod.month => [
      for (var i = 29; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ],
    ProgressPeriod.year => [
      for (var i = 11; i >= 0; i--) DateTime(now.year, now.month - i),
    ],
  };
  return [
    for (final start in starts)
      () {
        final end = period == ProgressPeriod.year
            ? DateTime(start.year, start.month + 1)
            : DateTime(start.year, start.month, start.day + 1);
        return ProgressBucket(start, end, [
          for (final workout in workouts)
            if (!workout.startedAt.isBefore(start) &&
                workout.startedAt.isBefore(end))
              workout,
        ]);
      }(),
  ];
}

/// Haut de l'axe : 1, 2, 2,5 ou 5 × 10ⁿ, juste au-dessus du maximum.
double niceMaximum(double value) {
  if (value <= 1) return 1;
  var magnitude = 1.0;
  while (magnitude * 10 <= value) {
    magnitude *= 10;
  }
  for (final step in [1, 2, 2.5, 5, 10]) {
    if (step * magnitude >= value) return step * magnitude;
  }
  return magnitude * 10;
}
