import '../../data/models/exercise.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const workouts = '/workouts';
  static const exercises = '/exercises';
  static const exerciseDetails = '/exercise-details';
  static const activeWorkout = '/active-workout';
  static const workoutSummary = '/workout-summary';
  static const progress = '/progress';
  static const goals = '/goals';
  static const goalForm = '/goal-form';
  static const nutrition = '/nutrition';
  static const nutritionForm = '/nutrition-form';
  static const foodSearch = '/food-search';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const settings = '/settings';
  static const notifications = '/notifications';
  static const coach = '/coach';
}

// Arguments typés : des identifiants stables, jamais d'objets Firestore.

class ExerciseListArgs {
  const ExerciseListArgs({this.category});
  final ExerciseCategory? category;
}

class ExerciseDetailsArgs {
  const ExerciseDetailsArgs({required this.exerciseId});
  final String exerciseId;
}

class ActiveWorkoutArgs {
  const ActiveWorkoutArgs({required this.exerciseIds});
  final List<String> exerciseIds;
}

class WorkoutSummaryArgs {
  const WorkoutSummaryArgs({
    required this.workoutId,
    this.justFinished = false,
  });
  final String workoutId;
  final bool justFinished;
}

class GoalFormArgs {
  const GoalFormArgs({required this.goalId});
  final String goalId;
}

class NutritionFormArgs {
  const NutritionFormArgs({required this.entryId});
  final String entryId;
}
