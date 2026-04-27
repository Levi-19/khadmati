import '../enums/order_status.dart';

class OrderStatusHistory {
  const OrderStatusHistory({
    required this.id,
    required this.orderId,
    required this.fromStatus,
    required this.toStatus,
    this.changedByUserId,
    this.changedByAdminId,
    this.reason,
    this.metadata = const <String, dynamic>{},
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final OrderStatus fromStatus;
  final OrderStatus toStatus;
  final String? changedByUserId;
  final String? changedByAdminId;
  final String? reason;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'fromStatus': fromStatus.value,
      'toStatus': toStatus.value,
      'changedByUserId': changedByUserId,
      'changedByAdminId': changedByAdminId,
      'reason': reason,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderStatusHistory.fromMap(Map<String, dynamic> map) {
    return OrderStatusHistory(
      id: (map['id'] ?? '').toString(),
      orderId: (map['orderId'] ?? '').toString(),
      fromStatus: OrderStatusX.fromValue((map['fromStatus'] ?? '').toString()),
      toStatus: OrderStatusX.fromValue((map['toStatus'] ?? '').toString()),
      changedByUserId: map['changedByUserId']?.toString(),
      changedByAdminId: map['changedByAdminId']?.toString(),
      reason: map['reason']?.toString(),
      metadata: Map<String, dynamic>.from(
        map['metadata'] as Map? ?? const <String, dynamic>{},
      ),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

