import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/exercise.dart';

IconData categoryIcon(ExerciseCategory category) => switch (category) {
  ExerciseCategory.strength => Icons.fitness_center_rounded,
  ExerciseCategory.cardio => Icons.directions_run_rounded,
  ExerciseCategory.yoga => Icons.self_improvement_rounded,
  ExerciseCategory.stretching => Icons.accessibility_new_rounded,
};

/// Visuel d'un exercice. Illustration provisoire en attendant des photos
/// libres de droits (étape 6) ; aucun lien d'image aléatoire n'est utilisé.
class ExerciseArtwork extends StatelessWidget {
  const ExerciseArtwork({
    super.key,
    required this.category,
    this.iconSize = 30,
  });

  final ExerciseCategory category;
  final double iconSize;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primaryDark, AppColors.surfaceDark],
      ),
    ),
    child: Center(
      child: Icon(
        categoryIcon(category),
        size: iconSize,
        color: AppColors.primary,
      ),
    ),
  );
}
