import 'package:material_ui/material_ui.dart';

import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/coach/screens/coach_screen.dart';
import '../../features/goals/screens/goal_form_screen.dart';
import '../../features/goals/screens/goals_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/nutrition/screens/food_search_screen.dart';
import '../../features/nutrition/screens/nutrition_form_screen.dart';
import '../../features/nutrition/screens/nutrition_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/progress/screens/progress_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/shell/screens/main_shell.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/workouts/screens/active_workout_screen.dart';
import '../../features/workouts/screens/categories_screen.dart';
import '../../features/workouts/screens/exercise_details_screen.dart';
import '../../features/workouts/screens/exercise_list_screen.dart';
import '../../features/workouts/screens/workout_summary_screen.dart';
import '../localization/l10n_extensions.dart';
import '../widgets/state_views.dart';
import 'app_routes.dart';

abstract final class AppRouter {
  /// Navigateur principal : écrans plein écran, au-dessus des onglets.
  static Route<Object?> root(RouteSettings settings) {
    final arguments = settings.arguments;
    // Seul écran qui rend un résultat : sa route doit être typée.
    if (settings.name == AppRoutes.foodSearch) {
      return MaterialPageRoute<FoodSelection>(
        settings: settings,
        builder: (_) => const FoodSearchScreen(),
      );
    }
    return _page(settings, switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.register => const RegisterScreen(),
      AppRoutes.forgotPassword => const ForgotPasswordScreen(),
      AppRoutes.home => const MainShell(),
      AppRoutes.workouts => const MainShell(initialTab: ShellTab.workouts),
      AppRoutes.progress => const MainShell(initialTab: ShellTab.progress),
      AppRoutes.profile => const MainShell(initialTab: ShellTab.profile),
      AppRoutes.activeWorkout when arguments is ActiveWorkoutArgs =>
        ActiveWorkoutScreen(exerciseIds: arguments.exerciseIds),
      AppRoutes.workoutSummary when arguments is WorkoutSummaryArgs =>
        WorkoutSummaryScreen(
          workoutId: arguments.workoutId,
          justFinished: arguments.justFinished,
        ),
      AppRoutes.goals => const GoalsScreen(),
      AppRoutes.goalForm => GoalFormScreen(
        goalId: arguments is GoalFormArgs ? arguments.goalId : null,
      ),
      AppRoutes.nutrition => const NutritionScreen(),
      AppRoutes.nutritionForm => NutritionFormScreen(
        entryId: arguments is NutritionFormArgs ? arguments.entryId : null,
      ),
      AppRoutes.editProfile => const EditProfileScreen(),
      AppRoutes.settings => const SettingsScreen(),
      AppRoutes.notifications => const NotificationsScreen(),
      AppRoutes.coach => const CoachScreen(),
      // Fiche ouverte depuis le coach, au-dessus des onglets.
      AppRoutes.exerciseDetails when arguments is ExerciseDetailsArgs =>
        ExerciseDetailsScreen(exerciseId: arguments.exerciseId),
      _ => const NotFoundScreen(),
    });
  }

  /// Navigateur propre à chaque onglet : la barre du bas reste visible.
  static Route<void> tab(ShellTab tab, RouteSettings settings) {
    final arguments = settings.arguments;
    return _page(settings, switch (settings.name) {
      Navigator.defaultRouteName => switch (tab) {
        ShellTab.home => const HomeScreen(),
        ShellTab.workouts => const CategoriesScreen(),
        ShellTab.progress => const ProgressScreen(),
        ShellTab.profile => const ProfileScreen(),
      },
      AppRoutes.exercises => ExerciseListScreen(
        initialCategory: arguments is ExerciseListArgs
            ? arguments.category
            : null,
      ),
      AppRoutes.exerciseDetails when arguments is ExerciseDetailsArgs =>
        ExerciseDetailsScreen(exerciseId: arguments.exerciseId),
      _ => const NotFoundScreen(),
    });
  }

  static Route<void> _page(RouteSettings settings, Widget child) =>
      MaterialPageRoute<void>(settings: settings, builder: (_) => child);
}

/// Route inconnue ou arguments invalides (ex. notification mal formée).
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: ErrorState(message: context.l10n.errorPageNotFound),
  );
}
