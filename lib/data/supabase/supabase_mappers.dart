import '../../domain/domain.dart';

List<String> _parseStringList(dynamic value) {
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  return const <String>[];
}

User mapUserFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'displayName': row['display_name'] ?? '',
    'primaryRole': row['primary_role'] ?? '',
    'roles': _parseStringList(row['roles']),
    'status': row['status'] ?? '',
    'email': row['email'],
    'age': row['age'],
    'avatarUrl': row['avatar_url'],
    'lastSeenAt': row['last_seen_at'],
    'createdAt': row['created_at'],
    'updatedAt': row['updated_at'],
  };
  return User.fromMap(map);
}

Map<String, dynamic> mapUserToDb(User user) {
  return <String, dynamic>{
    'id': user.id,
    'display_name': user.displayName,
    'primary_role': user.primaryRole.value,
    'roles': user.roles.map((e) => e.value).toList(),
    'status': user.status.value,
    'email': user.email,
    'age': user.age,
    'avatar_url': user.avatarUrl,
    'last_seen_at': user.lastSeenAt?.toIso8601String(),
    'created_at': user.createdAt.toIso8601String(),
    'updated_at': user.updatedAt.toIso8601String(),
  };
}

WorkerProfile mapWorkerProfileFromDb(
  Map<String, dynamic> row, {
  List<String> professions = const <String>[],
}) {
  final map = <String, dynamic>{
    'userId': row['user_id'],
    'bio': row['bio'] ?? '',
    'governorate': row['governorate'] ?? '',
    'city': row['city'] ?? '',
    'workGovernorate': row['work_governorate'] ?? row['governorate'] ?? '',
    'workCity': row['work_city'] ?? row['city'] ?? '',
    'professions': professions,
    'yearsExperience': row['years_experience'] ?? 0,
    'isAvailable': row['is_available'] ?? false,
    'isOnline': row['is_online'] ?? false,
    'avgRating': row['avg_rating'] ?? 0,
    'completedOrdersCount': row['completed_orders_count'] ?? 0,
    'activatedByAdmin': row['activated_by_admin'] ?? false,
    'createdAt': row['created_at'],
    'updatedAt': row['updated_at'],
  };
  return WorkerProfile.fromMap(map);
}

Map<String, dynamic> mapWorkerProfileToDb(WorkerProfile profile) {
  return <String, dynamic>{
    'user_id': profile.userId,
    'bio': profile.bio,
    'governorate': profile.governorate,
    'city': profile.city,
    'work_governorate': profile.workGovernorate,
    'work_city': profile.workCity,
    'years_experience': profile.yearsExperience,
    'is_available': profile.isAvailable,
    'is_online': profile.isOnline,
    // NOTE: avg_rating and completed_orders_count are intentionally excluded.
    // They are owned by the DB trigger `trg_reviews_refresh_worker_stats`.
    // Writing them from Flutter would corrupt the trigger-calculated values.
    'activated_by_admin': profile.activatedByAdmin,
    'created_at': profile.createdAt.toIso8601String(),
    'updated_at': profile.updatedAt.toIso8601String(),
  };
}

ClientProfile mapClientProfileFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'userId': row['user_id'],
    'defaultGovernorate': row['default_governorate'],
    'defaultCity': row['default_city'],
    'defaultAddress': row['default_address'],
    'createdAt': row['created_at'],
    'updatedAt': row['updated_at'],
  };
  return ClientProfile.fromMap(map);
}

Map<String, dynamic> mapClientProfileToDb(ClientProfile profile) {
  return <String, dynamic>{
    'user_id': profile.userId,
    'default_governorate': profile.defaultGovernorate,
    'default_city': profile.defaultCity,
    'default_address': profile.defaultAddress,
    'created_at': profile.createdAt.toIso8601String(),
    'updated_at': profile.updatedAt.toIso8601String(),
  };
}

Service mapServiceFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'name': row['name'] ?? '',
    'category': row['category'] ?? '',
    'description': row['description'],
    'isActive': row['is_active'] ?? true,
    'createdAt': row['created_at'],
    'updatedAt': row['updated_at'],
  };
  return Service.fromMap(map);
}

WorkerService mapWorkerServiceFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'workerUserId': row['worker_user_id'],
    'serviceId': row['service_id'],
    'createdAt': row['created_at'],
  };
  return WorkerService.fromMap(map);
}

WorkerArea mapWorkerAreaFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'workerUserId': row['worker_user_id'],
    'governorate': row['governorate'],
    'city': row['city'],
    'createdAt': row['created_at'],
  };
  return WorkerArea.fromMap(map);
}

Order mapOrderFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'orderNo': row['order_no'],
    'clientId': row['client_id'],
    'workerId': row['worker_id'],
    'serviceId': row['service_id'],
    'serviceName': row['service_name'],
    'title': row['title'],
    'description': row['description'],
    'locationText': row['location_text'],
    'locationLat': row['location_lat'],
    'locationLng': row['location_lng'],
    'scheduledStartAt': row['scheduled_start_at'],
    'scheduledEndAt': row['scheduled_end_at'],
    'status': row['status'],
    'statusReason': row['status_reason'],
    'estimatedPrice': row['estimated_price'],
    'finalPrice': row['final_price'],
    'currency': row['currency'],
    'cancelledBy': row['cancelled_by'],
    'cancelledAt': row['cancelled_at'],
    'completedAt': row['completed_at'],
    'closedAt': row['closed_at'],
    'createdAt': row['created_at'],
    'updatedAt': row['updated_at'],
  };
  return Order.fromMap(map);
}

Map<String, dynamic> mapOrderToDb(Order order) {
  return <String, dynamic>{
    'id': order.id,
    'order_no': order.orderNo,
    'client_id': order.clientId,
    'worker_id': order.workerId,
    'service_id': order.serviceId,
    'service_name': order.serviceName,
    'title': order.title,
    'description': order.description,
    'location_text': order.locationText,
    'location_lat': order.locationLat,
    'location_lng': order.locationLng,
    'scheduled_start_at': order.scheduledStartAt?.toIso8601String(),
    'scheduled_end_at': order.scheduledEndAt?.toIso8601String(),
    'status': order.status.value,
    'status_reason': order.statusReason,
    'estimated_price': order.estimatedPrice,
    'final_price': order.finalPrice,
    'currency': order.currency,
    'cancelled_by': order.cancelledBy,
    'cancelled_at': order.cancelledAt?.toIso8601String(),
    'completed_at': order.completedAt?.toIso8601String(),
    'closed_at': order.closedAt?.toIso8601String(),
    'created_at': order.createdAt.toIso8601String(),
    'updated_at': order.updatedAt.toIso8601String(),
  };
}

OrderStatusHistory mapOrderHistoryFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'orderId': row['order_id'],
    'fromStatus': row['from_status'],
    'toStatus': row['to_status'],
    'changedByUserId': row['changed_by_user_id'],
    'changedByAdminId': row['changed_by_admin_id'],
    'reason': row['reason'],
    'metadata': row['metadata'] ?? const <String, dynamic>{},
    'createdAt': row['created_at'],
  };
  return OrderStatusHistory.fromMap(map);
}

Review mapReviewFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'orderId': row['order_id'],
    'clientId': row['client_id'],
    'workerId': row['worker_id'],
    'rating': row['rating'],
    'comment': row['comment'],
    'createdAt': row['created_at'],
  };
  return Review.fromMap(map);
}

Conversation mapConversationFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'type': row['type'],
    'orderId': row['order_id'],
    'lastMessageId': row['last_message_id'],
    'createdAt': row['created_at'],
    'updatedAt': row['updated_at'],
  };
  return Conversation.fromMap(map);
}

ConversationParticipant mapConversationParticipantFromDb(
  Map<String, dynamic> row,
) {
  final map = <String, dynamic>{
    'id': row['id'],
    'conversationId': row['conversation_id'],
    'userId': row['user_id'],
    'createdAt': row['created_at'],
  };
  return ConversationParticipant.fromMap(map);
}

Message mapMessageFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'conversationId': row['conversation_id'],
    'senderId': row['sender_id'],
    'receiverId': row['receiver_id'],
    'type': row['type'],
    'body': row['body'],
    'attachmentUrl': row['attachment_url'],
    'isRead': row['is_read'] ?? false,
    'readAt': row['read_at'],
    'createdAt': row['created_at'],
  };
  return Message.fromMap(map);
}

AppNotification mapNotificationFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'recipientUserId': row['recipient_user_id'],
    'senderUserId': row['sender_user_id'],
    'type': row['type'],
    'title': row['title'],
    'body': row['body'],
    'relatedOrderId': row['related_order_id'],
    'relatedConversationId': row['related_conversation_id'],
    'isRead': row['is_read'] ?? false,
    'readAt': row['read_at'],
    'createdAt': row['created_at'],
  };
  return AppNotification.fromMap(map);
}

WorkerPortfolioItem mapWorkerPortfolioItemFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'workerUserId': row['worker_user_id'],
    'title': row['title'],
    'description': row['description'],
    'createdAt': row['created_at'],
    'updatedAt': row['updated_at'],
  };
  return WorkerPortfolioItem.fromMap(map);
}

WorkerPortfolioImage mapWorkerPortfolioImageFromDb(Map<String, dynamic> row) {
  final map = <String, dynamic>{
    'id': row['id'],
    'portfolioItemId': row['portfolio_item_id'],
    'imagePath': row['image_path'],
    'sortOrder': row['sort_order'],
    'createdAt': row['created_at'],
  };
  return WorkerPortfolioImage.fromMap(map);
}
