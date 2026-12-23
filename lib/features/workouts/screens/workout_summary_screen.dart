import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/duration_format.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/workout.dart';
import '../../../data/repositories/data_exception.dart';
import '../../ads/workout_ads.dart';
import '../providers/exercise_provider.dart';
import '../providers/workout_provider.dart';
import '../workout_title.dart';

/// Résumé d'une séance, juste après l'avoir terminée ou depuis l'historique.
class WorkoutSummaryScreen extends StatefulWidget {
  const WorkoutSummaryScreen({
    super.key,
    required this.workoutId,
    this.justFinished = false,
  });

  final String workoutId;
  final bool justFinished;

  @override
  State<WorkoutSummaryScreen> createState() => _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends State<WorkoutSummaryScreen> {
  late Future<Workout?> _workout = _load();

  @override
  void initState() {
    super.initState();
    if (widget.justFinished) context.read<WorkoutAds>().workoutFinished();
  }

  Future<Workout?> _load() =>
      context.read<WorkoutProvider>().find(widget.workoutId);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: !widget.justFinished,
      title: Text(context.l10n.summaryTitle),
    ),
    body: FutureBuilder(
      future: _workout,
      builder: (context, snapshot) {
        final l10n = context.l10n;
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return ErrorState(
            message: l10n.dataFailure(
              error is DataException ? error.failure : DataFailure.unknown,
            ),
            onRetry: () => setState(() => _workout = _load()),
          );
        }
        final workout = snapshot.data;
        return workout == null
            ? ErrorState(message: l10n.errorWorkoutNotFound)
            : _Summary(workout: workout, justFinished: widget.justFinished);
      },
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.workout, required this.justFinished});

  final Workout workout;
  final bool justFinished;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final catalog = context.watch<ExerciseProvider>().exercises;
    final results = workout.exerciseResults;
    final done = results
        .where((result) => result.completedSets >= result.targetSets)
        .length;
    void open(String route) {
      final ads = context.read<WorkoutAds>();
      Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);
      // Par-dessus l'écran suivant : l'annonce ne peut pas bloquer la sortie.
      unawaited(ads.summaryClosed());
    }

    String nameOf(String id) {
      for (final exercise in catalog) {
        if (exercise.id == id) return l10n.exerciseText(exercise.nameKey);
      }
      return workout.title;
    }

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.pagePadding),
              children: [
                if (justFinished) ...[
                  const _Trophy(),
                  const SizedBox(height: 16),
                  Text(
                    l10n.summaryCongrats,
                    style: theme.textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  workoutTitle(l10n, workout, catalog),
                  textAlign: TextAlign.center,
                  style: justFinished
                      ? theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )
                      : theme.textTheme.headlineMedium,
                ),
                if (!justFinished)
                  Text(
                    MaterialLocalizations.of(context)
                        .formatFullDate(workout.startedAt.toLocal()),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 20),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: StatCard(
                          icon: Icons.timer_outlined,
                          value: formatDuration(
                            Duration(seconds: workout.durationSeconds),
                          ),
                          label: l10n.summaryDuration,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          icon: Icons.local_fire_department_outlined,
                          value: l10n.unitKcal(workout.estimatedCalories),
                          label: l10n.statCalories,
                        ),
                      ),
                    ],
                  ),
                ),
                if (justFinished) _SaveStatus(workoutId: workout.id),
                SectionHeader(
                  title: l10n.summaryExercises(done, results.length),
                ),
                Card(
                  child: Column(
                    children: [
                      for (final result in results)
                        ListTile(
                          leading: Icon(
                            result.completedSets >= result.targetSets
                                ? Icons.check_circle_rounded
                                : Icons.timelapse_rounded,
                            color: result.completedSets >= result.targetSets
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          title: Text(nameOf(result.exerciseId)),
                          subtitle: Text(
                            l10n.workoutSetsDone(
                              result.completedSets,
                              result.targetSets,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.summaryCaloriesHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (justFinished)
            Padding(
              padding: const EdgeInsets.all(AppTheme.pagePadding),
              child: Column(
                children: [
                  PrimaryButton(
                    label: l10n.summaryViewProgress,
                    onPressed: () => open(AppRoutes.progress),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: l10n.actionBackHome,
                    onPressed: () => open(AppRoutes.home),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Trophy extends StatelessWidget {
  const _Trophy();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.tertiary;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: Icon(Icons.emoji_events_rounded, size: 96, color: color),
    );
  }
}

class _SaveStatus extends StatelessWidget {
  const _SaveStatus({required this.workoutId});

  final String workoutId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final provider = context.watch<WorkoutProvider>();
    final (icon, color, text) = switch (provider.saveStatusOf(workoutId)) {
      WorkoutSaveStatus.saving || null => (
        Icons.cloud_upload_outlined,
        scheme.onSurfaceVariant,
        l10n.summarySaving,
      ),
      WorkoutSaveStatus.saved => (
        Icons.check_circle_outline_rounded,
        scheme.primary,
        l10n.summarySaved,
      ),
      WorkoutSaveStatus.queued => (
        Icons.cloud_off_outlined,
        scheme.onSurfaceVariant,
        l10n.savedOffline,
      ),
      WorkoutSaveStatus.failed => (
        Icons.error_outline_rounded,
        scheme.error,
        l10n.summarySaveFailed,
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
          if (provider.saveStatusOf(workoutId) == WorkoutSaveStatus.failed)
            TextButton(
              onPressed: provider.retrySave,
              child: Text(l10n.actionRetry),
            ),
        ],
      ),
    );
  }
}
