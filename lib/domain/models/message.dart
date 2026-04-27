enum MessageType { text, image, file, system }

extension MessageTypeX on MessageType {
  String get value {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.file:
        return 'file';
      case MessageType.system:
        return 'system';
    }
  }

  static MessageType fromValue(String value) {
    for (final item in MessageType.values) {
      if (item.value == value) return item;
    }
    return MessageType.text;
  }
}

class Message {
  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.receiverId,
    required this.type,
    required this.body,
    this.attachmentUrl,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String? receiverId;
  final MessageType type;
  final String body;
  final String? attachmentUrl;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'receiverId': receiverId,
      'type': type.value,
      'body': body,
      'attachmentUrl': attachmentUrl,
      'isRead': isRead,
      'readAt': readAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    return Message(
      id: (map['id'] ?? '').toString(),
      conversationId: (map['conversationId'] ?? '').toString(),
      senderId: (map['senderId'] ?? '').toString(),
      receiverId: map['receiverId']?.toString(),
      type: MessageTypeX.fromValue((map['type'] ?? '').toString()),
      body: (map['body'] ?? '').toString(),
      attachmentUrl: map['attachmentUrl']?.toString(),
      isRead: map['isRead'] == true,
      readAt: parseNullableDate(map['readAt']),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

