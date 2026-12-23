import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/duration_format.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/workout.dart';
import '../../shell/screens/main_shell.dart';
import '../../shell/widgets/menu_button.dart';
import '../../workouts/providers/exercise_provider.dart';
import '../../workouts/providers/workout_provider.dart';
import '../../workouts/widgets/exercise_artwork.dart';
import '../../workouts/workout_title.dart';

/// Historique par période. Les graphiques s'y ajouteront à l'étape 8.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = DateUtils.dateOnly(clock.now());
    final periods = {
      l10n.progressWeek: DateUtils.addDaysToDate(today, -6),
      l10n.progressMonth: DateUtils.addDaysToDate(today, -29),
      l10n.progressYear: DateUtils.addDaysToDate(today, -364),
    };
    return DefaultTabController(
      length: periods.length,
      child: Scaffold(
        appBar: AppBar(
          leading: const MenuButton(),
          title: Text(l10n.navProgress),
          bottom: TabBar(
            tabs: [for (final name in periods.keys) Tab(text: name)],
          ),
        ),
        body: TabBarView(
          children: [for (final from in periods.values) _History(from: from)],
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.from});

  final DateTime from;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<WorkoutProvider>();
    if (provider.state is ViewLoading) return const LoadingView();
    if (provider.state is ViewError) {
      return ErrorState(
        message: l10n.errorLoadWorkouts,
        onRetry: provider.retry,
      );
    }
    final workouts = provider.since(from);
    if (workouts.isEmpty) {
      return EmptyState(
        icon: Icons.insights_rounded,
        title: l10n.progressEmpty,
        message: l10n.progressEmptyHint,
        actionLabel: l10n.progressExplore,
        onAction: () => ShellScope.of(context).open(ShellTab.workouts),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      itemCount: workouts.length,
      itemBuilder: (_, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _WorkoutTile(workout: workouts[index]),
      ),
    );
  }
}

class _WorkoutTile extends StatelessWidget {
  const _WorkoutTile({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final catalog = context.watch<ExerciseProvider>().exercises;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(workout.startedAt.toLocal());
    final duration = formatDuration(Duration(seconds: workout.durationSeconds));
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: scheme.surfaceContainerHigh,
          foregroundColor: scheme.primary,
          child: Icon(categoryIcon(workout.category)),
        ),
        title: Text(workoutTitle(l10n, workout, catalog)),
        subtitle: Text(
          '$date\n$duration · ${l10n.unitKcal(workout.estimatedCalories)}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () => Navigator.of(context, rootNavigator: true).pushNamed(
          AppRoutes.workoutSummary,
          arguments: WorkoutSummaryArgs(workoutId: workout.id),
        ),
      ),
    );
  }
}
