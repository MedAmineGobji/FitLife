import '../../data/models/exercise.dart';

/// Poids utilisé tant que le profil n'est pas renseigné.
const defaultWeightKg = 70.0;

/// Intensité moyenne (MET) par catégorie, d'après les ordres de grandeur du
/// Compendium of Physical Activities.
double _met(ExerciseCategory category) => switch (category) {
  ExerciseCategory.strength => 3.8,
  ExerciseCategory.cardio => 8,
  ExerciseCategory.yoga => 2.5,
  ExerciseCategory.stretching => 2.3,
};

/// Estimation indicative : MET × 3,5 × poids ÷ 200 kcal par minute.
int estimateCalories(
  Iterable<(ExerciseCategory, Duration)> activities, {
  double? weightKg,
}) {
  final weight = weightKg ?? defaultWeightKg;
  var total = 0.0;
  for (final (category, duration) in activities) {
    final minutes = duration.inMilliseconds / 60000;
    total += _met(category) * 3.5 * weight / 200 * minutes;
  }
  return total.round();
}
