import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_card.dart';
import '../../coach/widgets/coach_card.dart';
import '../../profile/providers/profile_provider.dart';
import '../../shell/screens/main_shell.dart';
import '../../shell/widgets/menu_button.dart';
import '../../notifications/providers/notification_provider.dart';
import '../../workouts/providers/workout_provider.dart';
import '../../workouts/widgets/exercises_builder.dart';
import '../../workouts/widgets/workout_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _weeklyGoal = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final shell = ShellScope.of(context);
    final week = context.watch<WorkoutProvider>().thisWeek;
    final unread = context.watch<NotificationProvider>().unreadCount;
    final name = context.watch<ProfileProvider>().profile?.displayName;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        actions: [
          IconButton(
            tooltip: l10n.navNotifications,
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => Navigator.of(
              context,
              rootNavigator: true,
            ).pushNamed(AppRoutes.notifications),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pagePadding,
          0,
          AppTheme.pagePadding,
          24,
        ),
        children: [
          Text(
            name == null
                ? l10n.homeGreeting
                : l10n.homeGreetingName(name.split(' ').first),
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(l10n.homeSubtitle, style: muted),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.homeWeek, style: muted),
                        const SizedBox(height: 4),
                        Text(
                          l10n.homeWeekProgress(week.sessions, _weeklyGoal),
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(switch (week.sessions) {
                          0 => l10n.homeNoSessions,
                          >= _weeklyGoal => l10n.homeGoalReached,
                          _ => l10n.homeKeepGoing,
                        }, style: muted),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  ProgressRing(value: week.sessions / _weeklyGoal),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ExercisesBuilder(
            builder: (context, exercises) {
              // Même suggestion toute la journée, différente le lendemain.
              final now = DateTime.now();
              final day = DateTime.utc(
                now.year,
                now.month,
                now.day,
              ).difference(DateTime.utc(2024)).inDays;
              final exercise = exercises[day % exercises.length];
              return WorkoutCard(
                exercise: exercise,
                actionLabel: l10n.homeViewExercise,
                onAction: () => shell.open(
                  ShellTab.workouts,
                  route: AppRoutes.exerciseDetails,
                  arguments: ExerciseDetailsArgs(exerciseId: exercise.id),
                ),
              );
            },
          ),
          const CoachCard(),
          SectionHeader(title: l10n.homeQuickAccess),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _QuickAccess(
                icon: Icons.fitness_center_rounded,
                label: l10n.exercisesTitle,
                onTap: () =>
                    shell.open(ShellTab.workouts, route: AppRoutes.exercises),
              ),
              _QuickAccess(
                icon: Icons.restaurant_rounded,
                label: l10n.navNutrition,
                route: AppRoutes.nutrition,
              ),
              _QuickAccess(
                icon: Icons.flag_rounded,
                label: l10n.navGoals,
                route: AppRoutes.goals,
              ),
              _QuickAccess(
                icon: Icons.settings_rounded,
                label: l10n.navSettings,
                route: AppRoutes.settings,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.check_circle_outline_rounded,
                  value: '${week.sessions}',
                  label: l10n.statWorkouts,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_outlined,
                  value: '${week.calories}',
                  label: l10n.statCalories,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({
    required this.icon,
    required this.label,
    this.route,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? route;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap:
            onTap ??
            () => Navigator.of(context, rootNavigator: true).pushNamed(route!),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: theme.colorScheme.surfaceContainerHigh,
                foregroundColor: theme.colorScheme.primary,
                child: Icon(icon),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
