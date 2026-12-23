import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/save_feedback.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/nutrition_entry.dart';
import '../meal_icon.dart';
import '../providers/nutrition_provider.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<NutritionProvider>();
    void add() => Navigator.of(context).pushNamed(AppRoutes.nutritionForm);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navNutrition)),
      floatingActionButton: provider.state is ViewData
          ? FloatingActionButton.extended(
              onPressed: add,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.nutritionAdd),
            )
          : null,
      body: Column(
        children: [
          const _DayPicker(),
          Expanded(
            child: switch (provider.state) {
              ViewLoading() => const LoadingView(),
              ViewError() => ErrorState(
                message: l10n.errorLoadNutrition,
                onRetry: provider.retry,
              ),
              ViewEmpty() => EmptyState(
                icon: Icons.restaurant_rounded,
                title: l10n.nutritionEmpty,
                message: l10n.nutritionEmptyHint,
                actionLabel: l10n.nutritionAdd,
                onAction: add,
              ),
              ViewData() => const _DayView(),
            },
          ),
        ],
      ),
    );
  }
}

class _DayPicker extends StatelessWidget {
  const _DayPicker();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<NutritionProvider>();
    final day = provider.day;
    final today = DateUtils.dateOnly(clock.now());
    void move(int days) =>
        provider.showDay(DateTime(day.year, day.month, day.day + days));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // Flèches directionnelles : inversées automatiquement en arabe.
          IconButton(
            tooltip: l10n.nutritionPreviousDay,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => move(-1),
          ),
          Expanded(
            child: TextButton.icon(
              icon: const Icon(Icons.event_rounded, size: 18),
              label: Text(
                provider.isToday
                    ? l10n.nutritionToday
                    : MaterialLocalizations.of(context).formatMediumDate(day),
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: DateTime(today.year - 1, today.month, today.day),
                  lastDate: today,
                );
                if (picked != null) provider.showDay(picked);
              },
            ),
          ),
          IconButton(
            tooltip: l10n.nutritionNextDay,
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
            onPressed: provider.isToday ? null : () => move(1),
          ),
        ],
      ),
    );
  }
}

class _DayView extends StatelessWidget {
  const _DayView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final provider = context.watch<NutritionProvider>();
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pagePadding,
        8,
        AppTheme.pagePadding,
        96,
      ),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.nutritionTotal, style: muted),
                      const SizedBox(height: 4),
                      Text(
                        l10n.unitKcal(provider.totalCalories),
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.nutritionReference(
                          NutritionProvider.dailyReference,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ProgressRing(
                  value:
                      provider.totalCalories / NutritionProvider.dailyReference,
                ),
              ],
            ),
          ),
        ),
        for (final meal in MealType.values)
          if (provider.of(meal) case final entries when entries.isNotEmpty) ...[
            SectionHeader(title: l10n.meal(meal)),
            Card(
              child: Column(
                children: [
                  for (final entry in entries) _EntryTile(entry: entry),
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final NutritionEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    void edit() => Navigator.of(context).pushNamed(
      AppRoutes.nutritionForm,
      arguments: NutritionFormArgs(entryId: entry.id),
    );
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      leading: Icon(mealIcon(entry.mealType), color: theme.colorScheme.primary),
      title: Text(entry.foodName),
      subtitle: Text(
        '${l10n.unitKcal(entry.calories)} · ${l10n.portions(entry.quantity)}',
      ),
      onTap: edit,
      trailing: PopupMenuButton<VoidCallback>(
        tooltip: l10n.actionMore,
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          PopupMenuItem(value: edit, child: Text(l10n.actionEdit)),
          PopupMenuItem(
            value: () => _delete(context),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final provider = context.read<NutritionProvider>();
    final l10n = context.l10n;
    if (!await confirmDelete(context, l10n.nutritionDeleteTitle)) return;
    if (!context.mounted) return;
    await runSave(
      context,
      () => provider.delete(entry),
      success: l10n.nutritionDeleted,
    );
  }
}
