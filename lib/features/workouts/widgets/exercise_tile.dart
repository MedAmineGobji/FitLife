import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../data/models/exercise.dart';
import '../demo/demo_figure.dart';
import '../demo/exercise_demos.dart';
import 'exercise_artwork.dart';

class ExerciseTile extends StatelessWidget {
  const ExerciseTile({super.key, required this.exercise, this.animated = true});

  final Exercise exercise;

  /// `false` si le même exercice peut apparaître deux fois à l'écran.
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final demo = exerciseDemos[exercise.id];
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.exerciseDetails,
          arguments: ExerciseDetailsArgs(exerciseId: exercise.id),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              HeroMode(
                enabled: animated,
                child: Hero(
                  tag: 'exercise-${exercise.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox.square(
                      dimension: 64,
                      child: demo == null
                          ? ExerciseArtwork(category: exercise.category)
                          : DemoThumbnail(demo: demo),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.exerciseText(exercise.nameKey),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.muscle(exercise.muscleGroups.first)} · '
                      '${l10n.volume(exercise)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Icône directionnelle : inversée automatiquement en arabe.
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
