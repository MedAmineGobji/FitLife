import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/exercise.dart';
import '../providers/exercise_provider.dart';

/// Gère chargement, erreur et liste vide une fois pour tous les écrans.
class ExercisesBuilder extends StatelessWidget {
  const ExercisesBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Exercise> exercises) builder;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExerciseProvider>();
    final l10n = context.l10n;
    return switch (provider.state) {
      ViewLoading() => const Padding(
        padding: EdgeInsets.all(32),
        child: LoadingView(),
      ),
      ViewError() => ErrorState(
        message: l10n.errorLoadExercises,
        onRetry: provider.load,
      ),
      ViewEmpty() => EmptyState(
        icon: Icons.fitness_center_rounded,
        title: l10n.exercisesEmpty,
        message: l10n.errorLoadExercises,
        actionLabel: l10n.actionRetry,
        onAction: provider.load,
      ),
      ViewData(:final value) => builder(context, value),
    };
  }
}
