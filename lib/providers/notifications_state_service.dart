import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../models/notification_model.dart';
import '../domain/domain.dart';
import '../data/repositories_bundle.dart';
import '../data/supabase/supabase_client_provider.dart';
import '../utils/app_logger.dart';

class NotificationsStateService extends ChangeNotifier {
  final RepositoriesBundle _bundle;

  String _currentUserId = '';
  List<NotificationModel> _notifications = <NotificationModel>[];
  RealtimeChannel? _notificationsChannel;

  NotificationsStateService(this._bundle);

  // Getters
  List<NotificationModel> get notifications => _notifications;
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;
  bool get hasUnreadNotifications => unreadNotificationsCount > 0;

  List<NotificationModel> get sortedNotifications {
    final sorted = List<NotificationModel>.from(_notifications);
    sorted.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  // Repositories
  NotificationsRepository get _notificationsRepository =>
      _bundle.notificationsRepository;

  void updateUserInfo({
    required String userId,
    required UserRole role,
    required String fullName,
  }) {
    _currentUserId = userId;
    notifyListeners();
  }

  Future<void> refreshNotifications() async {
    if (_currentUserId.trim().isEmpty) {
      _notifications = <NotificationModel>[];
      notifyListeners();
      return;
    }
    final list = await _notificationsRepository.listNotificationsForUser(
      userId: _currentUserId,
      pagination: const PaginatedRequest(limit: 50, offset: 0),
    );
    _notifications = list.map(_toLegacyNotification).toList();
    notifyListeners();
  }

  Future<void> loadMoreNotifications() async {
    if (_currentUserId.trim().isEmpty) return;
    final currentCount = _notifications.length;
    final list = await _notificationsRepository.listNotificationsForUser(
      userId: _currentUserId,
      pagination: PaginatedRequest(limit: 50, offset: currentCount),
    );
    if (list.isNotEmpty) {
      _notifications.addAll(list.map(_toLegacyNotification));
      notifyListeners();
    }
  }

  Future<void> addNotification({
    required String userId,
    required NotificationModel notification,
  }) async {
    try {
      final appNotification = AppNotification(
        id: notification.id,
        recipientUserId: userId,
        senderUserId: _currentUserId,
        type: _notificationTypeToDomain(notification.type),
        title: notification.title,
        body: notification.message,
        relatedOrderId: notification.relatedId,
        isRead: notification.isRead,
        readAt: notification.isRead ? DateTime.now() : null,
        createdAt: notification.timestamp,
      );
      await _notificationsRepository.createNotification(appNotification);
      await refreshNotifications();
    } catch (error) {
      debugPrint('addNotification failed: $error');
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    if (_currentUserId.isEmpty) return;
    await _notificationsRepository.markNotificationAsRead(
      userId: _currentUserId,
      notificationId: notificationId,
    );
    await refreshNotifications();
  }

  Future<void> markAllNotificationsAsRead() async {
    if (_currentUserId.isEmpty) return;
    await _notificationsRepository.markAllNotificationsAsRead(_currentUserId);
    await refreshNotifications();
  }

  Future<void> deleteNotification(String notificationId) async {
    if (_currentUserId.isEmpty) return;
    await _notificationsRepository.deleteNotification(
      userId: _currentUserId,
      notificationId: notificationId,
    );
    await refreshNotifications();
  }

  void clearNotifications() {
    _notifications = <NotificationModel>[];
    notifyListeners();
  }

  // --- Realtime Tracking ---

  void ensureNotificationsRealtimeTracking() {
    if (_currentUserId.trim().isEmpty) return;
    if (_notificationsChannel != null) return;

    final channel = SupabaseClientProvider.client.channel(
      'public:notifications:$_currentUserId',
    );
    _notificationsChannel = channel;
    AppLogger.info('ensureNotificationsRealtimeTracking: user=$_currentUserId');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'recipient_user_id',
            value: _currentUserId,
          ),
          callback: (payload) {
            AppLogger.info(
              'notifications realtime change for user=$_currentUserId',
            );
            unawaited(refreshNotifications());
          },
        )
        .subscribe();
  }

  Future<void> stopNotificationsRealtimeTracking() async {
    AppLogger.info('stopNotificationsRealtimeTracking: user=$_currentUserId');
    final channel = _notificationsChannel;
    _notificationsChannel = null;
    if (channel == null) return;
    try {
      await SupabaseClientProvider.client.removeChannel(channel);
    } catch (_) {}
  }

  // Mappers
  NotificationModel _toLegacyNotification(AppNotification notification) {
    final type = _notificationTypeFromDomain(notification);
    return NotificationModel(
      id: notification.id,
      title: notification.title,
      message: notification.body,
      timestamp: notification.createdAt,
      type: type,
      isRead: notification.isRead,
      relatedId:
          notification.relatedOrderId ?? notification.relatedConversationId,
    );
  }

  NotificationType _notificationTypeFromDomain(AppNotification notification) {
    if (notification.type == AppNotificationType.chat) {
      return NotificationType.newMessage;
    }
    if (notification.type == AppNotificationType.review) {
      return NotificationType.newReview;
    }
    if (notification.type == AppNotificationType.order) {
      final lowerTitle = notification.title.toLowerCase();
      if (lowerTitle.contains('قبول')) return NotificationType.requestAccepted;
      if (lowerTitle.contains('إنجاز') || lowerTitle.contains('مكتمل')) {
        return NotificationType.requestCompleted;
      }
      return NotificationType.newRequest;
    }
    if (notification.type == AppNotificationType.system) {
      return NotificationType.system;
    }
    return NotificationType.general;
  }

  AppNotificationType _notificationTypeToDomain(NotificationType type) {
    switch (type) {
      case NotificationType.newMessage:
        return AppNotificationType.chat;
      case NotificationType.newReview:
        return AppNotificationType.review;
      case NotificationType.system:
      case NotificationType.general:
        return AppNotificationType.system;
      case NotificationType.newRequest:
      case NotificationType.requestAccepted:
      case NotificationType.requestCompleted:
        return AppNotificationType.order;
    }
  }

  @override
  void dispose() {
    // Stop realtime notifications channel when the service is disposed.
    unawaited(stopNotificationsRealtimeTracking());
    super.dispose();
  }
}
