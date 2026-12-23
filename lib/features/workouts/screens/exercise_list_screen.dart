import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/search_text.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/exercise.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/exercises_builder.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key, this.initialCategory});

  final ExerciseCategory? initialCategory;

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  final _search = TextEditingController();
  late ExerciseCategory? _category = widget.initialCategory;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Exercise> _filter(List<Exercise> exercises) {
    final query = searchKey(_search.text);
    final l10n = context.l10n;
    return [
      for (final exercise in exercises)
        if ((_category == null || exercise.category == _category) &&
            searchKey(l10n.exerciseText(exercise.nameKey)).contains(query))
          exercise,
    ];
  }

  void _clear() => setState(() {
    _search.clear();
    _category = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exercisesTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.pagePadding,
            ),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.exercisesSearch,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.pagePadding,
              vertical: 14,
            ),
            child: Row(
              spacing: 8,
              children: [
                for (final category in [null, ...ExerciseCategory.values])
                  _FilterPill(
                    label: category == null
                        ? l10n.categoryAll
                        : l10n.category(category),
                    selected: category == _category,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ExercisesBuilder(
              builder: (context, all) {
                final exercises = _filter(all);
                if (exercises.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: l10n.exercisesEmpty,
                    message: l10n.exercisesEmptyHint,
                    actionLabel: l10n.exercisesClear,
                    onAction: _clear,
                  );
                }
                final list = ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pagePadding,
                    0,
                    AppTheme.pagePadding,
                    12,
                  ),
                  itemCount: exercises.length,
                  itemBuilder: (_, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ExerciseTile(exercise: exercises[index]),
                  ),
                );
                final category = _category;
                if (category == null) return list;
                // Une catégorie choisie peut se faire en une seule séance.
                return Column(
                  children: [
                    Expanded(child: list),
                    Padding(
                      padding: const EdgeInsets.all(AppTheme.pagePadding),
                      child: PrimaryButton(
                        label: l10n.workoutStartAll(exercises.length),
                        icon: Icons.play_arrow_rounded,
                        onPressed: () =>
                            Navigator.of(
                              context,
                              rootNavigator: true,
                            ).pushNamed(
                              AppRoutes.activeWorkout,
                              arguments: ActiveWorkoutArgs(
                                exerciseIds: [
                                  for (final exercise in exercises) exercise.id,
                                ],
                              ),
                            ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
