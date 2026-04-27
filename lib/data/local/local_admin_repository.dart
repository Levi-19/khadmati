import '../../domain/domain.dart';
import 'local_memory_store.dart';

class LocalAdminRepository implements AdminRepository {
  LocalAdminRepository(this._store);

  final LocalMemoryStore _store;

  @override
  Future<AdminDashboardMetrics> getDashboardMetrics() async {
    final totalUsers = _store.users.length;
    final totalWorkers =
        _store.users.where((u) => u.primaryRole == UserRole.worker).length;
    final pendingWorkers =
        _store.workerProfiles.where((p) => !p.activatedByAdmin).length;
    final totalOrders = _store.orders.length;
    final pendingOrders =
        _store.orders
            .where((o) => o.status == OrderStatus.pendingWorkerAcceptance)
            .length;
    final inProgressOrders =
        _store.orders.where((o) => o.status == OrderStatus.inProgress).length;
    final completedOrders =
        _store.orders.where((o) => o.status == OrderStatus.completed).length;

    return AdminDashboardMetrics(
      totalUsers: totalUsers,
      totalWorkers: totalWorkers,
      pendingWorkers: pendingWorkers,
      totalOrders: totalOrders,
      pendingOrders: pendingOrders,
      inProgressOrders: inProgressOrders,
      completedOrders: completedOrders,
    );
  }

  @override
  Future<List<User>> listUsers(UserQuery query) async {
    var result = List<User>.from(_store.users);

    if (query.role != null) {
      result =
          result
              .where(
                (u) =>
                    u.primaryRole == query.role || u.roles.contains(query.role),
              )
              .toList();
    }
    if (query.status != null) {
      result = result.where((u) => u.status == query.status).toList();
    }
    if ((query.search ?? '').trim().isNotEmpty) {
      final search = query.search!.trim().toLowerCase();
      result =
          result.where((u) {
            return u.displayName.toLowerCase().contains(search) ||
                (u.email ?? '').toLowerCase().contains(search);
          }).toList();
    }

    final start = query.pagination.offset.clamp(0, result.length);
    final end = (start + query.pagination.limit).clamp(0, result.length);
    return result.sublist(start, end);
  }

  @override
  Future<List<WorkerProfile>> listPendingWorkers({
    PaginatedRequest pagination = const PaginatedRequest(),
  }) async {
    final result =
        _store.workerProfiles.where((p) => !p.activatedByAdmin).toList();
    final start = pagination.offset.clamp(0, result.length);
    final end = (start + pagination.limit).clamp(0, result.length);
    return result.sublist(start, end);
  }

  @override
  Future<void> setUserRole({
    required String userId,
    required UserRole primaryRole,
    required List<UserRole> roles,
    required String adminUserId,
  }) async {
    final index = _store.users.indexWhere((u) => u.id == userId);
    if (index == -1) return;
    final old = _store.users[index];
    final updated = User(
      id: old.id,
      displayName: old.displayName,
      primaryRole: primaryRole,
      roles: roles,
      status: old.status,
      email: old.email,
      age: old.age,
      avatarUrl: old.avatarUrl,
      lastSeenAt: old.lastSeenAt,
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    _store.upsertUser(updated);
    await addAuditLog(
      AuditLogEntry(
        id: _store.nextId('audit'),
        adminUserId: adminUserId,
        actionType: AuditActionType.reviewWorkerKyc,
        targetType: 'user',
        targetId: userId,
        reason: 'Role updated',
        metadata: {
          'primaryRole': primaryRole.value,
          'roles': roles.map((e) => e.value).toList(),
        },
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> setUserAccountStatus({
    required String userId,
    required AccountStatus status,
    required String adminUserId,
    String? reason,
  }) async {
    final index = _store.users.indexWhere((u) => u.id == userId);
    if (index == -1) return;
    final old = _store.users[index];
    final updated = User(
      id: old.id,
      displayName: old.displayName,
      primaryRole: old.primaryRole,
      roles: old.roles,
      status: status,
      email: old.email,
      age: old.age,
      avatarUrl: old.avatarUrl,
      lastSeenAt: old.lastSeenAt,
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    _store.upsertUser(updated);
    await addAuditLog(
      AuditLogEntry(
        id: _store.nextId('audit'),
        adminUserId: adminUserId,
        actionType: _statusToAuditAction(status),
        targetType: 'user',
        targetId: userId,
        reason: reason,
        createdAt: DateTime.now(),
      ),
    );
  }

  AuditActionType _statusToAuditAction(AccountStatus status) {
    switch (status) {
      case AccountStatus.active:
        return AuditActionType.activateUser;
      case AccountStatus.suspended:
        return AuditActionType.suspendUser;
      case AccountStatus.banned:
        return AuditActionType.banUser;
      case AccountStatus.pending:
      case AccountStatus.deleted:
        return AuditActionType.reviewWorkerKyc;
    }
  }

  @override
  Future<List<Order>> listOrdersForModeration(OrderQuery query) async {
    var result = List<Order>.from(_store.orders);
    if ((query.workerId ?? '').isNotEmpty) {
      result = result.where((o) => o.workerId == query.workerId).toList();
    }
    if ((query.clientId ?? '').isNotEmpty) {
      result = result.where((o) => o.clientId == query.clientId).toList();
    }
    if (query.status != null) {
      result = result.where((o) => o.status == query.status).toList();
    }
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final start = query.pagination.offset.clamp(0, result.length);
    final end = (start + query.pagination.limit).clamp(0, result.length);
    return result.sublist(start, end);
  }

  @override
  Future<void> forceOrderStatusTransition({
    required String orderId,
    required String adminUserId,
    required OrderStatus toStatus,
    required String reason,
  }) async {
    final order = _store.orders.where((o) => o.id == orderId).toList();
    if (order.isEmpty) return;
    final old = order.first;
    final updated = Order(
      id: old.id,
      orderNo: old.orderNo,
      clientId: old.clientId,
      workerId: old.workerId,
      serviceId: old.serviceId,
      serviceName: old.serviceName,
      title: old.title,
      description: old.description,
      locationText: old.locationText,
      locationLat: old.locationLat,
      locationLng: old.locationLng,
      scheduledStartAt: old.scheduledStartAt,
      scheduledEndAt: old.scheduledEndAt,
      status: toStatus,
      statusReason: reason,
      estimatedPrice: old.estimatedPrice,
      finalPrice: old.finalPrice,
      currency: old.currency,
      cancelledBy: old.cancelledBy,
      cancelledAt: old.cancelledAt,
      completedAt:
          toStatus == OrderStatus.completed ? DateTime.now() : old.completedAt,
      closedAt: toStatus == OrderStatus.closed ? DateTime.now() : old.closedAt,
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    _store.upsertOrder(updated);
    _store.addOrderHistory(
      OrderStatusHistory(
        id: _store.nextId('hist'),
        orderId: old.id,
        fromStatus: old.status,
        toStatus: toStatus,
        changedByAdminId: adminUserId,
        reason: reason,
        createdAt: DateTime.now(),
      ),
    );
    await addAuditLog(
      AuditLogEntry(
        id: _store.nextId('audit'),
        adminUserId: adminUserId,
        actionType: AuditActionType.updateOrderStatus,
        targetType: 'order',
        targetId: old.id,
        reason: reason,
        metadata: {'toStatus': toStatus.value},
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> addAuditLog(AuditLogEntry entry) async {
    _store.addAuditLog(entry);
  }

  @override
  Future<List<AuditLogEntry>> listAuditLogs({
    String? adminUserId,
    AuditActionType? actionType,
    PaginatedRequest pagination = const PaginatedRequest(),
  }) async {
    var result = List<AuditLogEntry>.from(_store.auditLogs);
    if ((adminUserId ?? '').isNotEmpty) {
      result = result.where((a) => a.adminUserId == adminUserId).toList();
    }
    if (actionType != null) {
      result = result.where((a) => a.actionType == actionType).toList();
    }
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final start = pagination.offset.clamp(0, result.length);
    final end = (start + pagination.limit).clamp(0, result.length);
    return result.sublist(start, end);
  }
}
