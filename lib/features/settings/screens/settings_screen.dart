import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/data_source.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/widgets/auth_feedback.dart';
import '../../notifications/notification_switch.dart';
import '../../notifications/providers/notification_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Chaque langue est écrite dans sa propre langue, quelle que soit l'interface.
  static const _languages = {
    'fr': 'Français',
    'en': 'English',
    'ar': 'العربية',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final notifications = context.watch<NotificationProvider>();
    final signedIn = auth.user != null;
    final currentLanguage = Localizations.localeOf(context).languageCode;

    Future<void> save(Future<bool> Function() write) async {
      final messenger = ScaffoldMessenger.of(context);
      var saved = false;
      try {
        saved = await write();
      } catch (error) {
        debugPrint('SettingsScreen.save: $error');
      }
      if (!saved && context.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(context.l10n.settingsSaveError)),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pagePadding,
          0,
          AppTheme.pagePadding,
          24,
        ),
        children: [
          SectionHeader(title: l10n.settingsLanguage),
          Card(
            child: Column(
              children: [
                for (final MapEntry(key: code, value: name)
                    in _languages.entries)
                  ListTile(
                    title: Text(name),
                    selected: code == currentLanguage,
                    trailing: code == currentLanguage
                        ? Icon(Icons.check_rounded, color: scheme.primary)
                        : null,
                    onTap: () => save(
                      () => context.read<LocaleProvider>().setLocale(
                        Locale(code),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SectionHeader(title: l10n.settingsTheme),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode_outlined),
                label: Text(l10n.settingsThemeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode_outlined),
                label: Text(l10n.settingsThemeDark),
              ),
            ],
            selected: {theme.mode},
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size(0, 52),
              selectedBackgroundColor: scheme.primary,
              selectedForegroundColor: scheme.onPrimary,
            ),
            onSelectionChanged: (selection) =>
                save(() => theme.setMode(selection.first)),
          ),
          SectionHeader(title: l10n.navNotifications),
          Card(
            child: SwitchListTile(
              title: Text(l10n.navNotifications),
              subtitle: Text(
                notifications.isSupported
                    ? l10n.settingsNotificationsHint
                    : l10n.settingsNotificationsUnavailable,
              ),
              value: notifications.isEnabled,
              onChanged: notifications.isSupported && !notifications.isChanging
                  ? (enabled) => changeNotifications(context, enabled)
                  : null,
            ),
          ),
          SectionHeader(title: l10n.settingsData),
          Card(
            child: ListTile(
              leading: Icon(Icons.storage_rounded, color: scheme.primary),
              title: Text(
                signedIn ? l10n.settingsDataCloud : l10n.settingsDataLocal,
              ),
              subtitle: Text(
                context.read<AppData>().isFirebaseReady
                    ? l10n.settingsFirebaseReady
                    : l10n.settingsFirebaseMissing,
              ),
            ),
          ),
          const SizedBox(height: 32),
          SecondaryButton(
            label: signedIn ? l10n.settingsSignOut : l10n.demoLeave,
            icon: Icons.logout_rounded,
            isLoading: auth.running == AuthAction.signOut,
            onPressed: () async {
              final failure = await auth.signOut();
              if (context.mounted) showAuthFailure(context, failure);
            },
          ),
        ],
      ),
    );
  }
}
