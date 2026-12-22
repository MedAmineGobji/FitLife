import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../screens/main_shell.dart';

/// Ouvre le menu latéral depuis la barre d'un écran d'onglet.
class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.menuOpen,
    icon: const Icon(Icons.menu_rounded),
    onPressed: () => ShellScope.of(context).openDrawer(),
  );
}
