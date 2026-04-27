import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../domain/domain.dart';
import '../data/repositories_bundle.dart';
import '../data/supabase/supabase_client_provider.dart';
import '../data/supabase/supabase_mappers.dart';
import '../models/notification_model.dart';
import '../utils/app_logger.dart';

class ChatStateService extends ChangeNotifier {
  final RepositoriesBundle _bundle;

  String _currentUserId = '';
  String _userFullName = '';
  Set<String> _onlinePresenceUserIds = <String>{};

  RealtimeChannel? _presenceChannel;
  Timer? _presenceHeartbeatTimer;
  RealtimeChannel? _messagesChannel;
  String? _activeConversationChannelId;
  RealtimeChannel? _conversationsChannel;

  ChatStateService(this._bundle);

  // Selector Caches to prevent infinite rebuild loops
  final Map<String, List<Map<String, dynamic>>> _getMessagesCache = {};
  final Map<String, String> _getMessagesCheckSum = {};

  // Getters
  Set<String> get onlinePresenceUserIds => _onlinePresenceUserIds;

  // Repositories
  ChatRepository get _chatRepository => _bundle.chatRepository;

  void updateUserInfo({
    required String userId,
    required UserRole role,
    required String fullName,
  }) {
    _currentUserId = userId;
    _userFullName = fullName;
    notifyListeners();
  }

  // --- Realtime Presence ---

  void ensureRealtimePresenceTracking() {
    if (_currentUserId.trim().isEmpty) return;
    if (_presenceChannel != null) return;

    final channel = SupabaseClientProvider.client.channel(
      'presence:online_users',
      opts: RealtimeChannelConfig(
        self: true,
        enabled: true,
        key: _currentUserId,
      ),
    );
    _presenceChannel = channel;
    AppLogger.info('ensureRealtimePresenceTracking: user=$_currentUserId');

    channel
        .onPresenceSync((_) => _syncPresenceStateFromChannel())
        .onPresenceJoin((_) => _syncPresenceStateFromChannel())
        .onPresenceLeave((_) => _syncPresenceStateFromChannel())
        .subscribe((status, [_]) async {
          if (status != RealtimeSubscribeStatus.subscribed) return;
          AppLogger.info(
            'presence channel subscribed for user=$_currentUserId status=$status',
          );
          await _trackOwnPresence();
          _presenceHeartbeatTimer?.cancel();
          _presenceHeartbeatTimer = Timer.periodic(
            const Duration(seconds: 30),
            (_) => unawaited(_trackOwnPresence()),
          );
        });
  }

  Future<void> _trackOwnPresence() async {
    final channel = _presenceChannel;
    if (channel == null || _currentUserId.trim().isEmpty) return;
    await channel.track(<String, dynamic>{
      'user_id': _currentUserId,
      'online_at': DateTime.now().toIso8601String(),
    });
  }

  void _syncPresenceStateFromChannel() {
    final channel = _presenceChannel;
    if (channel == null) return;

    final state = channel.presenceState();
    final next = <String>{};
    for (final item in state) {
      final key = item.key.trim();
      if (key.isNotEmpty) next.add(key);
      for (final presence in item.presences) {
        final userId = (presence.payload['user_id'] ?? '').toString().trim();
        if (userId.isNotEmpty) next.add(userId);
      }
    }

    if (!setEquals(next, _onlinePresenceUserIds)) {
      _onlinePresenceUserIds = next;
      notifyListeners();
    }
  }

  Future<void> stopRealtimePresenceTracking() async {
    AppLogger.info('stopRealtimePresenceTracking: user=$_currentUserId');
    _presenceHeartbeatTimer?.cancel();
    _presenceHeartbeatTimer = null;

    final channel = _presenceChannel;
    _presenceChannel = null;
    if (channel == null) return;

    try {
      await channel.untrack();
    } catch (_) {}
    try {
      await SupabaseClientProvider.client.removeChannel(channel);
    } catch (_) {}
  }

  void clearChatData() {
    _activeConversationChannelId = null;
    _onlinePresenceUserIds = <String>{};
    _getMessagesCache.clear();
    _getMessagesCheckSum.clear();
    notifyListeners();
  }

  Future<void> touchCurrentUserPresence() async {
    if (_currentUserId.trim().isEmpty) return;
    final now = DateTime.now();
    try {
      await SupabaseClientProvider.client
          .from('users')
          .update({
            'last_seen_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          })
          .eq('id', _currentUserId);

      final existing = _userById(_currentUserId);
      if (existing != null) {
        _bundle.store.upsertUser(
          User(
            id: existing.id,
            displayName: existing.displayName,
            primaryRole: existing.primaryRole,
            roles: existing.roles,
            status: existing.status,
            email: existing.email,
            age: existing.age,
            avatarUrl: existing.avatarUrl,
            lastSeenAt: now,
            createdAt: existing.createdAt,
            updatedAt: now,
          ),
        );
      }
    } catch (_) {}
  }

  // --- Chat Logic ---

  DateTime? _lastConversationsSync;

  List<Map<String, dynamic>> getChatConversations() {
    // SPRINT-4 FIX (BUG-10): Prevent API call on every widget rebuild (Render Leak)
    final now = DateTime.now();
    final stale =
        _lastConversationsSync == null ||
        now.difference(_lastConversationsSync!) > const Duration(minutes: 2);
    if (stale) {
      _lastConversationsSync = now;
      unawaited(syncConversationsCache());
    }
    final myConversationIds =
        _bundle.store.conversationParticipants
            .where((item) => item.userId == _currentUserId)
            .map((item) => item.conversationId)
            .toSet();

    final conversations =
        _bundle.store.conversations
            .where((c) => myConversationIds.contains(c.id))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return conversations.map(toLegacyConversationMap).toList();
  }

  List<Map<String, dynamic>> getMessages(String idOrOrderId) {
    final conversation = _bundle.store.conversations.firstWhere(
      (c) =>
          c.id == idOrOrderId ||
          (c.orderId != null && c.orderId == idOrOrderId),
      orElse:
          () => Conversation(
            id: '',
            type: ConversationType.order,
            orderId: idOrOrderId,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
    );
    if (conversation.id.isEmpty) return [];
    final messages =
        _bundle.store.messages
            .where((m) => m.conversationId == conversation.id)
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    // Checksum: ID count + latest message ID + latest message read status
    final checksum =
        '${messages.length}_${messages.isNotEmpty ? messages.last.id : 'empty'}_${messages.isNotEmpty ? messages.last.isRead : 'false'}';

    if (_getMessagesCheckSum[conversation.id] == checksum &&
        _getMessagesCache.containsKey(conversation.id)) {
      return _getMessagesCache[conversation.id]!;
    }

    final mapped =
        messages.map((m) {
          final sender = _userById(m.senderId);
          return {
            'id': m.id,
            'senderId': m.senderId,
            'senderName': sender?.displayName ?? 'مستخدم',
            'content': m.body,
            'imageUrl': m.attachmentUrl,
            'timestamp': m.createdAt.toIso8601String(),
            'isRead': m.isRead,
          };
        }).toList();

    _getMessagesCheckSum[conversation.id] = checksum;
    _getMessagesCache[conversation.id] = mapped;

    return mapped;
  }

  Future<Map<String, dynamic>> ensureChatConversation({
    required String providerName,
    bool isOnline = false,
  }) async {
    final resolvedProvider = _resolveProviderForChat(
      providerName,
      isOnline: isOnline,
    );
    if (resolvedProvider.id.trim().isEmpty) return <String, dynamic>{};

    final conversation = await findOrCreateDirectConversation(
      _currentUserId,
      resolvedProvider.id,
    );
    return toLegacyConversationMap(conversation);
  }

  Future<Map<String, dynamic>> ensureChatConversationByUserId({
    required String providerUserId,
  }) async {
    final targetUserId = providerUserId.trim();
    if (targetUserId.isEmpty || _currentUserId.trim().isEmpty)
      return <String, dynamic>{};

    final conversation = await findOrCreateDirectConversation(
      _currentUserId,
      targetUserId,
    );
    return toLegacyConversationMap(conversation);
  }

  Future<Map<String, dynamic>?> sendChatMessage({
    required String providerName,
    required String text,
    String? imageUrl,
    bool isMe = true,
    required Future<void> Function(String userId, NotificationModel notif)
    onNotify,
  }) async {
    final provider = _resolveProviderForChat(providerName, isOnline: false);
    if (provider.id.trim().isEmpty) return null;

    final conversation = await findOrCreateDirectConversation(
      _currentUserId,
      provider.id,
    );

    final senderId = isMe ? _currentUserId : provider.id;
    final receiverId = isMe ? provider.id : _currentUserId;
    final hasImage = (imageUrl ?? '').trim().isNotEmpty;
    final bodyText = text.trim();
    if (bodyText.isEmpty && !hasImage) return null;

    final message = Message(
      id: '',
      conversationId: conversation.id,
      senderId: senderId,
      receiverId: receiverId,
      type: hasImage ? MessageType.image : MessageType.text,
      body: bodyText.isEmpty ? '📷 صورة' : bodyText,
      attachmentUrl: hasImage ? imageUrl!.trim() : null,
      isRead: false,
      createdAt: DateTime.now(),
    );

    await _chatRepository.sendMessage(message);
    if (receiverId.trim().isNotEmpty && senderId == _currentUserId) {
      final senderLabel =
          _userFullName.trim().isEmpty ? 'مستخدم' : _userFullName.trim();
      final preview =
          bodyText.isNotEmpty
              ? bodyText
              : (hasImage ? '📷 صورة' : 'رسالة جديدة');

      await onNotify(
        receiverId,
        NotificationModel(
          id: '',
          title: 'رسالة جديدة',
          message:
              'رسالة من $senderLabel: ${preview.length > 30 ? '${preview.substring(0, 30)}...' : preview}',
          timestamp: DateTime.now(),
          type: NotificationType.newMessage,
        ),
      );
    }
    notifyListeners();
    return toLegacyConversationMap(conversation);
  }

  Future<bool> sendChatMessageToConversation({
    required String conversationId,
    required String text,
    String? imageUrl,
    required Future<void> Function(String userId, NotificationModel notif)
    onNotify,
  }) async {
    final targetConversationId = conversationId.trim();
    if (targetConversationId.isEmpty || _currentUserId.trim().isEmpty)
      return false;

    var participantIds = _participantIdsForConversation(targetConversationId);
    if (participantIds.isEmpty) {
      final rows = await SupabaseClientProvider.client
          .from('conversation_participants')
          .select('id, conversation_id, user_id, created_at')
          .eq('conversation_id', targetConversationId);
      final participants =
          (rows as List)
              .map(
                (row) => mapConversationParticipantFromDb(
                  Map<String, dynamic>.from(row),
                ),
              )
              .toList();
      _bundle.store.replaceConversationParticipants(
        targetConversationId,
        participants,
      );
      participantIds = participants
          .map((p) => p.userId)
          .toList(growable: false);
    }

    final receiverId = participantIds.firstWhere(
      (id) => id != _currentUserId,
      orElse: () => '',
    );
    final hasImage = (imageUrl ?? '').trim().isNotEmpty;
    final bodyText = text.trim();
    if (bodyText.isEmpty && !hasImage) return false;

    final message = Message(
      id: '',
      conversationId: targetConversationId,
      senderId: _currentUserId,
      receiverId: receiverId.isEmpty ? null : receiverId,
      type: hasImage ? MessageType.image : MessageType.text,
      body: bodyText.isEmpty ? '📷 صورة' : bodyText,
      attachmentUrl: hasImage ? imageUrl!.trim() : null,
      isRead: false,
      createdAt: DateTime.now(),
    );

    // Optimistic UI for immediate display (temporary message)
    final tempMsg = Message(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: targetConversationId,
      senderId: _currentUserId,
      receiverId: receiverId.isEmpty ? null : receiverId,
      type: hasImage ? MessageType.image : MessageType.text,
      body: bodyText.isEmpty ? '📷 صورة' : bodyText,
      attachmentUrl: hasImage ? imageUrl!.trim() : null,
      isRead: true, // For sender visual feedback
      createdAt: DateTime.now(),
    );
    _bundle.store.upsertMessage(tempMsg);
    _getMessagesCache.remove(targetConversationId);
    _getMessagesCheckSum.remove(targetConversationId);
    notifyListeners();

    await _chatRepository.sendMessage(message);

    // FIX: Remove optimistic message to prevent duplication race condition
    _bundle.store.messages.removeWhere((m) => m.id == tempMsg.id);
    _getMessagesCache.remove(targetConversationId);
    _getMessagesCheckSum.remove(targetConversationId);

    if (receiverId.trim().isNotEmpty) {
      final senderLabel =
          _userFullName.trim().isEmpty ? 'مستخدم' : _userFullName.trim();
      final preview =
          bodyText.isNotEmpty
              ? bodyText
              : (hasImage ? '📷 صورة' : 'رسالة جديدة');

      await onNotify(
        receiverId,
        NotificationModel(
          id: '',
          title: 'رسالة جديدة',
          message:
              'رسالة من $senderLabel: ${preview.length > 30 ? '${preview.substring(0, 30)}...' : preview}',
          timestamp: DateTime.now(),
          type: NotificationType.newMessage,
        ),
      );
    }

    notifyListeners();
    return true;
  }

  Future<void> ensureConversationMessagesLoaded(String idOrOrderId) async {
    final targetId = idOrOrderId.trim();
    if (targetId.isEmpty) return;

    String actualConversationId = targetId;
    try {
      final conversation = _bundle.store.conversations.firstWhere(
        (c) => c.id == targetId || (c.orderId != null && c.orderId == targetId),
      );
      if (conversation.id.isNotEmpty) actualConversationId = conversation.id;
    } catch (_) {
      // If not found locally, see if it exists remotely
      final remoteConv = await _chatRepository.getConversationById(targetId);
      if (remoteConv != null) {
        actualConversationId = remoteConv.id;
      } else {
        final existingOrderConv = await _chatRepository.getOrderConversation(
          targetId,
        );
        if (existingOrderConv != null) {
          actualConversationId = existingOrderConv.id;
        } else {
          // Conversation does not exist yet, so no messages to load
          return;
        }
      }
    }

    final loaded = await _chatRepository.listMessages(
      conversationId: actualConversationId,
      pagination: const PaginatedRequest(limit: 50),
    );
    final relatedUserIds = <String>{};
    for (final message in loaded) {
      if (message.senderId.trim().isNotEmpty)
        relatedUserIds.add(message.senderId.trim());
      final rId = (message.receiverId ?? '').trim();
      if (rId.isNotEmpty) relatedUserIds.add(rId);
    }
    await syncUsersByIds(relatedUserIds);
    notifyListeners();
  }

  Future<void> loadOlderMessages(String conversationId) async {
    final targetConversationId = conversationId.trim();
    if (targetConversationId.isEmpty) return;
    final currentMessagesCount =
        _bundle.store.messages
            .where((m) => m.conversationId == targetConversationId)
            .length;
    final loaded = await _chatRepository.listMessages(
      conversationId: targetConversationId,
      pagination: PaginatedRequest(limit: 50, offset: currentMessagesCount),
    );
    if (loaded.isEmpty) return;

    final relatedUserIds = <String>{};
    for (final message in loaded) {
      if (message.senderId.trim().isNotEmpty)
        relatedUserIds.add(message.senderId.trim());
      final rId = (message.receiverId ?? '').trim();
      if (rId.isNotEmpty) relatedUserIds.add(rId);
    }
    await syncUsersByIds(relatedUserIds);
    notifyListeners();
  }

  // --- Mappers & Helpers ---

  Map<String, dynamic> toLegacyConversationMap(Conversation conversation) {
    final participantIds = _participantIdsForConversation(conversation.id);
    var otherUserId = participantIds.firstWhere(
      (id) => id != _currentUserId,
      orElse: () => '',
    );
    if (otherUserId.isEmpty)
      otherUserId = _inferOtherUserIdFromMessages(conversation.id);

    final otherUser = _userById(otherUserId);
    final profile = _workerProfileByUserId(otherUserId);
    final messages = _messagesByConversationId(conversation.id);

    final mappedMessages =
        messages.map((message) {
          return <String, dynamic>{
            'id': message.id,
            'text': message.body,
            'imageUrl': message.attachmentUrl,
            'isMe': message.senderId == _currentUserId,
            'time': _formatTime(message.createdAt),
            'timestamp': message.createdAt.toIso8601String(),
            'isRead': message.isRead,
          };
        }).toList();

    final lastMessage = mappedMessages.isNotEmpty ? mappedMessages.last : null;
    final lastMessageText = (lastMessage?['text'] ?? '').toString().trim();
    final lastMessageImage = (lastMessage?['imageUrl'] ?? '').toString().trim();

    final unreadCount =
        messages.where((m) => !m.isRead && m.senderId != _currentUserId).length;

    return <String, dynamic>{
      'id': conversation.id,
      'orderId': conversation.orderId ?? '',
      'otherPartyId': otherUserId,
      'providerName':
          (otherUser?.displayName.trim().isNotEmpty ?? false)
              ? otherUser!.displayName
              : (otherUserId.isNotEmpty ? 'مستخدم' : 'مزود خدمة'),
      'providerAvatar': otherUser?.avatarUrl ?? '',
      'isOnline': isUserOnlineNow(
        otherUserId: otherUserId,
        profile: profile,
        user: otherUser,
      ),
      'lastSeenText': _formatLastSeenText(otherUser?.lastSeenAt),
      'messages': mappedMessages,
      'lastMessage':
          lastMessageText.isNotEmpty
              ? lastMessageText
              : (lastMessageImage.isNotEmpty ? '📷 صورة' : ''),
      'time': lastMessage?['time'] ?? '',
      'unreadCount': unreadCount,
    };
  }

  bool isUserOnlineNow({
    required String otherUserId,
    required WorkerProfile? profile,
    required User? user,
  }) {
    if (otherUserId.trim().isEmpty) return false;
    return _onlinePresenceUserIds.contains(otherUserId);
  }

  /// BUG-11 FIX: Syncs conversations from Supabase into the local Store.
  ///
  /// ## لماذا كان السطر ناقصاً؟
  /// أثناء إعادة الهيكلة (Refactoring)، نُقل هذا الكود من مكان لآخر. الـ Repository
  /// الخاص بـ [ChatRepository.listConversations] يحتوي داخله على سطر يُحدّث الـ Store
  /// أيضاً (انظر supabase_chat_repository.dart L106-112). لكن هذا السطر يعمل فقط
  /// عند استدعاء `listConversations` من Repository مباشرةً. هنا يُستدعى بشكل غير مباشر
  /// مما سبّب "فجوة" بين البيانات المجلوبة والـ Store المقروء.
  ///
  /// ## كيف يضمن هذا التعديل عدم التكرار؟
  /// 1. أصبح `upsertConversation()` واضحاً ومرئياً في هذه الدالة (Single Source of Truth).
  /// 2. حتى لو تغيّر سلوك Repository مستقبلاً، ستظل المحادثات تُكتب للـ Store هنا.
  Future<void> syncConversationsCache() async {
    if (_currentUserId.trim().isEmpty) return;
    final conversations = await _chatRepository.listConversations(
      ConversationQuery(
        participantId: _currentUserId,
        pagination: const PaginatedRequest(limit: 50),
      ),
    );
    if (conversations.isEmpty) return;

    // BUG-11 FIX: كتابة المحادثات المُجلبة للـ Store فوراً.
    // هذا السطر كان مفقوداً، مما جعل getChatConversations() تقرأ Store فارغاً دائماً.
    for (final conv in conversations) {
      _bundle.store.upsertConversation(conv);
    }

    final ids = conversations.map((c) => c.id).toList(growable: false);
    final rows = await SupabaseClientProvider.client
        .from('conversation_participants')
        .select()
        .inFilter('conversation_id', ids);
    final participants =
        (rows as List)
            .map(
              (row) => mapConversationParticipantFromDb(
                Map<String, dynamic>.from(row),
              ),
            )
            .toList();

    final participantUserIds =
        participants
            .map((p) => p.userId)
            .where((id) => id.trim().isNotEmpty)
            .toSet();
    await syncUsersByIds(participantUserIds);

    for (final participant in participants) {
      final existingIndex = _bundle.store.conversationParticipants.indexWhere(
        (item) =>
            item.conversationId == participant.conversationId &&
            item.userId == participant.userId,
      );
      if (existingIndex >= 0) {
        _bundle.store.conversationParticipants[existingIndex] = participant;
      } else {
        _bundle.store.conversationParticipants.add(participant);
      }
    }
    notifyListeners();
  }

  Future<void> syncUsersByIds(Set<String> userIds) async {
    if (userIds.isEmpty) return;
    final missing = userIds
        .where((id) => _userById(id) == null)
        .toList(growable: false);
    if (missing.isEmpty) return;
    try {
      final rows = await SupabaseClientProvider.client
          .from('users')
          .select()
          .inFilter('id', missing);
      for (final row in (rows as List)) {
        final user = mapUserFromDb(Map<String, dynamic>.from(row));
        _bundle.store.upsertUser(user);
      }
    } catch (_) {}
  }

  Future<Conversation> findOrCreateDirectConversation(
    String userA,
    String userB,
  ) async {
    for (final conversation in _bundle.store.conversations) {
      if (conversation.type != ConversationType.direct) continue;
      final participantIds = _participantIdsForConversation(conversation.id);
      if (participantIds.contains(userA) && participantIds.contains(userB))
        return conversation;
    }

    final rpcResult = await SupabaseClientProvider.client.rpc(
      'get_or_create_direct_conversation',
      params: <String, dynamic>{'p_other_user_id': userB},
    );
    final conversationId = (rpcResult ?? '').toString().trim();
    if (conversationId.isEmpty)
      throw StateError('Could not resolve direct conversation id.');

    final conversation = await _chatRepository.getConversationById(
      conversationId,
    );
    if (conversation == null)
      throw StateError('Conversation not found after RPC: $conversationId');

    final now = DateTime.now();
    _bundle.store.replaceConversationParticipants(conversation.id, [
      ConversationParticipant(
        id: '${conversation.id}_$userA',
        conversationId: conversation.id,
        userId: userA,
        createdAt: now,
      ),
      ConversationParticipant(
        id: '${conversation.id}_$userB',
        conversationId: conversation.id,
        userId: userB,
        createdAt: now,
      ),
    ]);
    return conversation;
  }

  User _resolveProviderForChat(String providerName, {required bool isOnline}) {
    final existing = _userByName(providerName, role: UserRole.worker);
    if (existing != null) return existing;
    return User(
      id: '',
      displayName: providerName,
      primaryRole: UserRole.worker,
      roles: const <UserRole>[UserRole.worker],
      status: AccountStatus.active,
      email: null,
      age: null,
      avatarUrl: null,
      lastSeenAt: null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  String _inferOtherUserIdFromMessages(String conversationId) {
    final messages = _messagesByConversationId(conversationId);
    for (var i = messages.length - 1; i >= 0; i--) {
      final m = messages[i];
      if (m.senderId.isNotEmpty && m.senderId != _currentUserId)
        return m.senderId;
      final rId = (m.receiverId ?? '').trim();
      if (rId.isNotEmpty && rId != _currentUserId) return rId;
    }
    return '';
  }

  User? _userById(String userId) {
    for (final user in _bundle.store.users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  User? _userByName(String name, {UserRole? role}) {
    for (final user in _bundle.store.users) {
      if (role != null && user.primaryRole != role) continue;
      if (user.displayName == name) return user;
    }
    return null;
  }

  WorkerProfile? _workerProfileByUserId(String userId) {
    for (final profile in _bundle.store.workerProfiles) {
      if (profile.userId == userId) return profile;
    }
    return null;
  }

  List<Message> _messagesByConversationId(String conversationId) {
    return _bundle.store.messages
        .where((m) => m.conversationId == conversationId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  List<String> _participantIdsForConversation(String conversationId) {
    return _bundle.store.conversationParticipants
        .where((item) => item.conversationId == conversationId)
        .map((item) => item.userId)
        .toList(growable: false);
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatLastSeenText(DateTime? lastSeen) {
    if (lastSeen == null) return 'غير متصل';
    final now = DateTime.now();
    final local = lastSeen.toLocal();
    final d = now.difference(local);
    if (d.inMinutes < 1) return 'آخر ظهور الآن';
    if (d.inMinutes < 60) return 'آخر ظهور قبل ${d.inMinutes} د';
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    if (now.year == local.year &&
        now.month == local.month &&
        now.day == local.day) {
      return 'آخر ظهور $hh:$mm';
    }
    final dd = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    return 'آخر ظهور $dd/$mo $hh:$mm';
  }

  Future<Conversation> ensureOrderConversation(Order order) async {
    final existing = await _chatRepository.getOrderConversation(order.id);
    if (existing != null) return existing;

    final now = DateTime.now();
    final conversation = await _chatRepository.createConversation(
      Conversation(
        id: '',
        type: ConversationType.order,
        orderId: order.id,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final participantIds = <String>[order.clientId];
    if ((order.workerId ?? '').isNotEmpty) {
      participantIds.add(order.workerId!);
    }
    final participants = await createConversationParticipants(
      conversation.id,
      participantIds,
    );
    _bundle.store.replaceConversationParticipants(
      conversation.id,
      participants,
    );
    return conversation;
  }

  Future<List<ConversationParticipant>> createConversationParticipants(
    String conversationId,
    List<String> userIds,
  ) async {
    if (conversationId.trim().isEmpty || userIds.isEmpty) {
      return const <ConversationParticipant>[];
    }
    final now = DateTime.now().toIso8601String();
    final payload =
        userIds
            .where((id) => id.trim().isNotEmpty)
            .map(
              (id) => <String, dynamic>{
                'conversation_id': conversationId,
                'user_id': id,
                'created_at': now,
              },
            )
            .toList();
    if (payload.isEmpty) return const <ConversationParticipant>[];
    final rows =
        await SupabaseClientProvider.client
            .from('conversation_participants')
            .insert(payload)
            .select();
    return (rows as List)
        .map(
          (row) =>
              mapConversationParticipantFromDb(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  // ─── Order Message Sending (moved from TasksProvider) ────────────────────

  /// يُرسل رسالة مرتبطة بطلب خدمة (Order). يُنشئ المحادثة تلقائياً إذا لم تكن موجودة.
  Future<void> sendOrderMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required String content,
    String? imageUrl,
    String? receiverId,
    required Future<void> Function(String userId, NotificationModel notif)
    onNotify,
  }) async {
    Conversation? conversation;
    try {
      conversation = _bundle.store.conversations.firstWhere(
        (c) => c.orderId == requestId || c.id == requestId,
      );
    } catch (_) {}

    if (conversation == null) {
      final existing = await _chatRepository.getOrderConversation(requestId);
      if (existing != null) {
        conversation = existing;
      }
    }

    String effectiveReceiverId = receiverId ?? '';

    // If conversation still null, it must be created. We need the Order.
    if (conversation == null) {
      final order = await _bundle.ordersRepository.getOrderById(requestId);
      if (order == null) return; // Silent exit if order really doesn't exist
      conversation = await ensureOrderConversation(order);
      if (effectiveReceiverId.isEmpty) {
        effectiveReceiverId =
            (senderId == order.clientId
                ? (order.workerId ?? '')
                : order.clientId);
      }
    } else {
      if (effectiveReceiverId.isEmpty) {
        final participants = _participantIdsForConversation(conversation.id);
        effectiveReceiverId = participants.firstWhere(
          (id) => id != senderId,
          orElse: () => '',
        );
      }
    }

    final message = Message(
      id: '',
      conversationId: conversation.id,
      senderId: senderId,
      receiverId: effectiveReceiverId.isEmpty ? null : effectiveReceiverId,
      type: imageUrl?.isNotEmpty == true ? MessageType.image : MessageType.text,
      body: content,
      attachmentUrl: imageUrl,
      isRead: false,
      createdAt: DateTime.now(),
    );

    // Optimistic UI for immediate display (temporary message)
    final tempMsg = Message(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversation.id,
      senderId: senderId,
      receiverId: message.receiverId,
      type: message.type,
      body: message.body,
      attachmentUrl: message.attachmentUrl,
      isRead: true, // For sender visual feedback
      createdAt: DateTime.now(),
    );
    _bundle.store.upsertMessage(tempMsg);
    _getMessagesCache.remove(conversation.id);
    _getMessagesCheckSum.remove(conversation.id);
    _getMessagesCache.remove(requestId);
    _getMessagesCheckSum.remove(requestId);
    notifyListeners();

    // FIX: Only subscribe if we are not already subscribed to prevent websocket overhead
    if (_activeConversationChannelId != conversation.id) {
      subscribeToConversation(conversation.id);
    }

    await _chatRepository.sendMessage(message);

    // FIX: Remove optimistic message to prevent duplication race condition
    _bundle.store.messages.removeWhere((m) => m.id == tempMsg.id);
    _getMessagesCache.remove(conversation.id);
    _getMessagesCheckSum.remove(conversation.id);
    _getMessagesCache.remove(requestId);
    _getMessagesCheckSum.remove(requestId);

    if (effectiveReceiverId.isNotEmpty) {
      final preview =
          content.length > 30 ? '${content.substring(0, 30)}...' : content;
      await onNotify(
        effectiveReceiverId,
        NotificationModel(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'رسالة جديدة',
          message: 'رسالة من $senderName: $preview',
          timestamp: DateTime.now(),
          type: NotificationType.newMessage,
          relatedId: requestId,
        ),
      );
    }

    notifyListeners();
  }

  // ─── Realtime Subscriptions (Phase 1) ────────────────────────────────────

  void subscribeToConversation(String idOrOrderId) {
    if (idOrOrderId.trim().isEmpty) return;

    // Resolve the actual conversation ID (UUID) if an Order ID was passed
    String actualConversationId = idOrOrderId;
    try {
      final conversation = _bundle.store.conversations.firstWhere(
        (c) =>
            c.id == idOrOrderId ||
            (c.orderId != null && c.orderId == idOrOrderId),
      );
      if (conversation.id.isNotEmpty) {
        actualConversationId = conversation.id;
      }
    } catch (_) {
      // Fallback to the passed ID if not found
    }

    if (_activeConversationChannelId == actualConversationId) return;

    _messagesChannel?.unsubscribe();
    _activeConversationChannelId = actualConversationId;

    // استخدام فلتر على مستوى قاعدة البيانات لتقليل نقل البيانات (نصيحة المستخدم)
    _messagesChannel =
        SupabaseClientProvider.client
            .channel('public:messages:$actualConversationId')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'messages',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'conversation_id',
                value: actualConversationId,
              ),
              callback: (payload) {
                final newMsg = mapMessageFromDb(
                  Map<String, dynamic>.from(payload.newRecord),
                );

                AppLogger.info(
                  'Received realtime message for conv=$actualConversationId id=${newMsg.id} sender=${newMsg.senderId}',
                );
                // Deduplication: Find and remove optimistic temp message if it exists
                final tempMsgIndex = _bundle.store.messages.indexWhere(
                  (m) =>
                      m.senderId == newMsg.senderId &&
                      m.body == newMsg.body &&
                      m.id.startsWith('temp_'),
                );

                if (tempMsgIndex != -1) {
                  _bundle.store.messages.removeAt(tempMsgIndex);
                }

                final exists = _bundle.store.messages.any(
                  (m) => m.id == newMsg.id,
                );
                if (!exists) {
                  _bundle.store.upsertMessage(newMsg);
                }

                // Invalidate cache
                _getMessagesCache.remove(actualConversationId);
                _getMessagesCheckSum.remove(actualConversationId);
                if (idOrOrderId != actualConversationId) {
                  _getMessagesCache.remove(idOrOrderId);
                  _getMessagesCheckSum.remove(idOrOrderId);
                }
                notifyListeners();
              },
            )
            .subscribe();
  }

  Future<void> unsubscribeFromConversation() async {
    final ch = _messagesChannel;
    _messagesChannel = null;
    _activeConversationChannelId = null;
    if (ch != null) {
      await SupabaseClientProvider.client.removeChannel(ch);
    }
  }

  void subscribeToConversationsList() {
    if (_currentUserId.trim().isEmpty) return;
    _conversationsChannel?.unsubscribe();

    _conversationsChannel =
        SupabaseClientProvider.client
            .channel('public:conversations:$_currentUserId')
            .onPostgresChanges(
              event: PostgresChangeEvent.update,
              schema: 'public',
              table: 'conversations',
              callback: (payload) {
                final updatedConv = mapConversationFromDb(
                  Map<String, dynamic>.from(payload.newRecord),
                );
                _bundle.store.upsertConversation(updatedConv);
                notifyListeners();
              },
            )
            .subscribe();
  }

  Future<void> unsubscribeFromConversationsList() async {
    final ch = _conversationsChannel;
    _conversationsChannel = null;
    if (ch != null) {
      await SupabaseClientProvider.client.removeChannel(ch);
    }
  }

  @override
  void dispose() {
    unsubscribeFromConversation();
    unsubscribeFromConversationsList();
    // Ensure presence heartbeat and channels are stopped when service is disposed.
    unawaited(stopRealtimePresenceTracking());
    super.dispose();
  }
}
