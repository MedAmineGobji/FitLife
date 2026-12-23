import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/duration_format.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/workout.dart';
import '../../shell/screens/main_shell.dart';
import '../../shell/widgets/menu_button.dart';
import '../../workouts/providers/exercise_provider.dart';
import '../../workouts/providers/workout_provider.dart';
import '../../workouts/widgets/exercise_artwork.dart';
import '../../workouts/workout_title.dart';
import '../progress_period.dart';
import '../widgets/progress_chart.dart';

/// Bilan, graphique et historique par période.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final periods = {
      ProgressPeriod.week: l10n.progressWeek,
      ProgressPeriod.month: l10n.progressMonth,
      ProgressPeriod.year: l10n.progressYear,
    };
    return DefaultTabController(
      length: periods.length,
      child: Scaffold(
        appBar: AppBar(
          leading: const MenuButton(),
          title: Text(l10n.navProgress),
          bottom: TabBar(
            tabs: [for (final name in periods.values) Tab(text: name)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final period in periods.keys) _PeriodView(period: period),
          ],
        ),
      ),
    );
  }
}

class _PeriodView extends StatefulWidget {
  const _PeriodView({required this.period});

  final ProgressPeriod period;

  @override
  State<_PeriodView> createState() => _PeriodViewState();
}

class _PeriodViewState extends State<_PeriodView>
    with AutomaticKeepAliveClientMixin {
  ProgressMetric _metric = ProgressMetric.minutes;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final provider = context.watch<WorkoutProvider>();
    if (provider.state is ViewLoading) return const LoadingView();
    if (provider.state is ViewError) {
      return ErrorState(
        message: l10n.errorLoadWorkouts,
        onRetry: provider.retry,
      );
    }
    final buckets = progressBuckets(
      widget.period,
      provider.workouts,
      clock.now(),
    );
    final workouts = provider.since(buckets.first.start);
    if (workouts.isEmpty) {
      return EmptyState(
        icon: Icons.insights_rounded,
        title: l10n.progressEmpty,
        message: l10n.progressEmptyHint,
        actionLabel: l10n.progressExplore,
        onAction: () => ShellScope.of(context).open(ShellTab.workouts),
      );
    }
    final stats = WorkoutStats.of(workouts);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.check_circle_outline_rounded,
                  value: '${stats.sessions}',
                  label: l10n.statWorkouts,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.timer_outlined,
                  value: formatDuration(stats.duration),
                  label: l10n.summaryDuration,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<ProgressMetric>(
                  segments: [
                    ButtonSegment(
                      value: ProgressMetric.minutes,
                      label: Text(l10n.progressMinutes),
                    ),
                    ButtonSegment(
                      value: ProgressMetric.calories,
                      label: Text(l10n.progressCalories),
                    ),
                  ],
                  selected: {_metric},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      setState(() => _metric = selection.first),
                ),
                const SizedBox(height: 16),
                ProgressChart(
                  period: widget.period,
                  buckets: buckets,
                  metric: _metric,
                ),
              ],
            ),
          ),
        ),
        SectionHeader(title: l10n.progressHistory),
      ],
    );
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      itemCount: workouts.length + 1,
      itemBuilder: (_, index) => index == 0
          ? header
          : Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _WorkoutTile(workout: workouts[index - 1]),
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
