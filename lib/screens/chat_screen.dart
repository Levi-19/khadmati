import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';
import '../utils/image_utils.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final provider = context.read<TasksProvider>();
    unawaited(provider.touchCurrentUserPresence());
    provider.subscribeToConversationsList();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (mounted) {
        unawaited(context.read<TasksProvider>().touchCurrentUserPresence());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // SPRINT-5: Use context.select for granular rebuilds
    final currentConversations = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.getChatConversations());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(AppIcons.arrowBack),
        ),
        title: Text('المحادثات', style: AppTypography.headline3),
      ),
      body: _buildConversationList(currentConversations),
    );
  }

  Widget _buildConversationList(List<Map<String, dynamic>> conversations) {
    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('لا توجد محادثات بعد', style: AppTypography.bodyText1.copyWith(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: conversations.length,
      padding: const EdgeInsets.symmetric(vertical: 8),
      separatorBuilder: (context, index) => const Divider(height: 1, indent: 80),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        final bool isUnread = conversation['unreadCount'] != null && (conversation['unreadCount'] as int) > 0;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Stack(
            children: [
              _buildConversationAvatar(conversation, radius: 28),
              if (conversation['isOnline'] == true)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  conversation['providerName'] ?? '',
                  style: AppTypography.bodyText1.copyWith(
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ),
              Text(
                conversation['time'] ?? '',
                style: AppTypography.caption.copyWith(
                  color: isUnread ? AppColors.primary : Colors.grey,
                ),
              ),
            ],
          ),
          subtitle: Row(
            children: [
              Expanded(
                child: Text(
                  conversation['lastMessage'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyText2.copyWith(
                    color: isUnread ? Colors.black87 : Colors.grey.shade600,
                    fontWeight: isUnread ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
              if (isUnread)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${conversation['unreadCount']}',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          onTap: () {
            Navigator.pushNamed(
              context,
              '/chat_details',
              arguments: <String, dynamic>{
                'requestId': conversation['orderId'],
                'otherPartyId': conversation['otherPartyId'],
                'otherPartyName': conversation['providerName'],
                'otherPartyStatus': conversation['isOnline'] == true ? 'متصل الآن' : conversation['lastSeenText'],
              },
            );
          },
        );
      },
    );
  }

  Widget _buildConversationAvatar(
    Map<String, dynamic>? conversation, {
    required double radius,
  }) {
    final avatarPath =
        (conversation?['providerAvatar'] ?? '').toString().trim();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.secondary,
      child: ClipOval(
        child: buildImageByPath(
          avatarPath,
          bucket: 'avatars',
          width: radius * 2,
          height: radius * 2,
          placeholder: Icon(
            Icons.person,
            size: radius,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    context.read<TasksProvider>().unsubscribeFromConversationsList();
    super.dispose();
  }
}
