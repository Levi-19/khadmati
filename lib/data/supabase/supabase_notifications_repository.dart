import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/domain.dart';
import '../local/local_memory_store.dart';
import 'supabase_client_provider.dart';
import 'supabase_mappers.dart';

class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseNotificationsRepository({LocalMemoryStore? store})
    : _store = store,
      _client = SupabaseClientProvider.client;

  final LocalMemoryStore? _store;
  final SupabaseClient _client;

  @override
  Future<AppNotification> createNotification(
    AppNotification notification,
  ) async {
    final payload = <String, dynamic>{
      'recipient_user_id': notification.recipientUserId,
      'sender_user_id': notification.senderUserId,
      'type': notification.type.value,
      'title': notification.title,
      'body': notification.body,
      'related_order_id': notification.relatedOrderId,
      'related_conversation_id': notification.relatedConversationId,
      'is_read': notification.isRead,
      'read_at': notification.readAt?.toIso8601String(),
      'created_at': notification.createdAt.toIso8601String(),
    };
    payload.removeWhere((key, value) => value == null);
    final row =
        await _client.from('notifications').insert(payload).select().single();
    final saved = mapNotificationFromDb(Map<String, dynamic>.from(row));
    _store?.upsertNotification(saved);
    return saved;
  }

  @override
  Future<List<AppNotification>> listNotificationsForUser({
    required String userId,
    PaginatedRequest pagination = const PaginatedRequest(),
  }) async {
    if (userId.trim().isEmpty) return const <AppNotification>[];
    final start = pagination.offset;
    final end = start + pagination.limit - 1;
    final rows =
        await _client
            .from('notifications')
            .select()
            .eq('recipient_user_id', userId)
            .order('created_at', ascending: false)
            .range(start, end);
    final list =
        (rows as List)
            .map((row) => mapNotificationFromDb(Map<String, dynamic>.from(row)))
            .toList();
    if (_store != null) {
      _store.notifications
        ..removeWhere((n) => n.recipientUserId == userId)
        ..addAll(list);
    }
    return list;
  }

  @override
  Future<int> countUnreadNotifications(String userId) async {
    if (userId.trim().isEmpty) return 0;
    final rows =
        await _client
            .from('notifications')
            .select('id')
            .eq('recipient_user_id', userId)
            .eq('is_read', false);
    return (rows as List).length;
  }

  @override
  Future<void> markNotificationAsRead({
    required String userId,
    required String notificationId,
  }) async {
    if (userId.trim().isEmpty || notificationId.trim().isEmpty) return;
    await _client
        .from('notifications')
        .update({
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
        })
        .eq('id', notificationId)
        .eq('recipient_user_id', userId);
  }

  @override
  Future<void> markAllNotificationsAsRead(String userId) async {
    if (userId.trim().isEmpty) return;
    await _client
        .from('notifications')
        .update({
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
        })
        .eq('recipient_user_id', userId);
  }

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    if (userId.trim().isEmpty || notificationId.trim().isEmpty) return;
    await _client
        .from('notifications')
        .delete()
        .eq('id', notificationId)
        .eq('recipient_user_id', userId);
  }
}
