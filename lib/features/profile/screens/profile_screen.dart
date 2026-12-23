import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/providers/auth_provider.dart';
import '../../shell/screens/main_shell.dart';
import '../../shell/widgets/menu_button.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ProfileProvider>();
    final profile = provider.profile;
    final height = profile?.heightCm;
    final weight = profile?.weightKg;

    Widget item(IconData icon, String label, VoidCallback onTap) => ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      onTap: onTap,
    );
    void push(String route) =>
        Navigator.of(context, rootNavigator: true).pushNamed(route);

    Widget body() {
      if (provider.state is ViewLoading) return const LoadingView();
      if (provider.state is ViewError) {
        return ErrorState(
          message: l10n.errorLoadProfile,
          onRetry: provider.retry,
        );
      }
      return ListView(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        children: [
          Center(child: _Avatar(name: profile?.displayName)),
          const SizedBox(height: 14),
          Text(
            profile?.displayName ?? l10n.demoUser,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Text(
            profile?.email ?? l10n.demoBadge,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          if (profile != null) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.height_rounded,
                      value: height == null ? '—' : l10n.unitCm(height),
                      label: l10n.profileHeight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.monitor_weight_outlined,
                      value: weight == null ? '—' : l10n.unitKg(weight),
                      label: l10n.profileWeight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: l10n.profileEdit,
              icon: Icons.edit_outlined,
              onPressed: () => push(AppRoutes.editProfile),
            ),
          ] else
            PrimaryButton(
              label: l10n.loginCreate,
              icon: Icons.person_add_alt_1_rounded,
              onPressed: auth.signOut,
            ),
          const SizedBox(height: 24),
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
      );
    }

    return Scaffold(
      appBar: AppBar(leading: const MenuButton(), title: Text(l10n.navProfile)),
      body: body(),
    );
  }
}

/// Initiale du nom, ou silhouette en mode démo.
class _Avatar extends StatelessWidget {
  const _Avatar({this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = (name ?? '').trim().characters.firstOrNull?.toUpperCase();
    return CircleAvatar(
      radius: 46,
      backgroundColor: theme.colorScheme.primaryContainer,
      foregroundColor: theme.colorScheme.onPrimaryContainer,
      child: initial == null
          ? const Icon(Icons.person_rounded, size: 52)
          : Text(
              initial,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
    );
  }
}
