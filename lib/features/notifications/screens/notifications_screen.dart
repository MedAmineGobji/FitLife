import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/widgets/upcoming_view.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.navNotifications)),
    body: const UpcomingView(icon: Icons.notifications_rounded, step: 10),
  );
}
