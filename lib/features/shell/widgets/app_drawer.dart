import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/fitlife_logo.dart';
import '../../coach/providers/coach_provider.dart';
import '../screens/main_shell.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.current});

  final ShellTab current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    Widget tab(ShellTab tab, IconData icon, String label) => _DrawerItem(
      icon: icon,
      label: label,
      selected: tab == current,
      onTap: () => ShellScope.of(context).open(tab),
    );
    Widget page(String route, IconData icon, String label) => _DrawerItem(
      icon: icon,
      label: label,
      onTap: () => Navigator.of(context).pushNamed(route),
    );

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          children: [
            const FitLifeLogo(size: 64),
            const SizedBox(height: 24),
            tab(ShellTab.home, Icons.home_rounded, l10n.navHome),
            tab(
              ShellTab.workouts,
              Icons.fitness_center_rounded,
              l10n.navWorkouts,
            ),
            tab(ShellTab.progress, Icons.insights_rounded, l10n.navProgress),
            page(AppRoutes.goals, Icons.flag_rounded, l10n.navGoals),
            page(
              AppRoutes.nutrition,
              Icons.restaurant_rounded,
              l10n.navNutrition,
            ),
            if (context.read<CoachProvider>().isSupported)
              page(
                AppRoutes.coach,
                Icons.auto_awesome_rounded,
                l10n.coachTitle,
              ),
            page(
              AppRoutes.notifications,
              Icons.notifications_rounded,
              l10n.navNotifications,
            ),
            const Divider(height: 24),
            tab(ShellTab.profile, Icons.person_rounded, l10n.navProfile),
            page(AppRoutes.settings, Icons.settings_rounded, l10n.navSettings),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: selected,
      selectedColor: scheme.onPrimaryContainer,
      selectedTileColor: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: () {
        Scaffold.of(context).closeDrawer();
        onTap();
      },
    );
  }
}
