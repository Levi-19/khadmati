enum AppNotificationType { order, chat, review, system, admin }

extension AppNotificationTypeX on AppNotificationType {
  String get value {
    switch (this) {
      case AppNotificationType.order:
        return 'order';
      case AppNotificationType.chat:
        return 'chat';
      case AppNotificationType.review:
        return 'review';
      case AppNotificationType.system:
        return 'system';
      case AppNotificationType.admin:
        return 'admin';
    }
  }

  static AppNotificationType fromValue(String value) {
    for (final item in AppNotificationType.values) {
      if (item.value == value) return item;
    }
    return AppNotificationType.system;
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.recipientUserId,
    this.senderUserId,
    required this.type,
    required this.title,
    required this.body,
    this.relatedOrderId,
    this.relatedConversationId,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String recipientUserId;
  final String? senderUserId;
  final AppNotificationType type;
  final String title;
  final String body;
  final String? relatedOrderId;
  final String? relatedConversationId;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipientUserId': recipientUserId,
      'senderUserId': senderUserId,
      'type': type.value,
      'title': title,
      'body': body,
      'relatedOrderId': relatedOrderId,
      'relatedConversationId': relatedConversationId,
      'isRead': isRead,
      'readAt': readAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    return AppNotification(
      id: (map['id'] ?? '').toString(),
      recipientUserId: (map['recipientUserId'] ?? '').toString(),
      senderUserId: map['senderUserId']?.toString(),
      type: AppNotificationTypeX.fromValue((map['type'] ?? '').toString()),
      title: (map['title'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      relatedOrderId: map['relatedOrderId']?.toString(),
      relatedConversationId: map['relatedConversationId']?.toString(),
      isRead: map['isRead'] == true,
      readAt: parseNullableDate(map['readAt']),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

