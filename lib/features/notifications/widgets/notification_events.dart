import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/utils/duration_format.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/models/goal.dart';
import '../../../data/models/workout.dart';
import '../../goals/providers/goals_provider.dart';
import '../../workouts/providers/workout_provider.dart';
import '../providers/notification_provider.dart';

/// Transforme les événements de l'application (séance enregistrée, objectif
/// atteint) en notifications, écrites dans la langue choisie.
class NotificationEvents extends StatefulWidget {
  const NotificationEvents({super.key, required this.child});

  final Widget child;

  @override
  State<NotificationEvents> createState() => _NotificationEventsState();
}

class _NotificationEventsState extends State<NotificationEvents> {
  late final StreamSubscription<Workout> _workouts;
  late final StreamSubscription<Goal> _goals;
  late final AppLifecycleListener _lifecycle;

  NotificationProvider get _provider => context.read<NotificationProvider>();

  @override
  void initState() {
    super.initState();
    _workouts = context.read<WorkoutProvider>().completed.listen(_onWorkout);
    _goals = context.read<GoalsProvider>().achieved.listen(_onGoal);
    _lifecycle = AppLifecycleListener(
      onResume: () => _provider.refreshPermission(),
    );
  }

  void _onWorkout(Workout workout) {
    final l10n = context.l10n;
    _provider.announce(
      id: 'workout_${workout.id}',
      type: NotificationType.workoutCompleted,
      title: l10n.notificationWorkoutTitle,
      body: l10n.notificationWorkoutBody(
        workout.title,
        formatDuration(Duration(seconds: workout.durationSeconds)),
        workout.estimatedCalories,
      ),
      targetRoute: AppRoutes.workoutSummary,
      targetId: workout.id,
      channelName: l10n.notificationChannel,
    );
  }

  void _onGoal(Goal goal) {
    final l10n = context.l10n;
    _provider.announce(
      id: 'goal_${goal.id}',
      type: NotificationType.goalAchieved,
      title: l10n.notificationGoalTitle,
      body: l10n.goalTitle(goal),
      targetRoute: AppRoutes.goals,
      targetId: goal.id,
      channelName: l10n.notificationChannel,
    );
  }

  @override
  void dispose() {
    _workouts.cancel();
    _goals.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
