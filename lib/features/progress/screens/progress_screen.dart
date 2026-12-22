import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/widgets/state_views.dart';
import '../../shell/screens/main_shell.dart';
import '../../shell/widgets/menu_button.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final periods = [l10n.progressWeek, l10n.progressMonth, l10n.progressYear];
    return DefaultTabController(
      length: periods.length,
      child: Scaffold(
        appBar: AppBar(
          leading: const MenuButton(),
          title: Text(l10n.navProgress),
          bottom: TabBar(tabs: [for (final name in periods) Tab(text: name)]),
        ),
        // Historique et graphiques : étape 8, une fois les séances enregistrées.
        body: TabBarView(
          children: [
            for (final _ in periods)
              EmptyState(
                icon: Icons.insights_rounded,
                title: l10n.progressEmpty,
                message: l10n.progressEmptyHint,
                actionLabel: l10n.progressExplore,
                onAction: () => ShellScope.of(context).open(ShellTab.workouts),
              ),
          ],
        ),
      ),
    );
  }
}
