import 'package:material_ui/material_ui.dart';

import '../../data/repositories/data_exception.dart';
import '../../data/repositories/user_record_repository.dart';
import '../localization/l10n_extensions.dart';
import '../widgets/messages.dart';

/// Exécute une écriture et affiche son résultat. Renvoie `false` si elle
/// échoue ; hors ligne, la donnée est gardée et compte comme réussie.
Future<bool> runSave(
  BuildContext context,
  Future<SaveResult> Function() write, {
  required String success,
}) async {
  final l10n = context.l10n;
  try {
    final result = await write();
    if (context.mounted) {
      showMessage(
        context,
        result == SaveResult.saved ? success : l10n.savedOffline,
      );
    }
    return true;
  } on DataException catch (error) {
    debugPrint('$error');
    if (context.mounted) showMessage(context, l10n.dataFailure(error.failure));
    return false;
  }
}

/// `true` si l'utilisateur confirme la suppression.
Future<bool> confirmDelete(BuildContext context, String title) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.actionDelete),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
