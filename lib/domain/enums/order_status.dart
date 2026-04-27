enum OrderStatus {
  created,
  pendingWorkerAcceptance,
  accepted,
  onTheWay,
  inProgress,
  workSubmitted,
  clientConfirmed,
  completed,
  closed,
  rejectedByWorker,
  cancelledByClient,
  cancelledByWorker,
  cancelledByAdmin,
  expired,
}

extension OrderStatusX on OrderStatus {
  String get value {
    switch (this) {
      case OrderStatus.created:
        return 'created';
      case OrderStatus.pendingWorkerAcceptance:
        return 'pendingWorkerAcceptance';
      case OrderStatus.accepted:
        return 'accepted';
      case OrderStatus.onTheWay:
        return 'onTheWay';
      case OrderStatus.inProgress:
        return 'inProgress';
      case OrderStatus.workSubmitted:
        return 'workSubmitted';
      case OrderStatus.clientConfirmed:
        return 'clientConfirmed';
      case OrderStatus.completed:
        return 'completed';
      case OrderStatus.closed:
        return 'closed';
      case OrderStatus.rejectedByWorker:
        return 'rejectedByWorker';
      case OrderStatus.cancelledByClient:
        return 'cancelledByClient';
      case OrderStatus.cancelledByWorker:
        return 'cancelledByWorker';
      case OrderStatus.cancelledByAdmin:
        return 'cancelledByAdmin';
      case OrderStatus.expired:
        return 'expired';
    }
  }

  static OrderStatus fromValue(String value) {
    for (final status in OrderStatus.values) {
      if (status.value == value) return status;
    }
    return OrderStatus.created;
  }
}
