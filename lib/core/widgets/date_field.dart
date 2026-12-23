import 'package:material_ui/material_ui.dart';

/// Champ de date dans un formulaire, avec calendrier dans la langue choisie.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final DateTime value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final String? Function(DateTime date)? validator;

  Future<void> _pick(
    BuildContext context,
    FormFieldState<DateTime> field,
  ) async {
    final initial = value.isBefore(firstDate) ? firstDate : value;
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(lastDate) ? lastDate : initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date == null || !context.mounted) return;
    field.didChange(date);
    onChanged(date);
  }

  @override
  Widget build(BuildContext context) => FormField<DateTime>(
    initialValue: value,
    validator: (date) => validator?.call(date!),
    builder: (field) => Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _pick(context, field),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.event_rounded),
            errorText: field.errorText,
          ),
          child: Text(MaterialLocalizations.of(context).formatShortDate(value)),
        ),
      ),
    ),
  );
}
