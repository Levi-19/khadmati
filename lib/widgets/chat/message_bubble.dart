import 'package:flutter/material.dart';
import '../../utils/image_utils.dart';

class ChatMessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isMe;
  final Color turquoiseColor;
  final String Function(String) formatTime;

  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.turquoiseColor,
    required this.formatTime,
  });

  @override
  Widget build(BuildContext context) {
    final messageText = (message['content'] ?? message['text'] ?? '').toString();
    final rawTime = (message['timestamp'] ?? message['time'] ?? '').toString();
    final messageImage = (message['imageUrl'] ?? '').toString();

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? turquoiseColor : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: [
                  if (!isMe)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    messageText,
                    style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15, height: 1.4),
                  ),
                  if (messageImage.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: buildImageByPath(
                        messageImage,
                        bucket: 'chat-attachments',
                        width: double.infinity,
                        height: 150,
                        accentColor: turquoiseColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(formatTime(rawTime), style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message['isRead'] == true ? Icons.done_all : Icons.check,
                    size: 14,
                    color: message['isRead'] == true ? turquoiseColor : Colors.grey.shade400,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
