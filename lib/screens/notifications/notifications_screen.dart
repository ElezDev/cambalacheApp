import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_toast.dart';
import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../services/realtime_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService();
  List<AppNotification> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    RealtimeService.instance.onNotification = _onRealtimeNotification;
  }

  @override
  void dispose() {
    if (RealtimeService.instance.onNotification == _onRealtimeNotification) {
      RealtimeService.instance.onNotification = null;
    }
    super.dispose();
  }

  void _onRealtimeNotification(AppNotification notification) {
    if (!mounted) return;
    setState(() {
      _notifications = [notification, ..._notifications];
    });
  }

  Future<void> _load() async {
    try {
      final result = await _service.fetchNotifications();
      if (mounted) {
        setState(() {
          _notifications = result.notifications;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        AppToast.error(context, e);
      }
    }
  }

  Future<void> _markAllRead() async {
    try {
      await _service.markAllAsRead();
      setState(() {
        _notifications = _notifications
            .map((n) => AppNotification(
                  id: n.id,
                  type: n.type,
                  title: n.title,
                  body: n.body,
                  createdAt: n.createdAt,
                  isRead: true,
                  data: n.data,
                ))
            .toList();
      });
    } catch (e) {
      if (mounted) AppToast.error(context, e);
    }
  }

  Future<void> _openNotification(AppNotification notification) async {
    if (!notification.isRead) {
      try {
        await _service.markAsRead(notification.id);
        setState(() {
          final index = _notifications.indexWhere((n) => n.id == notification.id);
          if (index != -1) {
            final current = _notifications[index];
            _notifications[index] = AppNotification(
              id: current.id,
              type: current.type,
              title: current.title,
              body: current.body,
              createdAt: current.createdAt,
              isRead: true,
              data: current.data,
            );
          }
        });
      } catch (_) {}
    }

    final route = notification.route;
    if (route != null && mounted) {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            PhosphorIconsLight.arrowLeft,
            color: AppColors.forestDeep,
          ),
        ),
        title: Text(
          'Notificaciones',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          if (_notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Marcar leídas'),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.forestDeep),
            )
          : _notifications.isEmpty
              ? Center(
                  child: Text(
                    'Sin notificaciones',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final n = _notifications[i];
                      return _NotificationTile(
                        notification: n,
                        onTap: () => _openNotification(n),
                      );
                    },
                  ),
                ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  IconData get _icon {
    return switch (notification.type) {
      NotificationType.proposalReceived =>
        PhosphorIconsLight.arrowsLeftRight,
      NotificationType.proposalAccepted ||
      NotificationType.proposalCompleted =>
        PhosphorIconsLight.checkCircle,
      NotificationType.proposalRejected =>
        PhosphorIconsLight.xCircle,
      NotificationType.newMessage =>
        PhosphorIconsLight.chatCircle,
      NotificationType.reviewReceived =>
        PhosphorIconsLight.star,
      NotificationType.itemViewed =>
        PhosphorIconsLight.eye,
      NotificationType.followerReceived =>
        PhosphorIconsLight.userPlus,
    };
  }

  String get _timeLabel {
    return DateFormat('d MMM, HH:mm', 'es').format(notification.createdAt);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.cream
              : AppColors.mintPale.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: notification.isRead
                ? AppColors.divider
                : Colors.transparent,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.sageLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon, size: 20, color: AppColors.forestDeep),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _timeLabel,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.forestDeep.withValues(alpha: 0.6),
                        ),
                  ),
                ],
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.terracotta,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
