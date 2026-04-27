import '../enums/order_status.dart';
import '../models/order.dart';
import '../models/order_status_history.dart';
import '../models/review.dart';
import 'contracts.dart';

abstract class OrdersRepository {
  Future<Order> createOrder(Order order);

  Future<Order?> getOrderById(String orderId);

  Future<List<Order>> listOrders(OrderQuery query);

  Future<Order> saveOrder(Order order);

  Future<void> assignWorker({
    required String orderId,
    required String workerId,
    required String actorUserId,
  });

  Future<void> transitionOrderStatus({
    required String orderId,
    required OrderStatus toStatus,
    required String actorUserId,
    String? reason,
    Map<String, dynamic> metadata,
  });

  Future<List<OrderStatusHistory>> listOrderHistory(String orderId);

  Future<void> addOrderHistory(OrderStatusHistory history);

  Future<void> saveReview(Review review);

  Future<Review?> getReviewByOrderId(String orderId);

  Future<List<Review>> listWorkerReviews(String workerId);
}
