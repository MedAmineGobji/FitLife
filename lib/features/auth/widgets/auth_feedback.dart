import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/widgets/messages.dart';
import '../../../data/repositories/auth_repository.dart';

/// Affiche la cause d'un échec, sauf si l'utilisateur a lui-même annulé.
void showAuthFailure(BuildContext context, AuthFailure? failure) {
  final l10n = context.l10n;
  final message = switch (failure) {
    null || AuthFailure.cancelled => null,
    AuthFailure.invalidCredentials => l10n.authInvalidCredentials,
    AuthFailure.emailInUse => l10n.authEmailInUse,
    AuthFailure.weakPassword => l10n.validationPasswordWeak,
    AuthFailure.invalidEmail => l10n.validationEmailInvalid,
    AuthFailure.accountDisabled => l10n.authAccountDisabled,
    AuthFailure.accountExistsWithOtherMethod => l10n.authOtherMethod,
    AuthFailure.tooManyRequests => l10n.authTooManyRequests,
    AuthFailure.offline => l10n.errorOffline,
    AuthFailure.googleNotConfigured => l10n.authGoogleNotConfigured,
    AuthFailure.notConfigured => l10n.authNotConfigured,
    AuthFailure.unknown => l10n.errorUnknown,
  };
  if (message != null) showMessage(context, message);
}
