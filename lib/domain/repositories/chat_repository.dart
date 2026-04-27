import '../models/conversation.dart';
import '../models/message.dart';
import 'contracts.dart';

abstract class ChatRepository {
  Future<Conversation> createConversation(Conversation conversation);

  Future<Conversation?> getConversationById(String conversationId);

  Future<Conversation?> getOrderConversation(String orderId);

  Future<List<Conversation>> listConversations(ConversationQuery query);

  Future<Message> sendMessage(Message message);

  Future<List<Message>> listMessages({
    required String conversationId,
    PaginatedRequest pagination = const PaginatedRequest(),
  });

  Future<void> markMessageAsRead({
    required String messageId,
    required String readerUserId,
  });

  Future<void> markConversationAsRead({
    required String conversationId,
    required String readerUserId,
  });
}

