/// نموذج الإشعار الداخلي
/// يمثل إشعاراً واحداً في نظام الإشعارات
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;
  final String? relatedId; // معرف الطلب أو المحادثة المرتبطة

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
    this.relatedId,
  });

  /// تحويل الإشعار إلى Map للتخزين
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'type': type.toString(),
      'isRead': isRead,
      'relatedId': relatedId,
    };
  }

  /// إنشاء إشعار من Map
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      type: NotificationType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => NotificationType.general,
      ),
      isRead: map['isRead'] ?? false,
      relatedId: map['relatedId'],
    );
  }

  /// الحصول على أيقونة الإشعار حسب النوع
  String get iconName {
    switch (type) {
      case NotificationType.newRequest:
        return 'assignment';
      case NotificationType.requestAccepted:
        return 'check_circle';
      case NotificationType.requestCompleted:
        return 'done_all';
      case NotificationType.newMessage:
        return 'chat';
      case NotificationType.newReview:
        return 'star';
      case NotificationType.system:
        return 'info';
      case NotificationType.general:
        return 'notifications';
    }
  }

  /// الحصول على لون الإشعار حسب النوع
  int get colorValue {
    switch (type) {
      case NotificationType.newRequest:
        return 0xFF1ABC9C; // فيروزي
      case NotificationType.requestAccepted:
        return 0xFF4CAF50; // أخضر
      case NotificationType.requestCompleted:
        return 0xFF2196F3; // أزرق
      case NotificationType.newMessage:
        return 0xFF9C27B0; // بنفسجي
      case NotificationType.newReview:
        return 0xFFFFC107; // أصفر
      case NotificationType.system:
        return 0xFF607D8B; // رمادي
      case NotificationType.general:
        return 0xFF1ABC9C; // فيروزي
    }
  }
}

/// أنواع الإشعارات المدعومة
enum NotificationType {
  newRequest, // طلب جديد (للعامل)
  requestAccepted, // قبول الطلب (لصاحب العمل)
  requestCompleted, // إكمال الطلب (لصاحب العمل)
  newMessage, // رسالة جديدة
  newReview, // تقييم جديد (للعامل)
  system, // إشعار نظام
  general, // إشعار عام
}
