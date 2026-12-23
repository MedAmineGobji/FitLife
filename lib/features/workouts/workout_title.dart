import '../../core/localization/l10n_extensions.dart';
import '../../data/models/exercise.dart';
import '../../data/models/workout.dart';
import '../../l10n/app_localizations.dart';

/// Titre dans la langue actuelle : l'exercice s'il est seul, sinon la
/// catégorie. `workout.title` sert si l'exercice n'existe plus.
String workoutTitle(
  AppLocalizations l10n,
  Workout workout,
  Iterable<Exercise> catalog,
) {
  if (workout.exerciseResults.length != 1) {
    return l10n.category(workout.category);
  }
  final id = workout.exerciseResults.single.exerciseId;
  for (final exercise in catalog) {
    if (exercise.id == id) return l10n.exerciseText(exercise.nameKey);
  }
  return workout.title;
}
