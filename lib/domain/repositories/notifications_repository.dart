import '../models/app_notification.dart';
import 'contracts.dart';

abstract class NotificationsRepository {
  Future<AppNotification> createNotification(AppNotification notification);

  Future<List<AppNotification>> listNotificationsForUser({
    required String userId,
    PaginatedRequest pagination = const PaginatedRequest(),
  });

  Future<int> countUnreadNotifications(String userId);

  Future<void> markNotificationAsRead({
    required String userId,
    required String notificationId,
  });

  Future<void> markAllNotificationsAsRead(String userId);

  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  });
}

