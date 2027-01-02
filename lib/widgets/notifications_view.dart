import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/notification_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_localizations.dart';
import 'loading_widget.dart';

/// Reusable in-app notifications list used by Farmers, Vendors, and Admins.
class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  Future<List<AppNotification>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    final user = context.read<AuthService>().currentUser;
    if (user != null) {
      _future = context.read<DatabaseService>().getNotifications(user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseService>();
    final l10n = context.watch<AppLocalizations>();
    final user = context.read<AuthService>().currentUser;
    if (user == null) {
      return EmptyStateWidget(
        icon: Icons.notifications_off_outlined,
        title: l10n.tr('login_to_view_notifications'),
      );
    }

    return FutureBuilder<List<AppNotification>>(
      future: _future ?? db.getNotifications(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingWidget(message: l10n.tr('loading_notifications'));
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.notifications_none,
            title: l10n.tr('no_notifications_yet'),
            subtitle: l10n.tr('no_notifications_sub'),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _load());
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final n = items[index];
              final formatted = DateFormat('dd MMM yyyy, hh:mm a').format(n.createdAt);
              return Card(
                elevation: 0,
                color: n.isRead ? Colors.white : AppColors.softGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: n.isRead
                        ? AppColors.border
                        : AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    child: Icon(
                      n.type == 'monitoring'
                          ? Icons.sensors
                          : n.type == 'status'
                              ? Icons.fact_check_outlined
                              : Icons.notifications_active_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        n.message,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatted,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  trailing: n.isRead
                      ? null
                      : TextButton(
                          onPressed: () async {
                            await db.markNotificationRead(n.id);
                            setState(() => _load());
                          },
                          child: Text(l10n.tr('mark_read')),
                        ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
