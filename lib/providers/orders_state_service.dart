import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../domain/domain.dart';
import '../data/repositories_bundle.dart';
import '../models/notification_model.dart';

class OrdersStateService extends ChangeNotifier {
  final RepositoriesBundle _bundle;
  String _currentUserId = '';
  UserRole _currentRole = UserRole.client;
  String _userFullName = '';

  List<Map<String, dynamic>> _pendingRequests = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _ongoingTasks = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _completedTasks = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _cancelledTasks = <Map<String, dynamic>>[];
  
  int _completedTasksCount = 0;
  double _averageRating = 0;
  List<Map<String, dynamic>> _reviews = <Map<String, dynamic>>[];

  OrdersStateService(this._bundle);

  String get currentUserId => _currentUserId;
  List<Map<String, dynamic>> get pendingRequests => _pendingRequests;
  List<Map<String, dynamic>> get ongoingTasks => _ongoingTasks;
  List<Map<String, dynamic>> get completedTasks => _completedTasks;
  List<Map<String, dynamic>> get cancelledTasks => _cancelledTasks;
  int get completedTasksCount => _completedTasksCount;
  double get averageRating => _averageRating;
  List<Map<String, dynamic>> get reviews => _reviews;

  WorkerRepository get _workerRepository => _bundle.workerRepository;
  ServicesRepository get _servicesRepository => _bundle.servicesRepository;
  UsersRepository get _usersRepository => _bundle.usersRepository;

  void updateUserInfo({String? userId, UserRole? role, String? fullName}) {
    if (userId != null) _currentUserId = userId;
    if (role != null) _currentRole = role;
    if (fullName != null) _userFullName = fullName;
  }

  void updateOrdersData({
    List<Map<String, dynamic>>? pending,
    List<Map<String, dynamic>>? ongoing,
    List<Map<String, dynamic>>? completed,
    List<Map<String, dynamic>>? cancelled,
    int? completedCount,
    double? avgRating,
  }) {
    if (pending != null) _pendingRequests = pending;
    if (ongoing != null) _ongoingTasks = ongoing;
    if (completed != null) _completedTasks = completed;
    if (cancelled != null) _cancelledTasks = cancelled;
    if (completedCount != null) _completedTasksCount = completedCount;
    if (avgRating != null) _averageRating = avgRating;
    notifyListeners();
  }

  void updateReviews(List<Map<String, dynamic>> newReviews) {
    _reviews = newReviews;
    notifyListeners();
  }

  Future<void> refreshReviewsForWorker() async {
    if (_currentUserId.isEmpty || _currentRole != UserRole.worker) {
      _reviews = <Map<String, dynamic>>[];
      _averageRating = 0;
      _completedTasksCount = 0;
      notifyListeners();
      return;
    }

    final workerReviews = await _bundle.ordersRepository.listWorkerReviews(_currentUserId);
    _reviews = workerReviews.map((review) {
      final client = _userById(review.clientId);
      return <String, dynamic>{
        'id': review.id,
        'requestId': review.orderId,
        'rating': review.rating,
        'comment': review.comment,
        'clientName': client?.displayName ?? 'عميل',
        'createdAt': review.createdAt.toIso8601String(),
      };
    }).toList();

    // SPRINT-1 FIX (BUG-6): Do NOT recalculate avg_rating manually.
    // The DB trigger `trg_reviews_refresh_worker_stats` owns avg_rating.
    // Always read it from the worker profile (source of truth = DB).
    final profile = await _workerRepository.getWorkerProfile(_currentUserId);
    _averageRating = profile?.avgRating ?? 0;
    _completedTasksCount = profile?.completedOrdersCount ?? 0;
    notifyListeners();
  }

  Future<void> refreshOrdersAndTasks() async {
    if (_currentUserId.isEmpty) return;
    
    // SPRINT-3 FIX (BUG-5): Fetch orders specifically for the current user with pagination,
    // instead of fetching 1000 global system orders and filtering in Flutter.
    final workerOrdersRaw = await _bundle.ordersRepository.listOrders(
      OrderQuery(workerId: _currentUserId, pagination: const PaginatedRequest(limit: 50)),
    );
    
    final clientOrdersRaw = await _bundle.ordersRepository.listOrders(
      OrderQuery(clientId: _currentUserId, pagination: const PaginatedRequest(limit: 50)),
    );

    final workerOrders = workerOrdersRaw.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _pendingRequests = workerOrders.map(_toRequestMap).toList();

    final clientOrders = clientOrdersRaw.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    _ongoingTasks =
        clientOrders
            .where((o) => _isOngoingStatus(o.status))
            .map(_toClientTaskMap)
            .toList();
    _completedTasks =
        clientOrders
            .where((o) => _isDoneStatus(o.status))
            .map(_toClientTaskMap)
            .toList();
    _cancelledTasks =
        clientOrders
            .where((o) => _isCancelledStatus(o.status))
            .map(_toClientTaskMap)
            .toList();
            
    notifyListeners();
  }

  Map<String, dynamic> _toRequestMap(Order order) {
    final client = _userById(order.clientId);
    final worker = order.workerId == null ? null : _userById(order.workerId!);
    final review = _reviewByOrderId(order.id);

    return <String, dynamic>{
      'id': order.id,
      'orderNo': order.orderNo,
      'clientId': order.clientId,
      'clientName': client?.displayName ?? 'عميل',
      'taskerId': order.workerId ?? '',
      'taskerName': worker?.displayName ?? 'عامل',
      'serviceType': order.serviceName,
      'location': order.locationText,
      'status': _statusToArabic(order.status),
      'notes': order.description,
      'createdAt': order.createdAt.toIso8601String(),
      'acceptedAt': _acceptedAtForOrder(order.id)?.toIso8601String(),
      'isReviewed': review != null,
      'review':
          review == null
              ? null
              : <String, dynamic>{
                'rating': review.rating,
                'comment': review.comment,
                'createdAt': review.createdAt.toIso8601String(),
              },
    };
  }

  Map<String, dynamic> _toClientTaskMap(Order order) {
    final review = _reviewByOrderId(order.id);
    final workerName =
        order.workerId == null
            ? 'غير محدد'
            : (_userById(order.workerId!)?.displayName ?? 'عامل');
    return <String, dynamic>{
      'id': order.id,
      'orderNo': order.orderNo,
      'service': order.serviceName,
      'serviceType': order.serviceName,
      'location': order.locationText,
      'date': _formatDateOnly(order.createdAt),
      'createdAt': order.createdAt.toIso8601String(),
      'status': _statusToArabic(order.status),
      'tabStatus': _statusForTaskTab(order.status),
      'tasker': workerName,
      'isReviewed': review != null,
      'rating': review?.rating,
      'reviewComment': review?.comment,
    };
  }

  User? _userById(String userId) {
    for (final user in _bundle.store.users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  Review? _reviewByOrderId(String orderId) {
    for (final review in _bundle.store.reviews) {
      if (review.orderId == orderId) return review;
    }
    return null;
  }

  DateTime? _acceptedAtForOrder(String orderId) {
    final accepted =
        _bundle.store.orderHistories
            .where(
              (h) => h.orderId == orderId && h.toStatus == OrderStatus.accepted,
            )
            .toList();
    if (accepted.isEmpty) return null;
    accepted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return accepted.first.createdAt;
  }

  bool _isOngoingStatus(OrderStatus status) {
    return status == OrderStatus.created ||
        status == OrderStatus.pendingWorkerAcceptance ||
        status == OrderStatus.accepted ||
        status == OrderStatus.onTheWay ||
        status == OrderStatus.inProgress ||
        status == OrderStatus.workSubmitted ||
        status == OrderStatus.clientConfirmed;
  }

  bool _isDoneStatus(OrderStatus status) {
    return status == OrderStatus.completed || status == OrderStatus.closed;
  }

  bool _isCancelledStatus(OrderStatus status) {
    return status == OrderStatus.rejectedByWorker ||
        status == OrderStatus.cancelledByClient ||
        status == OrderStatus.cancelledByWorker ||
        status == OrderStatus.cancelledByAdmin ||
        status == OrderStatus.expired;
  }

  String _statusForTaskTab(OrderStatus status) {
    if (_isDoneStatus(status)) return 'مكتملة';
    if (_isCancelledStatus(status)) return 'ملغاة';
    return 'قيد التنفيذ';
  }

  String _statusToArabic(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingWorkerAcceptance:
      case OrderStatus.created:
        return 'قيد الانتظار';
      case OrderStatus.accepted:
      case OrderStatus.onTheWay:
        return 'مقبول';
      case OrderStatus.inProgress:
      case OrderStatus.workSubmitted:
      case OrderStatus.clientConfirmed:
        return 'قيد التنفيذ';
      case OrderStatus.completed:
      case OrderStatus.closed:
        return 'مكتمل';
      case OrderStatus.rejectedByWorker:
        return 'مرفوض';
      case OrderStatus.cancelledByClient:
      case OrderStatus.cancelledByWorker:
      case OrderStatus.cancelledByAdmin:
      case OrderStatus.expired:
        return 'ملغاة';
    }
  }

  OrderStatus _statusFromArabic(String status, {required OrderStatus current}) {
    switch (status.trim()) {
      case 'مقبول':
        return OrderStatus.accepted;
      case 'مرفوض':
        return OrderStatus.rejectedByWorker;
      case 'قيد التنفيذ':
        return OrderStatus.inProgress;
      case 'مكتمل':
      case 'مكتملة':
        return OrderStatus.completed;
      case 'ملغاة':
        return _currentRole == UserRole.client
            ? OrderStatus.cancelledByClient
            : OrderStatus.cancelledByWorker;
      case 'قيد الانتظار':
        return OrderStatus.pendingWorkerAcceptance;
      default:
        return current;
    }
  }

  String _formatDateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void clearOrdersData() {
    _pendingRequests.clear();
    _ongoingTasks.clear();
    _completedTasks.clear();
    _cancelledTasks.clear();
    _completedTasksCount = 0;
    _averageRating = 0;
    _reviews.clear();
    notifyListeners();
  }

  // --- Order Lifecycle Methods ---

  Future<void> sendRequest({
    required String clientId,
    required String clientName,
    required String serviceType,
    required String location,
    required String taskerId,
    String? notes,
    required Function(String userId, NotificationModel notif) onNotify,
    required Future<void> Function(String workerId) syncWorkerCache,
    required Future<void> Function() syncServicesCache,
  }) async {
    final now = DateTime.now();
    final resolvedClientId = await _resolveClientId(
      incomingClientId: clientId,
      fallbackName: clientName,
    );
    if (resolvedClientId.trim().isEmpty) {
      throw Exception('تعذر تحديد حساب العميل');
    }
    
    final resolvedService = await _resolveServiceForRequest(
      serviceName: serviceType,
      workerId: taskerId,
      syncWorkerCache: syncWorkerCache,
      syncServicesCache: syncServicesCache,
    );
    if (resolvedService == null) {
      throw Exception('الخدمة غير موجودة في قاعدة البيانات');
    }

    final order = Order(
      id: '',
      orderNo: _nextOrderNo(),
      clientId: resolvedClientId,
      workerId: taskerId,
      serviceId: resolvedService.id,
      serviceName: resolvedService.name,
      title: resolvedService.name,
      description: notes ?? '',
      locationText: location,
      status: OrderStatus.pendingWorkerAcceptance,
      createdAt: now,
      updatedAt: now,
    );

    final savedOrder = await _bundle.ordersRepository.createOrder(order);
    
    onNotify(
      taskerId,
      NotificationModel(
        id: 'notif_${now.millisecondsSinceEpoch}',
        title: 'طلب خدمة جديد',
        message: 'لديك طلب جديد من $clientName لخدمة $serviceType',
        timestamp: now,
        type: NotificationType.newRequest,
        relatedId: savedOrder.id,
      ),
    );

    await refreshOrdersAndTasks();
  }

  Future<void> updateOrderStatus(
    String requestId,
    String newStatus,
    {required Function(String userId, NotificationModel notif) onNotify}
  ) async {
    final order = await _bundle.ordersRepository.getOrderById(requestId);
    if (order == null) return;
    final toStatus = _statusFromArabic(newStatus, current: order.status);

    if (order.status != toStatus) {
      if (!OrderStateMachine.canTransition(order.status, toStatus)) {
        debugPrint('Blocked illegal transition: ${order.status} -> $toStatus');
        return;
      }
      await _bundle.ordersRepository.transitionOrderStatus(
        orderId: requestId,
        toStatus: toStatus,
        actorUserId: _currentUserId,
      );
    }

    if (newStatus == 'مقبول') {
      onNotify(
        order.clientId,
        NotificationModel(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'تم قبول طلبك',
          message: 'قام ${_userFullName.isEmpty ? 'العامل' : _userFullName} بقبول طلب الخدمة',
          timestamp: DateTime.now(),
          type: NotificationType.requestAccepted,
          relatedId: requestId,
        ),
      );
    }

    await refreshOrdersAndTasks();
  }

  Future<void> completeOrder(
    String requestId,
    {required Function(String userId, NotificationModel notif) onNotify,
     required Future<void> Function(String? workerId) incrementWorkerCount}
  ) async {
    final order = await _bundle.ordersRepository.getOrderById(requestId);
    if (order == null) return;

    if (!OrderStateMachine.canTransition(order.status, OrderStatus.completed)) {
      debugPrint('Blocked illegal transition to completed from: ${order.status}');
      return;
    }

    await _bundle.ordersRepository.transitionOrderStatus(
      orderId: requestId,
      toStatus: OrderStatus.completed,
      actorUserId: _currentUserId,
    );

    onNotify(
      order.clientId,
      NotificationModel(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        title: 'تم إنجاز طلبك',
        message: 'قام ${_userFullName.isEmpty ? 'العامل' : _userFullName} بإنجاز الخدمة بنجاح. يمكنك الآن تقييم التجربة.',
        timestamp: DateTime.now(),
        type: NotificationType.requestCompleted,
        relatedId: requestId,
      ),
    );

    await incrementWorkerCount(order.workerId);
    await refreshOrdersAndTasks();
  }

  Future<void> submitReview({
    required String requestId,
    required double rating,
    required String comment,
    required String clientName,
    required Function(String userId, NotificationModel notif) onNotify,
    required Future<void> Function() refreshReviews,
  }) async {
    final order = await _bundle.ordersRepository.getOrderById(requestId);
    if (order == null || order.workerId == null) return;

    final review = Review(
      id: '',
      orderId: requestId,
      clientId: order.clientId,
      workerId: order.workerId!,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );
    await _bundle.ordersRepository.saveReview(review);

    onNotify(
      order.workerId!,
      NotificationModel(
        id: '',
        title: 'تقييم جديد',
        message: 'قام $clientName بتقييم خدمتك بـ ${rating.toStringAsFixed(1)} نجوم',
        timestamp: DateTime.now(),
        type: NotificationType.newReview,
        relatedId: requestId,
      ),
    );

    await refreshReviews();
  }

  Future<String> _resolveClientId({
    required String incomingClientId,
    required String fallbackName,
  }) async {
    final trimmed = incomingClientId.trim();
    if (trimmed.isNotEmpty) {
      final existing = await _usersRepository.getUserById(trimmed);
      if (existing != null) return trimmed;
    }
    return _currentUserId;
  }

  Future<Service?> _resolveServiceForRequest({
    required String serviceName,
    required String workerId,
    required Future<void> Function(String workerId) syncWorkerCache,
    required Future<void> Function() syncServicesCache,
  }) async {
    final trimmed = serviceName.trim();
    if (trimmed.isEmpty) return null;
    
    final serviceId = await _resolveServiceIdByName(trimmed);
    if (serviceId != null && serviceId.trim().isNotEmpty) {
      final service = _bundle.store.services.firstWhere(
        (item) => item.id == serviceId,
        orElse: () => Service(id: '', name: '', category: '', createdAt: DateTime.now(), updatedAt: DateTime.now()),
      );
      if (service.id.isNotEmpty) return service;
    }

    if (workerId.trim().isNotEmpty) {
      try {
        await syncWorkerCache(workerId);
        if (_bundle.store.services.isEmpty) {
          await syncServicesCache();
        }
        final link = _bundle.store.workerServices.firstWhere(
          (item) => item.workerUserId == workerId,
          orElse: () => WorkerService(id: '', workerUserId: '', serviceId: '', createdAt: DateTime.now()),
        );
        if (link.serviceId.isNotEmpty) {
          final service = _bundle.store.services.firstWhere(
            (item) => item.id == link.serviceId,
            orElse: () => Service(id: '', name: '', category: '', createdAt: DateTime.now(), updatedAt: DateTime.now()),
          );
          if (service.id.isNotEmpty) return service;
        }
      } catch (_) {}
    }
    return null;
  }

  Future<String?> _resolveServiceIdByName(String serviceName) async {
    final trimmed = serviceName.trim();
    if (trimmed.isEmpty) return null;
    final existing = _bundle.store.services.firstWhere(
      (service) => service.name.trim() == trimmed,
      orElse: () => Service(id: '', name: '', category: '', createdAt: DateTime.now(), updatedAt: DateTime.now()),
    );
    if (existing.id.isNotEmpty) return existing.id;

    // Delegate to repository
    final services = await _servicesRepository.listActiveServices();
    final match = services.firstWhere(
      (s) => s.name.trim() == trimmed,
      orElse: () => Service(id: '', name: '', category: '', createdAt: DateTime.now(), updatedAt: DateTime.now()),
    );
    if (match.id.isNotEmpty) {
      _bundle.store.upsertService(match);
      return match.id;
    }
    return null;
  }

  String _nextOrderNo() {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return 'TK-$stamp';
  }

  // ─── Reviews Profile Queries (moved from TasksProvider) ───────────────────

  /// أحدث [limit] تقييم مرتبة من الأحدث للأقدم.
  List<Map<String, dynamic>> getRecentReviews({int limit = 5}) {
    final sorted = List<Map<String, dynamic>>.from(_reviews)
      ..sort((a, b) => (b['createdAt'] ?? '').compareTo(a['createdAt'] ?? ''));
    return sorted.take(limit).toList();
  }

  /// يجلب من DB جميع تقييمات العامل [workerId] ويضيفها للـ Store.
  Future<void> loadWorkerReviewsForProfile(String workerId) async {
    if (workerId.trim().isEmpty) return;
    if (_bundle.store.users.isEmpty) {
      await _usersRepository.listUsers(const UserQuery(pagination: PaginatedRequest(limit: 1000)));
    }
    await _bundle.ordersRepository.listWorkerReviews(workerId);
    notifyListeners();
  }

  /// يُعيد قائمة تقييمات عامل بعينه مع اسم العميل من الـ Store.
  List<Map<String, dynamic>> getWorkerReviewsForProfile(String workerId) {
    final list = _bundle.store.reviews
        .where((r) => r.workerId == workerId)
        .map((r) {
          User? client;
          for (final u in _bundle.store.users) {
            if (u.id == r.clientId) { client = u; break; }
          }
          return <String, dynamic>{
            'id': r.id,
            'orderId': r.orderId,
            'rating': r.rating,
            'comment': r.comment,
            'clientName': (client?.displayName.trim().isNotEmpty ?? false)
                ? client!.displayName
                : 'مستخدم',
            'createdAt': r.createdAt.toIso8601String(),
          };
        })
        .toList();
    list.sort((a, b) => (b['createdAt'] ?? '').compareTo(a['createdAt'] ?? ''));
    return list;
  }
}

