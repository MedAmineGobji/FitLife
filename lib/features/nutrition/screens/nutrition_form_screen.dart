import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_input.dart';
import '../../../core/utils/save_feedback.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/nutrition_entry.dart';
import '../meal_icon.dart';
import '../providers/nutrition_provider.dart';
import 'food_search_screen.dart';

/// Ajout d'un aliment, ou modification si [entryId] est fourni.
class NutritionFormScreen extends StatefulWidget {
  const NutritionFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  State<NutritionFormScreen> createState() => _NutritionFormScreenState();
}

class _NutritionFormScreenState extends State<NutritionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final NutritionEntry? _entry = widget.entryId == null
      ? null
      : context.read<NutritionProvider>().byId(widget.entryId!);
  late MealType _meal = _entry?.mealType ?? _suggestedMeal();
  late final _food = TextEditingController(text: _entry?.foodName);
  late final _calories = TextEditingController(
    text: formatDecimal(_entry?.calories.toDouble()),
  );
  late final _quantity = TextEditingController(
    text: formatDecimal(_entry?.quantity ?? 1),
  );
  bool _saving = false;

  MealType _suggestedMeal() =>
      switch (context.read<NutritionProvider>().newEntryTime.hour) {
        < 11 => MealType.breakfast,
        < 15 => MealType.lunch,
        < 18 => MealType.snack,
        _ => MealType.dinner,
      };

  @override
  void initState() {
    super.initState();
    // Champs créés dès maintenant : dispose() ne peut plus lire les providers.
    _food;
    _calories;
    _quantity;
  }

  @override
  void dispose() {
    _food.dispose();
    _calories.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _searchFood() async {
    final selection = await Navigator.of(context)
        .pushNamed<FoodSelection>(AppRoutes.foodSearch);
    if (selection == null || !mounted) return;
    final weight = context.l10n.unitGrams(selection.grams);
    // Limite du champ : le nom est raccourci, jamais la quantité.
    final name = String.fromCharCodes(selection.food.name.runes.take(60));
    setState(() {
      _food.text = '$name ($weight)';
      _calories.text = '${selection.food.caloriesFor(selection.grams)}';
      _quantity.text = '1';
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final provider = context.read<NutritionProvider>();
    final entry = NutritionEntry(
      id: _entry?.id ?? provider.newId(),
      userId: provider.userId,
      mealType: _meal,
      foodName: _food.text.trim(),
      calories: parseDecimal(_calories.text)!.round(),
      quantity: parseDecimal(_quantity.text)!,
      consumedAt: _entry?.consumedAt ?? provider.newEntryTime,
    );
    setState(() => _saving = true);
    final saved = await runSave(
      context,
      () => provider.save(entry),
      success: context.l10n.nutritionSaved,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = Validators(l10n);
    if (widget.entryId != null && _entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(message: l10n.errorEntryNotFound),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_entry == null ? l10n.nutritionAdd : l10n.nutritionEdit),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: [
            DropdownButtonFormField<MealType>(
              initialValue: _meal,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.fieldMeal,
                prefixIcon: Icon(mealIcon(_meal)),
              ),
              items: [
                for (final meal in MealType.values)
                  DropdownMenuItem(value: meal, child: Text(l10n.meal(meal))),
              ],
              onChanged: (meal) => setState(() => _meal = meal!),
            ),
            const SizedBox(height: 14),
            SecondaryButton(
              label: l10n.foodSearchTitle,
              icon: Icons.search_rounded,
              onPressed: _searchFood,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: l10n.fieldFood,
              icon: Icons.restaurant_menu_rounded,
              controller: _food,
              validator: validators.food,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: l10n.fieldCalories,
              icon: Icons.local_fire_department_outlined,
              controller: _calories,
              validator: validators.calories,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: l10n.fieldQuantity,
              icon: Icons.scale_outlined,
              controller: _quantity,
              validator: validators.quantity,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: _save,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.nutritionCaloriesHint,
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
