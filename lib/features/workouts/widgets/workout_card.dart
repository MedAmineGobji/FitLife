import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/buttons.dart';
import '../../../data/models/exercise.dart';
import 'exercise_artwork.dart';

/// Grande carte de mise en avant d'un exercice (accueil).
class WorkoutCard extends StatelessWidget {
  const WorkoutCard({
    super.key,
    required this.exercise,
    required this.actionLabel,
    required this.onAction,
  });

  final Exercise exercise;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.surfaceDark,
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: SizedBox(
                  width: 150,
                  height: 130,
                  child: Icon(
                    categoryIcon(exercise.category),
                    size: 110,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeSuggestion,
                  style: text.bodyMedium?.copyWith(color: AppColors.mutedDark),
                ),
                const SizedBox(height: 4),
                // Laisse la place de l'icône à droite.
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 100),
                  child: Text(
                    l10n.exerciseText(exercise.nameKey),
                    style: text.headlineSmall?.copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.unitMinutes(exercise.durationMinutes)} · '
                  '${l10n.difficulty(exercise.difficulty)}',
                  style: text.bodyMedium?.copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: actionLabel, onPressed: onAction),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
