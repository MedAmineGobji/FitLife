import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../providers/coach_provider.dart';

/// Entrée vers le coach depuis l'accueil. Absente sans Firebase.
class CoachCard extends StatelessWidget {
  const CoachCard({super.key});

  @override
  Widget build(BuildContext context) {
    final supported = context.select<CoachProvider, bool>((c) => c.isSupported);
    if (!supported) return const SizedBox.shrink();
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
            child: const Icon(Icons.auto_awesome_rounded),
          ),
          title: Text(l10n.coachTitle),
          subtitle: Text(l10n.coachCardHint),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => Navigator.of(
            context,
            rootNavigator: true,
          ).pushNamed(AppRoutes.coach),
        ),
      ),
    );
  }
}
