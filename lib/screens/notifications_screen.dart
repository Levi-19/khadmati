import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../tasks_provider.dart';
import '../models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TasksProvider>().refreshNotifications();
    });
  }

  // اللون الفيروزي الأساسي
  final Color turquoiseColor = const Color(0xFF1ABC9C);
  final Color turquoiseLight = const Color(0xFFE8F8F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'الإشعارات',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          // زر تحديد الكل كمقروء
          Builder(
            builder: (context) {
              final unreadCount = context.select<TasksProvider, int>((p) => p.unreadNotificationsCount);
              if (unreadCount == 0) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: () {
                  context.read<TasksProvider>().markAllNotificationsAsRead();
                },
                child: Text(
                  'تحديد الكل',
                  style: TextStyle(
                    color: turquoiseColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final notifications = context.select<TasksProvider, List<NotificationModel>>((p) => p.getSortedNotifications());

          if (notifications.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () => context.read<TasksProvider>().refreshNotifications(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _buildNotificationCard(
                  context,
                  notification,
                  context.read<TasksProvider>(),
                );
              },
            ),
          );
        },
      ),
    );
  }

  // حالة عدم وجود إشعارات
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: turquoiseLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 64,
              color: turquoiseColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'لا توجد إشعارات',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'سيتم إشعارك عند حدوث أي تحديث',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // بطاقة إشعار واحد
  Widget _buildNotificationCard(
    BuildContext context,
    NotificationModel notification,
    TasksProvider tasksProvider,
  ) {
    final bool isUnread = !notification.isRead;
    final Color typeColor = Color(notification.colorValue);

    // تنسيق الوقت
    String timeAgo = _formatTimeAgo(notification.timestamp);

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        tasksProvider.deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حذف الإشعار'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: GestureDetector(
        onTap: () {
          // تحديد الإشعار كمقروء
          if (isUnread) {
            tasksProvider.markNotificationAsRead(notification.id);
          }
          // الانتقال للشاشة المرتبطة
          _navigateToRelatedScreen(context, notification);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isUnread ? turquoiseLight : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isUnread
                      ? turquoiseColor.withValues(alpha: 0.3)
                      : Colors.grey.shade200,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // أيقونة الإشعار
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getIconForType(notification.type),
                  color: typeColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              // محتوى الإشعار
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight:
                                  isUnread ? FontWeight.bold : FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        // نقطة غير مقروءة
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: turquoiseColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timeAgo,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // الحصول على الأيقونة حسب نوع الإشعار
  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.newRequest:
        return Icons.assignment_add;
      case NotificationType.requestAccepted:
        return Icons.check_circle;
      case NotificationType.requestCompleted:
        return Icons.done_all;
      case NotificationType.newMessage:
        return Icons.chat_bubble;
      case NotificationType.newReview:
        return Icons.star;
      case NotificationType.system:
        return Icons.info;
      case NotificationType.general:
        return Icons.notifications;
    }
  }

  // تنسيق الوقت المنقضي
  String _formatTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 365) {
      return 'منذ ${(difference.inDays / 365).floor()} سنة';
    } else if (difference.inDays > 30) {
      return 'منذ ${(difference.inDays / 30).floor()} شهر';
    } else if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else {
      return 'الآن';
    }
  }

  // الانتقال للشاشة المرتبطة بالإشعار
  void _navigateToRelatedScreen(
    BuildContext context,
    NotificationModel notification,
  ) {
    switch (notification.type) {
      case NotificationType.newRequest:
      case NotificationType.requestAccepted:
      case NotificationType.requestCompleted:
        Navigator.pushNamed(context, '/my_tasks');
        break;
      case NotificationType.newMessage:
        if (notification.relatedId != null) {
          Navigator.pushNamed(
            context,
            '/chat_details',
            arguments: {'requestId': notification.relatedId},
          );
        } else {
          Navigator.pushNamed(context, '/chat');
        }
        break;
      case NotificationType.newReview:
        Navigator.pushNamed(context, '/prov_profile');
        break;
      default:
        break;
    }
  }
}

