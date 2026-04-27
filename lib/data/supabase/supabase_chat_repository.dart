import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/domain.dart';
import '../local/local_memory_store.dart';
import 'supabase_client_provider.dart';
import 'supabase_mappers.dart';

class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository({LocalMemoryStore? store})
    : _store = store,
      _client = SupabaseClientProvider.client;

  final LocalMemoryStore? _store;
  final SupabaseClient _client;

  @override
  Future<Conversation> createConversation(Conversation conversation) async {
    final payload = <String, dynamic>{
      'id': conversation.id.isEmpty ? null : conversation.id,
      'type': conversation.type.value,
      'order_id': conversation.orderId,
      'last_message_id': conversation.lastMessageId,
      'created_at': conversation.createdAt.toIso8601String(),
      'updated_at': conversation.updatedAt.toIso8601String(),
    };
    payload.removeWhere((key, value) => value == null);
    final row =
        await _client
            .from('conversations')
            .insert(payload)
            .select()
            .single();
    final saved = mapConversationFromDb(Map<String, dynamic>.from(row));
    _store?.upsertConversation(saved);
    return saved;
  }

  @override
  Future<Conversation?> getConversationById(String conversationId) async {
    if (conversationId.trim().isEmpty) return null;
    final row =
        await _client
            .from('conversations')
            .select()
            .eq('id', conversationId)
            .maybeSingle();
    if (row == null) return null;
    final conversation = mapConversationFromDb(Map<String, dynamic>.from(row));
    _store?.upsertConversation(conversation);
    return conversation;
  }

  @override
  Future<Conversation?> getOrderConversation(String orderId) async {
    if (orderId.trim().isEmpty) return null;
    final row =
        await _client
            .from('conversations')
            .select()
            .eq('order_id', orderId)
            .maybeSingle();
    if (row == null) return null;
    final conversation = mapConversationFromDb(Map<String, dynamic>.from(row));
    _store?.upsertConversation(conversation);
    return conversation;
  }

  @override
  Future<List<Conversation>> listConversations(ConversationQuery query) async {
    if ((query.participantId ?? '').trim().isEmpty &&
        (query.orderId ?? '').trim().isEmpty) {
      return const <Conversation>[];
    }

    List<String> conversationIds = <String>[];
    if ((query.participantId ?? '').trim().isNotEmpty) {
      final rows =
          await _client
              .from('conversation_participants')
              .select('conversation_id')
              .eq('user_id', query.participantId!);
      conversationIds =
          (rows as List)
              .map((row) => (row as Map<String, dynamic>)['conversation_id'])
              .whereType<String>()
              .toList();
    }

    var request = _client.from('conversations').select();
    if (conversationIds.isNotEmpty) {
      request = request.inFilter('id', conversationIds);
    }
    if ((query.orderId ?? '').trim().isNotEmpty) {
      request = request.eq('order_id', query.orderId!);
    }

    final start = query.pagination.offset;
    final end = start + query.pagination.limit - 1;
    final rows =
        await request.order('updated_at', ascending: false).range(start, end);
    final conversations =
        (rows as List)
            .map((row) => mapConversationFromDb(Map<String, dynamic>.from(row)))
            .toList();

    if (_store != null) {
      _store.conversations
        ..removeWhere(
          (conv) => conversations.any((incoming) => incoming.id == conv.id),
        )
        ..addAll(conversations);
    }
    return conversations;
  }

  @override
  Future<Message> sendMessage(Message message) async {
    final payload = <String, dynamic>{
      'id': message.id.isEmpty ? null : message.id,
      'conversation_id': message.conversationId,
      'sender_id': message.senderId,
      'receiver_id': message.receiverId,
      'type': message.type.value,
      'body': message.body,
      'attachment_url': message.attachmentUrl,
      'is_read': message.isRead,
      'read_at': message.readAt?.toIso8601String(),
      'created_at': message.createdAt.toIso8601String(),
    };
    payload.removeWhere((key, value) => value == null);
    final row =
        await _client.from('messages').insert(payload).select().single();
    final saved = mapMessageFromDb(Map<String, dynamic>.from(row));
    _store?.upsertMessage(saved);

    await _client
        .from('conversations')
        .update({
          'last_message_id': saved.id,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', saved.conversationId);
    return saved;
  }

  @override
  Future<List<Message>> listMessages({
    required String conversationId,
    PaginatedRequest pagination = const PaginatedRequest(),
  }) async {
    if (conversationId.trim().isEmpty) return const <Message>[];
    final start = pagination.offset;
    final end = start + pagination.limit - 1;
    final rows =
        await _client
            .from('messages')
            .select()
            .eq('conversation_id', conversationId)
            .order('created_at', ascending: true)
            .range(start, end);
    final messages =
        (rows as List)
            .map((row) => mapMessageFromDb(Map<String, dynamic>.from(row)))
            .toList();
    if (_store != null) {
      _store.messages
        ..removeWhere((m) => m.conversationId == conversationId)
        ..addAll(messages);
    }
    return messages;
  }

  @override
  Future<void> markMessageAsRead({
    required String messageId,
    required String readerUserId,
  }) async {
    if (messageId.trim().isEmpty) return;
    await _client
        .from('messages')
        .update({
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
        })
        .eq('id', messageId);
  }

  @override
  Future<void> markConversationAsRead({
    required String conversationId,
    required String readerUserId,
  }) async {
    if (conversationId.trim().isEmpty) return;
    await _client
        .from('messages')
        .update({
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
        })
        .eq('conversation_id', conversationId)
        .eq('receiver_id', readerUserId);
  }
}
