import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_input.dart';
import '../../../core/utils/save_feedback.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/date_field.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/goal.dart';
import '../../profile/providers/profile_provider.dart';
import '../goal_progress.dart';
import '../providers/goals_provider.dart';

/// Création, ou modification si [goalId] est fourni.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, this.goalId});

  final String? goalId;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Goal? _goal = widget.goalId == null
      ? null
      : context.read<GoalsProvider>().byId(widget.goalId!);
  late final _profile = context.read<ProfileProvider>().profile;
  late GoalType _type = _goal?.type ?? GoalType.workouts;
  late final _weight = TextEditingController(
    text: formatDecimal(
      _goal?.type == GoalType.weight ? _goal?.currentValue : _profile?.weightKg,
    ),
  );
  late final _target = TextEditingController(
    text: formatDecimal(_goal?.targetValue),
  );
  late DateTime _deadline =
      _goal?.deadline.toLocal() ??
      DateUtils.addDaysToDate(DateUtils.dateOnly(clock.now()), 30);
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Champs créés dès maintenant : dispose() ne peut plus lire les providers.
    _weight;
    _target;
  }

  @override
  void dispose() {
    _weight.dispose();
    _target.dispose();
    super.dispose();
  }

  String? _validateTarget(String? value) {
    final l10n = context.l10n;
    final validators = Validators(l10n);
    if (_type != GoalType.weight) return validators.positiveInteger(value);
    final error = validators.requiredWeight(value);
    if (error != null) return error;
    final target = parseDecimal(value!)!;
    final current = parseDecimal(_weight.text);
    final start = _goal?.startValue ?? current;
    if (target == start || target == current) return l10n.validationGoalSame;
    if (start != null &&
        target < start &&
        isTooLowForHeight(target, _profile?.heightCm)) {
      return l10n.validationGoalTooLow;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final provider = context.read<GoalsProvider>();
    final isWeight = _type == GoalType.weight;
    final current = isWeight ? parseDecimal(_weight.text)! : 0.0;
    final target = parseDecimal(_target.text)!;
    final previous = _goal;
    final goal = previous == null
        ? Goal(
            id: provider.newId(),
            userId: provider.userId,
            type: _type,
            startValue: current,
            targetValue: target,
            currentValue: current,
            deadline: _deadline,
            status: GoalStatus.active,
            createdAt: clock.now(),
          )
        : withCurrentValue(
            previous.copyWith(targetValue: target, deadline: _deadline),
            isWeight ? current : previous.currentValue,
          );
    setState(() => _saving = true);
    final saved = await runSave(
      context,
      () => provider.save(goal),
      success: context.l10n.goalSaved,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = Validators(l10n);
    final today = DateUtils.dateOnly(clock.now());
    const number = TextInputType.numberWithOptions(decimal: true);
    if (widget.goalId != null && _goal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(message: l10n.errorGoalNotFound),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_goal == null ? l10n.goalsAdd : l10n.goalEdit),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: [
            DropdownButtonFormField<GoalType>(
              initialValue: _type,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.fieldGoalType,
                prefixIcon: const Icon(Icons.flag_outlined),
              ),
              items: [
                for (final type in GoalType.values)
                  DropdownMenuItem(
                    value: type,
                    child: Text(l10n.goalType(type)),
                  ),
              ],
              // Le type est fixe : l'avancement n'aurait plus de sens.
              onChanged: _goal != null
                  ? null
                  : (type) => setState(() {
                      _type = type!;
                      _target.clear();
                    }),
            ),
            const SizedBox(height: 14),
            if (_type == GoalType.weight) ...[
              AppTextField(
                label: l10n.fieldCurrentWeight,
                icon: Icons.monitor_weight_outlined,
                controller: _weight,
                validator: validators.requiredWeight,
                keyboardType: number,
              ),
              const SizedBox(height: 14),
            ],
            AppTextField(
              // Une clé par type : l'erreur du type précédent disparaît.
              key: ValueKey(_type),
              label: switch (_type) {
                GoalType.weight => l10n.fieldTargetWeight,
                GoalType.workouts => l10n.fieldTargetWorkouts,
                GoalType.activeMinutes => l10n.fieldTargetMinutes,
              },
              icon: Icons.track_changes_rounded,
              controller: _target,
              validator: _validateTarget,
              keyboardType: number,
              textInputAction: TextInputAction.done,
              onSubmitted: _save,
            ),
            const SizedBox(height: 14),
            DateField(
              label: l10n.fieldDeadline,
              value: _deadline,
              firstDate: today,
              lastDate: DateTime(today.year + 2, today.month, today.day),
              validator: (date) =>
                  date.isBefore(today) ? l10n.validationDeadline : null,
              onChanged: (date) => setState(() => _deadline = date),
            ),
            const SizedBox(height: 16),
            Text(
              _type == GoalType.weight
                  ? l10n.detailsDisclaimer
                  : l10n.goalAutomaticHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: l10n.actionSave,
              onPressed: _save,
              isLoading: _saving,
            ),
          ],
        ),
      ),
    );
  }
}
