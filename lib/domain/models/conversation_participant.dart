class ConversationParticipant {
  const ConversationParticipant({
    required this.id,
    required this.conversationId,
    required this.userId,
    required this.createdAt,
  });

  final String id;
  final String conversationId;
  final String userId;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ConversationParticipant.fromMap(Map<String, dynamic> map) {
    return ConversationParticipant(
      id: (map['id'] ?? '').toString(),
      conversationId: (map['conversationId'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
