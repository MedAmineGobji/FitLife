import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_input.dart';
import '../../../core/utils/save_feedback.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/goal.dart';
import '../providers/goals_provider.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<GoalsProvider>();
    void create() => Navigator.of(context).pushNamed(AppRoutes.goalForm);
    final empty = EmptyState(
      icon: Icons.flag_rounded,
      title: l10n.goalsEmpty,
      message: l10n.goalsEmptyHint,
      actionLabel: l10n.goalsAdd,
      onAction: create,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navGoals)),
      floatingActionButton: provider.state is ViewData
          ? FloatingActionButton.extended(
              onPressed: create,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.goalsAdd),
            )
          : null,
      body: switch (provider.state) {
        ViewLoading() => const LoadingView(),
        ViewError() => ErrorState(
          message: l10n.errorLoadGoals,
          onRetry: provider.retry,
        ),
        ViewEmpty() => empty,
        ViewData() => ListView(
          // Place pour le bouton flottant sous la dernière carte.
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pagePadding,
            8,
            AppTheme.pagePadding,
            96,
          ),
          children: [
            for (final goal in provider.active) _GoalCard(goal: goal),
            if (provider.completed.isNotEmpty) ...[
              SectionHeader(title: l10n.goalsCompleted),
              for (final goal in provider.completed) _GoalCard(goal: goal),
            ],
          ],
        ),
      },
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final done = goal.status == GoalStatus.completed;
    final late =
        !done &&
        DateUtils.dateOnly(goal.deadline.toLocal())
            .isBefore(DateUtils.dateOnly(clock.now()));
    final date = MaterialLocalizations.of(context)
        .formatShortDate(goal.deadline.toLocal());
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    void edit() => Navigator.of(
      context,
    ).pushNamed(AppRoutes.goalForm, arguments: GoalFormArgs(goalId: goal.id));

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProgressRing(value: goal.progress, size: 76),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.goalTitle(goal),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.goalStatus(goal), style: muted),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : late
                                  ? Icons.warning_amber_rounded
                                  : Icons.event_rounded,
                              size: 16,
                              color: done
                                  ? theme.colorScheme.primary
                                  : late
                                  ? theme.colorScheme.error
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                done
                                    ? l10n.goalDone
                                    : late
                                    ? l10n.goalLate(date)
                                    : l10n.goalUntil(date),
                                style: muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<VoidCallback>(
                    tooltip: l10n.actionMore,
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      if (!done)
                        PopupMenuItem(
                          value: edit,
                          child: Text(l10n.actionEdit),
                        ),
                      PopupMenuItem(
                        value: () => _delete(context),
                        child: Text(l10n.actionDelete),
                      ),
                    ],
                  ),
                ],
              ),
              if (!done && goal.type == GoalType.weight)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12, end: 12),
                  child: OutlinedButton.icon(
                    onPressed: () => _updateWeight(context),
                    icon: const Icon(Icons.monitor_weight_outlined),
                    label: Text(l10n.goalUpdateWeight),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final provider = context.read<GoalsProvider>();
    final l10n = context.l10n;
    if (!await confirmDelete(context, l10n.goalDeleteTitle)) return;
    if (!context.mounted) return;
    await runSave(
      context,
      () => provider.delete(goal),
      success: l10n.goalDeleted,
    );
  }

  Future<void> _updateWeight(BuildContext context) async {
    final provider = context.read<GoalsProvider>();
    final weight = await showDialog<double>(
      context: context,
      builder: (_) => _WeightDialog(initial: goal.currentValue),
    );
    if (weight == null || !context.mounted) return;
    await runSave(
      context,
      () => provider.updateValue(goal, weight),
      success: context.l10n.goalSaved,
    );
  }
}

class _WeightDialog extends StatefulWidget {
  const _WeightDialog({required this.initial});

  final double initial;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _weight = TextEditingController(
    text: formatDecimal(widget.initial),
  );

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(parseDecimal(_weight.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.goalUpdateWeight),
      content: Form(
        key: _formKey,
        child: AppTextField(
          label: l10n.fieldWeight,
          icon: Icons.monitor_weight_outlined,
          controller: _weight,
          validator: Validators(l10n).requiredWeight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          onSubmitted: _submit,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.actionSave)),
      ],
    );
  }
}
