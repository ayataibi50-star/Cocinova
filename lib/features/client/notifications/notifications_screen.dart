import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/local_store.dart';
import '../../../models/app_notification.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final email = await AuthService.currentUser();
    final data = await LocalStore.loadNotificationsFor(email);
    if (!mounted) return;
    setState(() {
      items = data;
      loading = false;
    });
  }

  IconData _icon(String type) {
    switch (type) {
      case 'project':
        return Icons.folder_outlined;
      case 'quotation':
        return Icons.request_quote_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'Aucune notification',
                  message: 'Les mises à jour de vos projets apparaîtront ici.',
                )
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final n = items[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.background,
                        child: Icon(_icon(n.type), color: AppColors.primary),
                      ),
                      title: Text(
                        n.title,
                        style: AppTypography.subtitle.copyWith(
                          fontWeight:
                              n.read ? FontWeight.w500 : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text('${n.body}\n${n.date}'),
                      isThreeLine: true,
                      trailing: n.read
                          ? null
                          : const Icon(Icons.circle,
                              size: 10, color: AppColors.sand),
                      onTap: () async {
                        await LocalStore.markNotificationRead(n.id);
                        await _load();
                      },
                    );
                  },
                ),
    );
  }
}
