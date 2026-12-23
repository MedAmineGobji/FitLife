import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/save_feedback.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/app_notification.dart';
import '../notification_switch.dart';
import '../notification_target.dart';
import '../providers/notification_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<NotificationProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navNotifications),
        actions: [
          if (provider.unreadCount > 0)
            IconButton(
              tooltip: l10n.notificationsReadAll,
              icon: const Icon(Icons.done_all_rounded),
              onPressed: provider.markAllRead,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (provider.isSupported && !provider.isEnabled) const _EnableCard(),
          Expanded(
            child: switch (provider.state) {
              ViewLoading() => const LoadingView(),
              ViewError() => ErrorState(
                message: l10n.errorLoadNotifications,
                onRetry: provider.retry,
              ),
              ViewEmpty() => EmptyState(
                icon: Icons.notifications_none_rounded,
                title: l10n.notificationsEmpty,
                message: l10n.notificationsEmptyHint,
              ),
              ViewData(:final value) => ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pagePadding,
                  8,
                  AppTheme.pagePadding,
                  24,
                ),
                itemCount: value.length,
                itemBuilder: (_, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _NotificationCard(
                    key: ValueKey(value[index].id),
                    item: value[index],
                  ),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// Affichée tant que le téléphone ne montre pas les notifications.
class _EnableCard extends StatelessWidget {
  const _EnableCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
      child: Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(child: Text(l10n.notificationsOffHint)),
              TextButton(
                onPressed: context.watch<NotificationProvider>().isChanging
                    ? null
                    : () => changeNotifications(context, true),
                child: Text(l10n.actionEnable),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({super.key, required this.item});

  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final provider = context.read<NotificationProvider>();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(
          start: 16,
          end: 4,
          top: 4,
          bottom: 4,
        ),
        leading: Badge(
          isLabelVisible: !item.isRead,
          child: Icon(switch (item.type) {
            NotificationType.workoutCompleted => Icons.fitness_center_rounded,
            NotificationType.workoutReminder => Icons.alarm_rounded,
            NotificationType.goalAchieved => Icons.emoji_events_rounded,
          }, color: theme.colorScheme.primary),
        ),
        title: Text(
          item.title,
          style: item.isRead
              ? null
              : const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${item.body}\n'
          '${DateFormat.MMMEd(locale).add_Hm().format(item.createdAt.toLocal())}',
        ),
        onTap: () {
          provider
            ..markRead([item])
            ..open(NotificationTarget.parse(item.toMap()));
        },
        trailing: PopupMenuButton<VoidCallback>(
          tooltip: l10n.actionMore,
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: () => runSave(
                context,
                () => provider.delete(item),
                success: l10n.notificationDeleted,
              ),
              child: Text(l10n.actionDelete),
            ),
          ],
        ),
      ),
    );
  }
}
