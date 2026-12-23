import '../../l10n/app_localizations.dart';
import 'number_input.dart';

/// Validateurs de formulaires. `null` signifie que la valeur est valide.
class Validators {
  const Validators(this._l10n);

  final AppLocalizations _l10n;

  static final _email = RegExp(r'^[^@\s]+@[^@\s.]+(\.[^@\s.]+)+$');

  /// 40 caractères au plus : l'écran et les règles Firestore le supposent.
  String? name(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return _l10n.validationNameRequired;
    return name.length > 40 ? _l10n.validationNameTooLong : null;
  }

  /// Facultatifs. Mêmes limites que dans firestore.rules.
  String? height(String? value) =>
      _optionalNumber(value, 50, 260, _l10n.validationHeight);

  String? weight(String? value) =>
      _optionalNumber(value, 20, 400, _l10n.validationWeight);

  String? requiredWeight(String? value) =>
      (value ?? '').trim().isEmpty ? _l10n.validationWeight : weight(value);

  String? positiveInteger(String? value) {
    final number = parseDecimal(value ?? '');
    final valid =
        number != null &&
        number == number.roundToDouble() &&
        number >= 1 &&
        number <= 100000;
    return valid ? null : _l10n.validationPositiveInteger;
  }

  String? food(String? value) {
    final food = (value ?? '').trim();
    if (food.isEmpty) return _l10n.validationFoodRequired;
    return food.length > 80 ? _l10n.validationFoodTooLong : null;
  }

  String? calories(String? value) =>
      _requiredNumber(value, 1, 10000, _l10n.validationCalories);

  String? quantity(String? value) =>
      _requiredNumber(value, 0.01, 1000, _l10n.validationQuantity);

  String? grams(String? value) =>
      _requiredNumber(value, 1, 5000, _l10n.validationGrams);

  String? _requiredNumber(String? value, num min, num max, String message) =>
      (value ?? '').trim().isEmpty
      ? message
      : _optionalNumber(value, min, max, message);

  String? _optionalNumber(String? value, num min, num max, String message) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final number = parseDecimal(text);
    return number != null && number >= min && number <= max ? null : message;
  }

  String? email(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return _l10n.validationEmailRequired;
    return _email.hasMatch(email) ? null : _l10n.validationEmailInvalid;
  }

  /// Connexion : seule la présence est vérifiée.
  String? password(String? value) =>
      (value ?? '').isEmpty ? _l10n.validationPasswordRequired : null;

  /// Inscription : 8 caractères, au moins une lettre et un chiffre.
  String? newPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return _l10n.validationPasswordRequired;
    final strong =
        password.length >= 8 &&
        password.contains(RegExp(r'\p{L}', unicode: true)) &&
        password.contains(RegExp(r'\p{N}', unicode: true));
    return strong ? null : _l10n.validationPasswordWeak;
  }

  String? confirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) return _l10n.validationPasswordRequired;
    return value == password ? null : _l10n.validationPasswordMismatch;
  }
}
