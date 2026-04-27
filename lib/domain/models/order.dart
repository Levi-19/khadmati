import '../enums/order_status.dart';

class Order {
  const Order({
    required this.id,
    required this.orderNo,
    required this.clientId,
    this.workerId,
    required this.serviceId,
    required this.serviceName,
    required this.title,
    required this.description,
    required this.locationText,
    this.locationLat,
    this.locationLng,
    this.scheduledStartAt,
    this.scheduledEndAt,
    required this.status,
    this.statusReason,
    this.estimatedPrice,
    this.finalPrice,
    this.currency = 'YER',
    this.cancelledBy,
    this.cancelledAt,
    this.completedAt,
    this.closedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String orderNo;
  final String clientId;
  final String? workerId;
  final String serviceId;
  final String serviceName;
  final String title;
  final String description;
  final String locationText;
  final double? locationLat;
  final double? locationLng;
  final DateTime? scheduledStartAt;
  final DateTime? scheduledEndAt;
  final OrderStatus status;
  final String? statusReason;
  final double? estimatedPrice;
  final double? finalPrice;
  final String currency;
  final String? cancelledBy;
  final DateTime? cancelledAt;
  final DateTime? completedAt;
  final DateTime? closedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderNo': orderNo,
      'clientId': clientId,
      'workerId': workerId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'title': title,
      'description': description,
      'locationText': locationText,
      'locationLat': locationLat,
      'locationLng': locationLng,
      'scheduledStartAt': scheduledStartAt?.toIso8601String(),
      'scheduledEndAt': scheduledEndAt?.toIso8601String(),
      'status': status.value,
      'statusReason': statusReason,
      'estimatedPrice': estimatedPrice,
      'finalPrice': finalPrice,
      'currency': currency,
      'cancelledBy': cancelledBy,
      'cancelledAt': cancelledAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    double? asNullableDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return Order(
      id: (map['id'] ?? '').toString(),
      orderNo: (map['orderNo'] ?? '').toString(),
      clientId: (map['clientId'] ?? '').toString(),
      workerId: map['workerId']?.toString(),
      serviceId: (map['serviceId'] ?? '').toString(),
      serviceName: (map['serviceName'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      locationText: (map['locationText'] ?? '').toString(),
      locationLat: asNullableDouble(map['locationLat']),
      locationLng: asNullableDouble(map['locationLng']),
      scheduledStartAt: parseNullableDate(map['scheduledStartAt']),
      scheduledEndAt: parseNullableDate(map['scheduledEndAt']),
      status: OrderStatusX.fromValue((map['status'] ?? '').toString()),
      statusReason: map['statusReason']?.toString(),
      estimatedPrice: asNullableDouble(map['estimatedPrice']),
      finalPrice: asNullableDouble(map['finalPrice']),
      currency: (map['currency'] ?? 'YER').toString(),
      cancelledBy: map['cancelledBy']?.toString(),
      cancelledAt: parseNullableDate(map['cancelledAt']),
      completedAt: parseNullableDate(map['completedAt']),
      closedAt: parseNullableDate(map['closedAt']),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

