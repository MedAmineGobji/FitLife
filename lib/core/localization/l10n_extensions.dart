import 'package:material_ui/material_ui.dart';

import '../../data/models/exercise.dart';
import '../../data/repositories/data_exception.dart';
import '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension DataFailureL10n on AppLocalizations {
  String dataFailure(DataFailure failure) => switch (failure) {
    DataFailure.offline => errorOffline,
    DataFailure.permissionDenied => errorPermission,
    DataFailure.unknown => errorUnknown,
  };
}

/// Traduit les clés et énumérations des données en textes affichables.
extension ExerciseL10n on AppLocalizations {
  String category(ExerciseCategory value) => switch (value) {
    ExerciseCategory.strength => categoryStrength,
    ExerciseCategory.cardio => categoryCardio,
    ExerciseCategory.yoga => categoryYoga,
    ExerciseCategory.stretching => categoryStretching,
  };

  String difficulty(Difficulty value) => switch (value) {
    Difficulty.beginner => difficultyBeginner,
    Difficulty.intermediate => difficultyIntermediate,
    Difficulty.advanced => difficultyAdvanced,
  };

  String muscle(MuscleGroup value) => switch (value) {
    MuscleGroup.chest => muscleChest,
    MuscleGroup.triceps => muscleTriceps,
    MuscleGroup.shoulders => muscleShoulders,
    MuscleGroup.core => muscleCore,
    MuscleGroup.quads => muscleQuads,
    MuscleGroup.glutes => muscleGlutes,
    MuscleGroup.hamstrings => muscleHamstrings,
    MuscleGroup.calves => muscleCalves,
    MuscleGroup.back => muscleBack,
    MuscleGroup.fullBody => muscleFullBody,
  };

  String volume(Exercise exercise) => switch (exercise) {
    Exercise(:final defaultReps?) => volumeReps(
      exercise.defaultSets,
      defaultReps,
    ),
    _ => volumeHold(exercise.defaultSets, exercise.holdSeconds ?? 0),
  };

  /// Une clé inconnue est renvoyée telle quelle plutôt que de planter.
  String exerciseText(String key) => switch (key) {
    'exercisePushUps' => exercisePushUps,
    'exercisePushUpsDesc' => exercisePushUpsDesc,
    'exerciseSquats' => exerciseSquats,
    'exerciseSquatsDesc' => exerciseSquatsDesc,
    'exercisePlank' => exercisePlank,
    'exercisePlankDesc' => exercisePlankDesc,
    'exerciseLunges' => exerciseLunges,
    'exerciseLungesDesc' => exerciseLungesDesc,
    'exerciseJumpingJacks' => exerciseJumpingJacks,
    'exerciseJumpingJacksDesc' => exerciseJumpingJacksDesc,
    'exerciseHighKnees' => exerciseHighKnees,
    'exerciseHighKneesDesc' => exerciseHighKneesDesc,
    'exerciseBurpees' => exerciseBurpees,
    'exerciseBurpeesDesc' => exerciseBurpeesDesc,
    'exerciseChildsPose' => exerciseChildsPose,
    'exerciseChildsPoseDesc' => exerciseChildsPoseDesc,
    'exerciseDownwardDog' => exerciseDownwardDog,
    'exerciseDownwardDogDesc' => exerciseDownwardDogDesc,
    'exerciseHamstringStretch' => exerciseHamstringStretch,
    'exerciseHamstringStretchDesc' => exerciseHamstringStretchDesc,
    'exerciseShoulderStretch' => exerciseShoulderStretch,
    'exerciseShoulderStretchDesc' => exerciseShoulderStretchDesc,
    _ => key,
  };
}
