import '../../l10n/app_localizations.dart';

/// Validateurs de formulaires. `null` signifie que la valeur est valide.
class Validators {
  const Validators(this._l10n);

  final AppLocalizations _l10n;

  static final _email = RegExp(r'^[^@\s]+@[^@\s.]+(\.[^@\s.]+)+$');

  String? name(String? value) =>
      (value ?? '').trim().isEmpty ? _l10n.validationNameRequired : null;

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
