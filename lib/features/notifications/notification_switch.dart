import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n_extensions.dart';
import '../../core/widgets/messages.dart';
import 'providers/notification_provider.dart';

/// Active ou coupe les notifications, et explique un refus du téléphone.
Future<void> changeNotifications(BuildContext context, bool enabled) async {
  final done = await context.read<NotificationProvider>().setEnabled(enabled);
  if (!done && context.mounted) {
    showMessage(context, context.l10n.notificationsDenied);
  }
}
