class Review {
  const Review({
    required this.id,
    required this.orderId,
    required this.clientId,
    required this.workerId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final String clientId;
  final String workerId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'clientId': clientId,
      'workerId': workerId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Review.fromMap(Map<String, dynamic> map) {
    double asDouble(dynamic value) {
      if (value is double) return value;
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return Review(
      id: (map['id'] ?? '').toString(),
      orderId: (map['orderId'] ?? '').toString(),
      clientId: (map['clientId'] ?? '').toString(),
      workerId: (map['workerId'] ?? '').toString(),
      rating: asDouble(map['rating']),
      comment: (map['comment'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

