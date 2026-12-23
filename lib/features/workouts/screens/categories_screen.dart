import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/exercise.dart';
import '../../ads/ad_banner.dart';
import '../../shell/widgets/menu_button.dart';
import '../widgets/exercise_artwork.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/exercises_builder.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        title: Text(l10n.categoriesTitle),
      ),
      body: ExercisesBuilder(
        builder: (context, exercises) => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pagePadding,
            8,
            AppTheme.pagePadding,
            24,
          ),
          children: [
            for (var i = 0; i < ExerciseCategory.values.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final category
                        in ExerciseCategory.values.skip(i).take(2))
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: category.index.isOdd ? 6 : 0,
                            end: category.index.isEven ? 6 : 0,
                          ),
                          child: _CategoryCard(
                            category: category,
                            count: exercises
                                .where((item) => item.category == category)
                                .length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            SectionHeader(
              title: l10n.popularTitle,
              actionLabel: l10n.actionSeeAll,
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.exercises),
            ),
            for (final exercise in exercises.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ExerciseTile(exercise: exercise),
              ),
            const AdBanner(),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.count});

  final ExerciseCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.exercises,
          arguments: ExerciseListArgs(category: category),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: theme.colorScheme.surfaceContainerHigh,
                foregroundColor: theme.colorScheme.primary,
                child: Icon(categoryIcon(category), size: 32),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.category(category),
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              Text(
                l10n.exercisesCount(count),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
