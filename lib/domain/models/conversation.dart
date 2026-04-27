enum ConversationType { order, direct, support }

extension ConversationTypeX on ConversationType {
  String get value {
    switch (this) {
      case ConversationType.order:
        return 'order';
      case ConversationType.direct:
        return 'direct';
      case ConversationType.support:
        return 'support';
    }
  }

  static ConversationType fromValue(String value) {
    for (final item in ConversationType.values) {
      if (item.value == value) return item;
    }
    return ConversationType.order;
  }
}

class Conversation {
  const Conversation({
    required this.id,
    required this.type,
    this.orderId,
    this.lastMessageId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final ConversationType type;
  final String? orderId;
  final String? lastMessageId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.value,
      'orderId': orderId,
      'lastMessageId': lastMessageId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Conversation.fromMap(Map<String, dynamic> map) {
    return Conversation(
      id: (map['id'] ?? '').toString(),
      type: ConversationTypeX.fromValue((map['type'] ?? '').toString()),
      orderId: map['orderId']?.toString(),
      lastMessageId: map['lastMessageId']?.toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
