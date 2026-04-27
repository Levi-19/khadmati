import 'dart:collection';

import 'enums/order_status.dart';

class OrderStateMachine {
  static final Map<OrderStatus, Set<OrderStatus>> _transitions =
      UnmodifiableMapView<OrderStatus, Set<OrderStatus>>({
        OrderStatus.created: {OrderStatus.pendingWorkerAcceptance},
        OrderStatus.pendingWorkerAcceptance: {
          OrderStatus.accepted,
          OrderStatus.rejectedByWorker,
          OrderStatus.expired,
        },
        OrderStatus.accepted: {
          OrderStatus.onTheWay,
          OrderStatus.inProgress,
          OrderStatus.completed,
          OrderStatus.cancelledByClient,
          OrderStatus.cancelledByWorker,
          OrderStatus.cancelledByAdmin,
        },
        OrderStatus.onTheWay: {
          OrderStatus.inProgress,
          OrderStatus.cancelledByClient,
          OrderStatus.cancelledByWorker,
          OrderStatus.cancelledByAdmin,
        },
        OrderStatus.inProgress: {
          OrderStatus.workSubmitted,
          OrderStatus.completed,
          OrderStatus.cancelledByAdmin,
        },
        OrderStatus.workSubmitted: {
          OrderStatus.clientConfirmed,
          OrderStatus.cancelledByAdmin,
        },
        OrderStatus.clientConfirmed: {OrderStatus.completed},
        OrderStatus.completed: {OrderStatus.closed},
        OrderStatus.rejectedByWorker: const <OrderStatus>{},
        OrderStatus.expired: const <OrderStatus>{},
        OrderStatus.cancelledByClient: const <OrderStatus>{},
        OrderStatus.cancelledByWorker: const <OrderStatus>{},
        OrderStatus.cancelledByAdmin: const <OrderStatus>{},
        OrderStatus.closed: const <OrderStatus>{},
      });

  static bool canTransition(OrderStatus from, OrderStatus to) {
    return _transitions[from]?.contains(to) == true;
  }

  static Set<OrderStatus> nextStates(OrderStatus from) {
    return _transitions[from] ?? const <OrderStatus>{};
  }
}
