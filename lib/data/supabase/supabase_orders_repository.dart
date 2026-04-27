import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/domain.dart';
import '../local/local_memory_store.dart';
import 'supabase_client_provider.dart';
import 'supabase_mappers.dart';
import '../../utils/app_logger.dart';

class SupabaseOrdersRepository implements OrdersRepository {
  SupabaseOrdersRepository({LocalMemoryStore? store})
    : _store = store,
      _client = SupabaseClientProvider.client;

  final LocalMemoryStore? _store;
  final SupabaseClient _client;

  @override
  Future<Order> createOrder(Order order) async {
    AppLogger.info(
      'createOrder start: id=${order.id} client=${order.clientId}',
    );
    final payload = mapOrderToDb(order);
    if (order.id.trim().isEmpty) {
      payload.remove('id');
    }
    final row = await _client.from('orders').insert(payload).select().single();
    final saved = mapOrderFromDb(Map<String, dynamic>.from(row));
    _store?.upsertOrder(saved);
    AppLogger.info('createOrder saved: id=${saved.id} status=${saved.status}');

    await addOrderHistory(
      OrderStatusHistory(
        id: '',
        orderId: saved.id,
        fromStatus: OrderStatus.created,
        toStatus: saved.status,
        changedByUserId: saved.clientId,
        changedByAdminId: null,
        reason: 'order_created',
        metadata: const <String, dynamic>{'source': 'createOrder'},
        createdAt: saved.createdAt,
      ),
    );
    return saved;
  }

  @override
  Future<Order?> getOrderById(String orderId) async {
    AppLogger.info('getOrderById: $orderId');
    if (orderId.trim().isEmpty) return null;
    final row =
        await _client.from('orders').select().eq('id', orderId).maybeSingle();
    if (row == null) return null;
    final order = mapOrderFromDb(Map<String, dynamic>.from(row));
    _store?.upsertOrder(order);
    AppLogger.info('getOrderById: found id=${order.id}');
    return order;
  }

  @override
  Future<List<Order>> listOrders(OrderQuery query) async {
    AppLogger.info(
      'listOrders: client=${query.clientId} worker=${query.workerId} status=${query.status} search=${query.search}',
    );
    var request = _client.from('orders').select();
    if ((query.clientId ?? '').trim().isNotEmpty) {
      request = request.eq('client_id', query.clientId!);
    }
    if ((query.workerId ?? '').trim().isNotEmpty) {
      request = request.eq('worker_id', query.workerId!);
    }
    if (query.status != null) {
      request = request.eq('status', query.status!.value);
    }
    if ((query.search ?? '').trim().isNotEmpty) {
      final search = query.search!.trim().replaceAll('%', r'\%');
      request = request.or('order_no.ilike.%$search%,title.ilike.%$search%');
    }

    final start = query.pagination.offset;
    final end = start + query.pagination.limit - 1;
    final rows = await request
        .order('created_at', ascending: false)
        .range(start, end);
    final orders =
        (rows as List)
            .map((row) => mapOrderFromDb(Map<String, dynamic>.from(row)))
            .toList();

    AppLogger.info('listOrders: returned ${orders.length} orders');

    if (_store != null) {
      _store.orders
        ..clear()
        ..addAll(orders);
    }
    return orders;
  }

  @override
  Future<Order> saveOrder(Order order) async {
    AppLogger.info('saveOrder: id=${order.id}');
    final payload = mapOrderToDb(order);
    final row = await _client.from('orders').upsert(payload).select().single();
    final saved = mapOrderFromDb(Map<String, dynamic>.from(row));
    _store?.upsertOrder(saved);
    AppLogger.info('saveOrder: saved id=${saved.id}');
    return saved;
  }

  @override
  Future<void> assignWorker({
    required String orderId,
    required String workerId,
    required String actorUserId,
  }) async {
    AppLogger.info(
      'assignWorker: orderId=$orderId workerId=$workerId actor=$actorUserId',
    );
    if (orderId.trim().isEmpty || workerId.trim().isEmpty) return;
    await _client
        .from('orders')
        .update({
          'worker_id': workerId,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', orderId);
  }

  @override
  Future<void> transitionOrderStatus({
    required String orderId,
    required OrderStatus toStatus,
    required String actorUserId,
    String? reason,
    Map<String, dynamic> metadata = const <String, dynamic>{},
  }) async {
    AppLogger.info(
      'transitionOrderStatus: orderId=$orderId to=${toStatus.value} actor=$actorUserId reason=$reason',
    );
    if (orderId.trim().isEmpty) return;
    final rpcResult = await _client.rpc(
      'transition_order_status',
      params: <String, dynamic>{
        'p_order_id': orderId,
        'p_to_status': toStatus.value,
        'p_reason': reason,
        'p_metadata': metadata,
      },
    );
    final row = switch (rpcResult) {
      Map<String, dynamic> map => map,
      List list when list.isNotEmpty && list.first is Map<String, dynamic> =>
        Map<String, dynamic>.from(list.first as Map),
      _ => null,
    };
    if (row != null) {
      final saved = mapOrderFromDb(Map<String, dynamic>.from(row));
      _store?.upsertOrder(saved);
      AppLogger.info(
        'transitionOrderStatus: saved id=${saved.id} status=${saved.status}',
      );
    }
  }

  @override
  Future<List<OrderStatusHistory>> listOrderHistory(String orderId) async {
    if (orderId.trim().isEmpty) return const <OrderStatusHistory>[];
    final rows = await _client
        .from('order_status_history')
        .select()
        .eq('order_id', orderId)
        .order('created_at', ascending: true);
    final histories =
        (rows as List)
            .map((row) => mapOrderHistoryFromDb(Map<String, dynamic>.from(row)))
            .toList();
    if (_store != null) {
      _store.orderHistories
        ..removeWhere((h) => h.orderId == orderId)
        ..addAll(histories);
    }
    return histories;
  }

  @override
  Future<void> addOrderHistory(OrderStatusHistory history) async {
    AppLogger.info(
      'addOrderHistory: orderId=${history.orderId} from=${history.fromStatus} to=${history.toStatus}',
    );
    final payload = <String, dynamic>{
      'order_id': history.orderId,
      'from_status': history.fromStatus.value,
      'to_status': history.toStatus.value,
      'changed_by_user_id': history.changedByUserId,
      'changed_by_admin_id': history.changedByAdminId,
      'reason': history.reason,
      'metadata': history.metadata,
      'created_at': history.createdAt.toIso8601String(),
    };
    final row =
        await _client
            .from('order_status_history')
            .insert(payload)
            .select()
            .single();
    final saved = mapOrderHistoryFromDb(Map<String, dynamic>.from(row));
    _store?.addOrderHistory(saved);
    AppLogger.info('addOrderHistory saved: id=${saved.id}');
  }

  @override
  Future<void> saveReview(Review review) async {
    AppLogger.info(
      'saveReview: orderId=${review.orderId} client=${review.clientId} worker=${review.workerId} rating=${review.rating}',
    );
    final payload = <String, dynamic>{
      'id': review.id.isEmpty ? null : review.id,
      'order_id': review.orderId,
      'client_id': review.clientId,
      'worker_id': review.workerId,
      'rating': review.rating,
      'comment': review.comment,
      'created_at': review.createdAt.toIso8601String(),
    };
    payload.removeWhere((key, value) => value == null);
    final row = await _client.from('reviews').upsert(payload).select().single();
    final saved = mapReviewFromDb(Map<String, dynamic>.from(row));
    _store?.upsertReview(saved);
    AppLogger.info('saveReview saved: id=${saved.id}');
  }

  @override
  Future<Review?> getReviewByOrderId(String orderId) async {
    if (orderId.trim().isEmpty) return null;
    final row =
        await _client
            .from('reviews')
            .select()
            .eq('order_id', orderId)
            .maybeSingle();
    if (row == null) return null;
    final review = mapReviewFromDb(Map<String, dynamic>.from(row));
    _store?.upsertReview(review);
    return review;
  }

  @override
  Future<List<Review>> listWorkerReviews(String workerId) async {
    if (workerId.trim().isEmpty) return const <Review>[];
    final rows = await _client
        .from('reviews')
        .select()
        .eq('worker_id', workerId)
        .order('created_at', ascending: false);
    final reviews =
        (rows as List)
            .map((row) => mapReviewFromDb(Map<String, dynamic>.from(row)))
            .toList();
    if (_store != null) {
      _store.reviews
        ..removeWhere((r) => r.workerId == workerId)
        ..addAll(reviews);
    }
    return reviews;
  }
}
