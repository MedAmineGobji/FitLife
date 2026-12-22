import 'package:material_ui/material_ui.dart';

/// Remplace le message en cours au lieu de les mettre en file d'attente.
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
