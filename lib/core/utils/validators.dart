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
