import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_input.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/food.dart';
import '../../../data/repositories/food_repository.dart';
import '../../../data/services/food_api.dart';

/// Aliment et quantité choisis, rendus au formulaire.
class FoodSelection {
  const FoodSelection(this.food, this.grams);

  final Food food;
  final double grams;
}

/// Recherche dans l'API Open Food Facts. Se ferme avec un [FoodSelection].
class FoodSearchScreen extends StatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final _query = TextEditingController();
  Future<FoodSearchResult>? _results;
  String? _hint;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _results ??= _common();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String get _language => Localizations.localeOf(context).languageCode;

  /// Avant toute recherche : les aliments courants, sans réseau.
  Future<FoodSearchResult> _common() async =>
      FoodSearchResult(await context.read<FoodRepository>().common(_language));

  bool _searched = false;

  void _search() {
    final query = _query.text.trim();
    if (query.length < FoodRepository.minimumLength) {
      setState(() => _hint = context.l10n.foodSearchTooShort);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _hint = null;
      _searched = true;
      // `ignore` : un échec arrivé avant l'affichage n'est pas une erreur
      // perdue, le FutureBuilder le montrera.
      _results = context.read<FoodRepository>().search(query, _language)
        ..ignore();
    });
  }

  Future<void> _choose(Food food) async {
    final grams = await showDialog<double>(
      context: context,
      builder: (_) => _GramsDialog(food: food),
    );
    if (grams == null || !mounted) return;
    Navigator.of(context).pop(FoodSelection(food, grams));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.foodSearchTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              0,
              AppTheme.pagePadding,
              12,
            ),
            child: TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: l10n.foodSearchHint,
                errorText: _hint,
                suffixIcon: IconButton(
                  tooltip: l10n.foodSearchTitle,
                  icon: const Icon(Icons.search_rounded),
                  onPressed: _search,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  return ErrorState(
                    message: l10n.foodFailure(
                      error is FoodApiException
                          ? error.failure
                          : FoodFailure.unavailable,
                    ),
                    onRetry: _search,
                  );
                }
                final result = snapshot.data!;
                if (result.foods.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: l10n.foodSearchEmpty,
                    message: l10n.foodSearchEmptyHint,
                  );
                }
                return _Results(
                  result: result,
                  online: _searched && result.failure == null,
                  searched: _searched,
                  onChoose: _choose,
                  onRetry: _search,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.result,
    required this.online,
    required this.searched,
    required this.onChoose,
    required this.onRetry,
  });

  final FoodSearchResult result;
  final bool online;
  final bool searched;
  final ValueChanged<Food> onChoose;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final failure = result.failure;
    final header = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: failure != null
          ? Row(
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  color: theme.colorScheme.tertiary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${l10n.foodFailure(failure)} ${l10n.foodOfflineResults}',
                  ),
                ),
                TextButton(onPressed: onRetry, child: Text(l10n.actionRetry)),
              ],
            )
          // Mention de la source, exigée par la licence.
          : Text(online ? l10n.foodSource : l10n.foodCommon, style: muted),
    );
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pagePadding,
        0,
        AppTheme.pagePadding,
        20,
      ),
      itemCount: result.foods.length + 1,
      itemBuilder: (_, index) {
        if (index == 0) return header;
        final food = result.foods[index - 1];
        final energy = l10n.foodPer100g(food.kcalPer100g.round());
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              leading: Icon(
                Icons.restaurant_rounded,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                food.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                food.brand == null ? energy : '${food.brand} · $energy',
              ),
              trailing: const Icon(Icons.add_rounded),
              onTap: () => onChoose(food),
            ),
          ),
        );
      },
    );
  }
}

class _GramsDialog extends StatefulWidget {
  const _GramsDialog({required this.food});

  final Food food;

  @override
  State<_GramsDialog> createState() => _GramsDialogState();
}

class _GramsDialogState extends State<_GramsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _grams = TextEditingController(text: '100');

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(parseDecimal(_grams.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.food.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: l10n.fieldGrams,
              icon: Icons.scale_outlined,
              controller: _grams,
              validator: Validators(l10n).grams,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder(
              valueListenable: _grams,
              builder: (context, value, _) {
                final grams = parseDecimal(value.text) ?? 0;
                return Text(
                  l10n.unitKcal(widget.food.caloriesFor(grams)),
                  style: Theme.of(context).textTheme.titleLarge,
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.actionChoose)),
      ],
    );
  }
}
