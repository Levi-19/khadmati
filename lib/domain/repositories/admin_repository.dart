import '../enums/user_role.dart';
import '../enums/order_status.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../models/worker_profile.dart';
import 'contracts.dart';

abstract class AdminRepository {
  Future<AdminDashboardMetrics> getDashboardMetrics();

  Future<List<User>> listUsers(UserQuery query);

  Future<List<WorkerProfile>> listPendingWorkers({
    PaginatedRequest pagination = const PaginatedRequest(),
  });

  Future<void> setUserRole({
    required String userId,
    required UserRole primaryRole,
    required List<UserRole> roles,
    required String adminUserId,
  });

  Future<void> setUserAccountStatus({
    required String userId,
    required AccountStatus status,
    required String adminUserId,
    String? reason,
  });

  Future<List<Order>> listOrdersForModeration(OrderQuery query);

  Future<void> forceOrderStatusTransition({
    required String orderId,
    required String adminUserId,
    required OrderStatus toStatus,
    required String reason,
  });

  Future<void> addAuditLog(AuditLogEntry entry);

  Future<List<AuditLogEntry>> listAuditLogs({
    String? adminUserId,
    AuditActionType? actionType,
    PaginatedRequest pagination = const PaginatedRequest(),
  });
}
