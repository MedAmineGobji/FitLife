import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/exercise.dart';
import '../demo/exercise_demo_view.dart';
import '../demo/exercise_demos.dart';
import '../demo/exercise_guides.dart';
import '../widgets/exercise_artwork.dart';
import '../widgets/exercises_builder.dart';

class ExerciseDetailsScreen extends StatelessWidget {
  const ExerciseDetailsScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: ExercisesBuilder(
      builder: (context, exercises) {
        for (final exercise in exercises) {
          if (exercise.id == exerciseId) return _Details(exercise: exercise);
        }
        return ErrorState(message: context.l10n.errorExerciseNotFound);
      },
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final demo = exerciseDemos[exercise.id];
    final guide = l10n.exerciseGuide(exercise.id);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.pagePadding,
            ),
            children: [
              Text(
                l10n.exerciseText(exercise.nameKey),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Tag(l10n.category(exercise.category)),
                  _Tag(l10n.difficulty(exercise.difficulty)),
                ],
              ),
              const SizedBox(height: 20),
              if (demo != null && guide != null)
                ExerciseDemoView(
                  demo: demo,
                  guide: guide,
                  heroTag: 'exercise-${exercise.id}',
                )
              else ...[
                Hero(
                  tag: 'exercise-${exercise.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    child: SizedBox(
                      height: 200,
                      child: ExerciseArtwork(
                        category: exercise.category,
                        iconSize: 96,
                      ),
                    ),
                  ),
                ),
                SectionHeader(title: l10n.detailsHowTo),
                Text(
                  l10n.exerciseText(exercise.descriptionKey),
                  style: theme.textTheme.bodyLarge,
                ),
              ],
              const SizedBox(height: 20),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.repeat_rounded,
                        value: l10n.volume(exercise),
                        label: l10n.detailsVolume,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.timer_outlined,
                        value: l10n.unitMinutes(exercise.durationMinutes),
                        label: l10n.detailsDuration,
                      ),
                    ),
                  ],
                ),
              ),
              SectionHeader(title: l10n.detailsMuscles),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final muscle in exercise.muscleGroups)
                    _Tag(l10n.muscle(muscle)),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                l10n.detailsDisclaimer,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: PrimaryButton(
            label: l10n.detailsStart,
            icon: Icons.play_arrow_rounded,
            onPressed: () =>
                Navigator.of(context, rootNavigator: true).pushNamed(
                  AppRoutes.activeWorkout,
                  arguments: ActiveWorkoutArgs(exerciseIds: [exercise.id]),
                ),
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: theme.textTheme.labelLarge),
    );
  }
}
