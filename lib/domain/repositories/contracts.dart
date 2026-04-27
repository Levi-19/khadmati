import '../enums/order_status.dart';
import '../enums/user_role.dart';

class PaginatedRequest {
  const PaginatedRequest({this.limit = 20, this.offset = 0});

  final int limit;
  final int offset;
}

class UserQuery {
  const UserQuery({
    this.role,
    this.status,
    this.search,
    this.pagination = const PaginatedRequest(),
  });

  final UserRole? role;
  final AccountStatus? status;
  final String? search;
  final PaginatedRequest pagination;
}

class OrderQuery {
  const OrderQuery({
    this.clientId,
    this.workerId,
    this.status,
    this.search,
    this.pagination = const PaginatedRequest(),
  });

  final String? clientId;
  final String? workerId;
  final OrderStatus? status;
  final String? search;
  final PaginatedRequest pagination;
}

class ConversationQuery {
  const ConversationQuery({
    this.participantId,
    this.orderId,
    this.pagination = const PaginatedRequest(),
  });

  final String? participantId;
  final String? orderId;
  final PaginatedRequest pagination;
}

class AdminDashboardMetrics {
  const AdminDashboardMetrics({
    required this.totalUsers,
    required this.totalWorkers,
    required this.pendingWorkers,
    required this.totalOrders,
    required this.pendingOrders,
    required this.inProgressOrders,
    required this.completedOrders,
  });

  final int totalUsers;
  final int totalWorkers;
  final int pendingWorkers;
  final int totalOrders;
  final int pendingOrders;
  final int inProgressOrders;
  final int completedOrders;
}

enum AuditActionType {
  activateUser,
  suspendUser,
  banUser,
  unbanUser,
  reviewWorkerKyc,
  updateOrderStatus,
  broadcastNotification,
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.adminUserId,
    required this.actionType,
    required this.targetType,
    required this.targetId,
    this.reason,
    this.metadata = const <String, dynamic>{},
    required this.createdAt,
  });

  final String id;
  final String adminUserId;
  final AuditActionType actionType;
  final String targetType;
  final String targetId;
  final String? reason;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
}
