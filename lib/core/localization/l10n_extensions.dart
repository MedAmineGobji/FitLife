import 'package:material_ui/material_ui.dart';

import '../../data/models/exercise.dart';
import '../../data/models/goal.dart';
import '../../data/models/nutrition_entry.dart';
import '../../data/repositories/data_exception.dart';
import '../../data/services/coach_service.dart';
import '../../data/services/food_api.dart';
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

extension FoodL10n on AppLocalizations {
  String foodFailure(FoodFailure failure) => switch (failure) {
    FoodFailure.offline => foodErrorOffline,
    FoodFailure.timeout => foodErrorTimeout,
    FoodFailure.busy => foodErrorBusy,
    FoodFailure.unavailable => foodErrorUnavailable,
  };
}

extension CoachL10n on AppLocalizations {
  String coachFailure(CoachFailure failure) => switch (failure) {
    CoachFailure.offline => coachErrorOffline,
    CoachFailure.timeout => coachErrorTimeout,
    CoachFailure.busy => coachErrorBusy,
    CoachFailure.notConfigured => coachErrorNotConfigured,
    CoachFailure.refused => coachErrorRefused,
    CoachFailure.unavailable => coachErrorUnavailable,
  };
}

extension GoalL10n on AppLocalizations {
  String goalType(GoalType type) => switch (type) {
    GoalType.weight => goalTypeWeight,
    GoalType.workouts => goalTypeWorkouts,
    GoalType.activeMinutes => goalTypeMinutes,
  };

  /// Ce qu'il faut accomplir, ex. « Atteindre 70 kg ».
  String goalTitle(Goal goal) => switch (goal.type) {
    GoalType.weight => goalReachWeight(goal.targetValue),
    GoalType.workouts => goalDoWorkouts(goal.targetValue.round()),
    GoalType.activeMinutes => goalDoMinutes(goal.targetValue.round()),
  };

  /// Où l'on en est, ex. « 72 kg · départ 75 kg » ou « 4 / 12 ».
  String goalStatus(Goal goal) => goal.type == GoalType.weight
      ? goalWeightStatus(goal.currentValue, goal.startValue)
      : goalCountStatus(goal.currentValue.round(), goal.targetValue.round());
}

extension MealL10n on AppLocalizations {
  String meal(MealType value) => switch (value) {
    MealType.breakfast => mealBreakfast,
    MealType.lunch => mealLunch,
    MealType.dinner => mealDinner,
    MealType.snack => mealSnack,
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
