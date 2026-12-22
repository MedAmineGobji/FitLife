import 'package:material_ui/material_ui.dart';

import '../localization/l10n_extensions.dart';
import 'state_views.dart';

/// Écran prévu à une étape ultérieure du plan : le dit clairement au lieu
/// d'afficher de faux boutons. À supprimer une fois tous les écrans réalisés.
class UpcomingView extends StatelessWidget {
  const UpcomingView({super.key, required this.icon, required this.step});

  final IconData icon;
  final int step;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: icon,
    title: context.l10n.upcomingTitle,
    message: context.l10n.upcomingMessage(step),
  );
}
