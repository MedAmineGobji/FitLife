import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../shell/screens/main_shell.dart';
import '../../shell/widgets/menu_button.dart';

/// Les informations modifiables du profil arrivent avec les comptes (étape 5).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    Widget item(IconData icon, String label, VoidCallback onTap) => ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      onTap: onTap,
    );
    void push(String route) =>
        Navigator.of(context, rootNavigator: true).pushNamed(route);

    return Scaffold(
      appBar: AppBar(leading: const MenuButton(), title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        children: [
          CircleAvatar(
            radius: 46,
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            child: const Icon(Icons.person_rounded, size: 52),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.demoUser,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Text(
            l10n.demoBadge,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          Card(
            child: Column(
              children: [
                item(
                  Icons.insights_rounded,
                  l10n.navProgress,
                  () => ShellScope.of(context).open(ShellTab.progress),
                ),
                item(
                  Icons.flag_rounded,
                  l10n.navGoals,
                  () => push(AppRoutes.goals),
                ),
                item(
                  Icons.settings_rounded,
                  l10n.navSettings,
                  () => push(AppRoutes.settings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
