import '../../domain/domain.dart';

class LocalMemoryStore {
  LocalMemoryStore._({bool seed = true}) {
    if (seed) {
      _seedIfNeeded();
    }
  }

  static final LocalMemoryStore instance = LocalMemoryStore._();
  static LocalMemoryStore createEmpty() => LocalMemoryStore._(seed: false);

  final List<User> users = <User>[];
  final List<WorkerProfile> workerProfiles = <WorkerProfile>[];
  final List<ClientProfile> clientProfiles = <ClientProfile>[];
  final List<Service> services = <Service>[];
  final List<WorkerService> workerServices = <WorkerService>[];
  final List<WorkerArea> workerAreas = <WorkerArea>[];
  final List<Order> orders = <Order>[];
  final List<OrderStatusHistory> orderHistories = <OrderStatusHistory>[];
  final List<Conversation> conversations = <Conversation>[];
  final List<ConversationParticipant> conversationParticipants =
      <ConversationParticipant>[];
  final List<Message> messages = <Message>[];
  final List<AppNotification> notifications = <AppNotification>[];
  final List<Review> reviews = <Review>[];
  final List<WorkerPortfolioItem> workerPortfolioItems =
      <WorkerPortfolioItem>[];
  final List<WorkerPortfolioImage> workerPortfolioImages =
      <WorkerPortfolioImage>[];
  final List<AuditLogEntry> auditLogs = <AuditLogEntry>[];

  final Map<String, String> passwordByUserId = <String, String>{};
  String? currentUserId;

  int _idCounter = 1000;

  String nextId(String prefix) {
    _idCounter += 1;
    return '${prefix}_$_idCounter';
  }

  void upsertUser(User user) {
    final index = users.indexWhere((e) => e.id == user.id);
    if (index == -1) {
      users.add(user);
    } else {
      users[index] = user;
    }
  }

  void upsertWorkerProfile(WorkerProfile profile) {
    final index = workerProfiles.indexWhere((e) => e.userId == profile.userId);
    if (index == -1) {
      workerProfiles.add(profile);
    } else {
      workerProfiles[index] = profile;
    }
  }

  void upsertClientProfile(ClientProfile profile) {
    final index = clientProfiles.indexWhere((e) => e.userId == profile.userId);
    if (index == -1) {
      clientProfiles.add(profile);
    } else {
      clientProfiles[index] = profile;
    }
  }

  void upsertService(Service service) {
    final index = services.indexWhere((e) => e.id == service.id);
    if (index == -1) {
      services.add(service);
    } else {
      services[index] = service;
    }
  }

  void replaceWorkerServices(String workerUserId, List<WorkerService> items) {
    workerServices.removeWhere((e) => e.workerUserId == workerUserId);
    workerServices.addAll(items);
  }

  void replaceWorkerAreas(String workerUserId, List<WorkerArea> items) {
    workerAreas.removeWhere((e) => e.workerUserId == workerUserId);
    workerAreas.addAll(items);
  }

  void upsertOrder(Order order) {
    final index = orders.indexWhere((e) => e.id == order.id);
    if (index == -1) {
      orders.add(order);
    } else {
      orders[index] = order;
    }
  }

  void upsertConversation(Conversation conversation) {
    final index = conversations.indexWhere((e) => e.id == conversation.id);
    if (index == -1) {
      conversations.add(conversation);
    } else {
      conversations[index] = conversation;
    }
  }

  void replaceConversationParticipants(
    String conversationId,
    List<ConversationParticipant> items,
  ) {
    conversationParticipants.removeWhere(
      (item) => item.conversationId == conversationId,
    );
    conversationParticipants.addAll(items);
  }

  void upsertMessage(Message message) {
    final index = messages.indexWhere((e) => e.id == message.id);
    if (index == -1) {
      messages.add(message);
    } else {
      messages[index] = message;
    }
  }

  void upsertNotification(AppNotification notification) {
    final index = notifications.indexWhere((e) => e.id == notification.id);
    if (index == -1) {
      notifications.add(notification);
    } else {
      notifications[index] = notification;
    }
  }

  void upsertReview(Review review) {
    final index = reviews.indexWhere((e) => e.id == review.id);
    if (index == -1) {
      reviews.add(review);
    } else {
      reviews[index] = review;
    }
  }

  void upsertWorkerPortfolioItem(WorkerPortfolioItem item) {
    final index = workerPortfolioItems.indexWhere((e) => e.id == item.id);
    if (index == -1) {
      workerPortfolioItems.add(item);
    } else {
      workerPortfolioItems[index] = item;
    }
  }

  void replaceWorkerPortfolioImages(
    String portfolioItemId,
    List<WorkerPortfolioImage> items,
  ) {
    workerPortfolioImages.removeWhere(
      (image) => image.portfolioItemId == portfolioItemId,
    );
    workerPortfolioImages.addAll(items);
  }

  void deleteWorkerPortfolioItem(String itemId) {
    workerPortfolioItems.removeWhere((item) => item.id == itemId);
    workerPortfolioImages.removeWhere((image) => image.portfolioItemId == itemId);
  }

  void addOrderHistory(OrderStatusHistory history) {
    orderHistories.add(history);
  }

  void addAuditLog(AuditLogEntry log) {
    auditLogs.add(log);
  }

  void _seedIfNeeded() {
    if (users.isNotEmpty) return;
    final now = DateTime.now();

    final admin = User(
      id: 'admin_1',
      displayName: 'مدير النظام',
      primaryRole: UserRole.admin,
      roles: const [UserRole.admin],
      status: AccountStatus.active,
      email: 'admin@tasker.local',
      age: 35,
      avatarUrl: null,
      lastSeenAt: now,
      createdAt: now,
      updatedAt: now,
    );
    upsertUser(admin);
    passwordByUserId[admin.id] = 'Admin@123';

    final client1 = User(
      id: 'client_1',
      displayName: 'محمد مجاهد',
      primaryRole: UserRole.client,
      roles: const [UserRole.client],
      status: AccountStatus.active,
      email: 'mohamed.mujahed@khadamati.app',
      age: 30,
      avatarUrl: null,
      lastSeenAt: now,
      createdAt: now,
      updatedAt: now,
    );
    final client2 = User(
      id: 'client_2',
      displayName: 'مريم العميل',
      primaryRole: UserRole.client,
      roles: const [UserRole.client],
      status: AccountStatus.active,
      email: 'maryam.client@khadamati.app',
      age: 27,
      avatarUrl: null,
      lastSeenAt: now,
      createdAt: now,
      updatedAt: now,
    );
    upsertUser(client1);
    upsertUser(client2);
    passwordByUserId[client1.id] = 'mohamm123';
    passwordByUserId[client2.id] = 'mohamm123';
    currentUserId = client1.id;

    final worker1 = User(
      id: 'worker_1',
      displayName: 'مازن القاضي',
      primaryRole: UserRole.worker,
      roles: const [UserRole.worker],
      status: AccountStatus.active,
      email: 'mazen.worker@khadamati.app',
      age: 38,
      avatarUrl: null,
      lastSeenAt: now,
      createdAt: now,
      updatedAt: now,
    );
    final worker2 = User(
      id: 'worker_2',
      displayName: 'محمد فضل',
      primaryRole: UserRole.worker,
      roles: const [UserRole.worker],
      status: AccountStatus.active,
      email: 'mohamed.fadl@khadamati.app',
      age: 33,
      avatarUrl: null,
      lastSeenAt: now,
      createdAt: now,
      updatedAt: now,
    );
    final worker3 = User(
      id: 'worker_3',
      displayName: 'نبيل السقاف',
      primaryRole: UserRole.worker,
      roles: const [UserRole.worker],
      status: AccountStatus.suspended,
      email: 'nabil.saqaf@khadamati.app',
      age: 29,
      avatarUrl: null,
      lastSeenAt: now,
      createdAt: now,
      updatedAt: now,
    );
    upsertUser(worker1);
    upsertUser(worker2);
    upsertUser(worker3);
    passwordByUserId[worker1.id] = 'Tasker@123';
    passwordByUserId[worker2.id] = '987987';
    passwordByUserId[worker3.id] = 'Tasker@123';

    upsertClientProfile(
      ClientProfile(
        userId: client1.id,
        defaultGovernorate: 'صنعاء',
        defaultCity: 'السبعين',
        defaultAddress: 'شارع حدة',
        createdAt: now,
        updatedAt: now,
      ),
    );
    upsertClientProfile(
      ClientProfile(
        userId: client2.id,
        defaultGovernorate: 'عدن',
        defaultCity: 'المنصورة',
        defaultAddress: 'حي القاهرة',
        createdAt: now,
        updatedAt: now,
      ),
    );

    upsertService(
      Service(
        id: 'srv_construction',
        name: 'بناء عظم',
        category: 'مهن التشييد والترميم والحدادة',
        description: 'أعمال البناء والعظم والترميم',
        createdAt: now,
        updatedAt: now,
      ),
    );
    upsertService(
      Service(
        id: 'srv_electric',
        name: 'تمديدات كهرباء',
        category: 'الكهرباء والسباكة والشبكات',
        description: 'تمديدات وصيانة كهربائية',
        createdAt: now,
        updatedAt: now,
      ),
    );
    upsertService(
      Service(
        id: 'srv_tailor',
        name: 'خياطة رجالية',
        category: 'الخدمات الحرفية',
        description: 'تفصيل وخياطة ملابس رجالية',
        createdAt: now,
        updatedAt: now,
      ),
    );

    upsertWorkerProfile(
      WorkerProfile(
        userId: worker1.id,
        bio: 'عامل بناء محترف.',
        governorate: 'صنعاء',
        city: 'السبعين',
        workGovernorate: 'صنعاء',
        workCity: 'السبعين',
        professions: const ['عامل بناء عظم'],
        yearsExperience: 11,
        isAvailable: true,
        isOnline: true,
        avgRating: 4.7,
        completedOrdersCount: 186,
        activatedByAdmin: true,
        createdAt: now,
        updatedAt: now,
      ),
    );
    upsertWorkerProfile(
      WorkerProfile(
        userId: worker2.id,
        bio: 'فني كهرباء مباني.',
        governorate: 'صنعاء',
        city: 'حدة',
        workGovernorate: 'صنعاء',
        workCity: 'حدة',
        professions: const ['كهربائي مباني'],
        yearsExperience: 9,
        isAvailable: true,
        isOnline: true,
        avgRating: 4.9,
        completedOrdersCount: 210,
        activatedByAdmin: true,
        createdAt: now,
        updatedAt: now,
      ),
    );
    upsertWorkerProfile(
      WorkerProfile(
        userId: worker3.id,
        bio: 'خياط رجالي بخبرة.',
        governorate: 'عدن',
        city: 'المعلا',
        workGovernorate: 'عدن',
        workCity: 'المعلا',
        professions: const ['خياط ملابس رجالية'],
        yearsExperience: 5,
        isAvailable: false,
        isOnline: false,
        avgRating: 4.3,
        completedOrdersCount: 73,
        activatedByAdmin: false,
        createdAt: now,
        updatedAt: now,
      ),
    );

    replaceWorkerAreas(worker1.id, <WorkerArea>[
      WorkerArea(
        id: 'wra_1',
        workerUserId: worker1.id,
        governorate: 'صنعاء',
        createdAt: now,
      ),
      WorkerArea(
        id: 'wra_2',
        workerUserId: worker1.id,
        governorate: 'ذمار',
        createdAt: now,
      ),
    ]);
    replaceWorkerAreas(worker2.id, <WorkerArea>[
      WorkerArea(
        id: 'wra_3',
        workerUserId: worker2.id,
        governorate: 'صنعاء',
        createdAt: now,
      ),
      WorkerArea(
        id: 'wra_4',
        workerUserId: worker2.id,
        governorate: 'عمران',
        createdAt: now,
      ),
    ]);
    replaceWorkerAreas(worker3.id, <WorkerArea>[
      WorkerArea(
        id: 'wra_5',
        workerUserId: worker3.id,
        governorate: 'عدن',
        createdAt: now,
      ),
      WorkerArea(
        id: 'wra_6',
        workerUserId: worker3.id,
        governorate: 'لحج',
        createdAt: now,
      ),
    ]);

    replaceWorkerServices(worker1.id, <WorkerService>[
      WorkerService(
        id: 'wrs_1',
        workerUserId: worker1.id,
        serviceId: 'srv_construction',
        createdAt: now,
      ),
    ]);
    replaceWorkerServices(worker2.id, <WorkerService>[
      WorkerService(
        id: 'wrs_2',
        workerUserId: worker2.id,
        serviceId: 'srv_electric',
        createdAt: now,
      ),
    ]);
    replaceWorkerServices(worker3.id, <WorkerService>[
      WorkerService(
        id: 'wrs_3',
        workerUserId: worker3.id,
        serviceId: 'srv_tailor',
        createdAt: now,
      ),
    ]);

    final order1 = Order(
      id: 'order_1',
      orderNo: 'TK-0001',
      clientId: client1.id,
      workerId: worker1.id,
      serviceId: 'srv_construction',
      serviceName: 'بناء عظم',
      title: 'صب قواعد',
      description: 'تنفيذ قواعد منزل دور واحد',
      locationText: 'صنعاء - حدة',
      status: OrderStatus.pendingWorkerAcceptance,
      createdAt: now.subtract(const Duration(hours: 5)),
      updatedAt: now.subtract(const Duration(hours: 5)),
    );
    final order2 = Order(
      id: 'order_2',
      orderNo: 'TK-0002',
      clientId: client2.id,
      workerId: worker2.id,
      serviceId: 'srv_electric',
      serviceName: 'تمديدات كهرباء',
      title: 'تمديد شقة',
      description: 'تمديد كامل لشقة 3 غرف',
      locationText: 'عدن - المنصورة',
      status: OrderStatus.inProgress,
      createdAt: now.subtract(const Duration(days: 1)),
      updatedAt: now.subtract(const Duration(hours: 2)),
    );
    final order3 = Order(
      id: 'order_3',
      orderNo: 'TK-0003',
      clientId: client1.id,
      workerId: worker2.id,
      serviceId: 'srv_electric',
      serviceName: 'صيانة أعطال',
      title: 'عطل قاطع رئيسي',
      description: 'فصل متكرر في القاطع الرئيسي',
      locationText: 'صنعاء - السبعين',
      status: OrderStatus.completed,
      completedAt: now.subtract(const Duration(days: 3)),
      createdAt: now.subtract(const Duration(days: 4)),
      updatedAt: now.subtract(const Duration(days: 3)),
    );
    final order4 = Order(
      id: 'order_4',
      orderNo: 'TK-0004',
      clientId: client1.id,
      workerId: worker1.id,
      serviceId: 'srv_construction',
      serviceName: 'ترميم جدار',
      title: 'ترميم جدار خارجي',
      description: 'ترميم الشقوق وإعادة اللياسة لجدار خارجي بطول 6 متر',
      locationText: 'صنعاء - بيت بوس',
      status: OrderStatus.cancelledByClient,
      cancelledBy: client1.id,
      cancelledAt: now.subtract(const Duration(days: 2, hours: 3)),
      createdAt: now.subtract(const Duration(days: 2, hours: 8)),
      updatedAt: now.subtract(const Duration(days: 2, hours: 3)),
    );
    final order5 = Order(
      id: 'order_5',
      orderNo: 'TK-0005',
      clientId: client1.id,
      workerId: worker2.id,
      serviceId: 'srv_electric',
      serviceName: 'فحص التمديدات',
      title: 'فحص أعطال كهربائية',
      description: 'فحص التمديدات الداخلية وتحديد سبب انقطاع متكرر',
      locationText: 'صنعاء - التحرير',
      status: OrderStatus.inProgress,
      createdAt: now.subtract(const Duration(hours: 14)),
      updatedAt: now.subtract(const Duration(hours: 1)),
    );
    final order6 = Order(
      id: 'order_6',
      orderNo: 'TK-0006',
      clientId: client1.id,
      workerId: worker1.id,
      serviceId: 'srv_construction',
      serviceName: 'صب درج',
      title: 'صب درج داخلي',
      description: 'صب درج داخلي مع تجهيز القالب والتسليح',
      locationText: 'صنعاء - شملان',
      status: OrderStatus.completed,
      completedAt: now.subtract(const Duration(hours: 10)),
      createdAt: now.subtract(const Duration(days: 1, hours: 6)),
      updatedAt: now.subtract(const Duration(hours: 10)),
    );
    upsertOrder(order1);
    upsertOrder(order2);
    upsertOrder(order3);
    upsertOrder(order4);
    upsertOrder(order5);
    upsertOrder(order6);

    addOrderHistory(
      OrderStatusHistory(
        id: 'hist_1',
        orderId: order1.id,
        fromStatus: OrderStatus.created,
        toStatus: OrderStatus.pendingWorkerAcceptance,
        changedByUserId: client1.id,
        createdAt: order1.createdAt,
      ),
    );
    addOrderHistory(
      OrderStatusHistory(
        id: 'hist_2',
        orderId: order2.id,
        fromStatus: OrderStatus.accepted,
        toStatus: OrderStatus.inProgress,
        changedByUserId: worker2.id,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    );
    addOrderHistory(
      OrderStatusHistory(
        id: 'hist_3',
        orderId: order4.id,
        fromStatus: OrderStatus.pendingWorkerAcceptance,
        toStatus: OrderStatus.cancelledByClient,
        changedByUserId: client1.id,
        reason: 'إلغاء من العميل للتجربة',
        createdAt: now.subtract(const Duration(days: 2, hours: 3)),
      ),
    );
    addOrderHistory(
      OrderStatusHistory(
        id: 'hist_4',
        orderId: order5.id,
        fromStatus: OrderStatus.pendingWorkerAcceptance,
        toStatus: OrderStatus.accepted,
        changedByUserId: worker2.id,
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
    );
    addOrderHistory(
      OrderStatusHistory(
        id: 'hist_5',
        orderId: order5.id,
        fromStatus: OrderStatus.accepted,
        toStatus: OrderStatus.inProgress,
        changedByUserId: worker2.id,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    );
    addOrderHistory(
      OrderStatusHistory(
        id: 'hist_6',
        orderId: order6.id,
        fromStatus: OrderStatus.clientConfirmed,
        toStatus: OrderStatus.completed,
        changedByUserId: worker1.id,
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
    );

    upsertReview(
      Review(
        id: 'review_1',
        orderId: order3.id,
        clientId: client1.id,
        workerId: worker2.id,
        rating: 4.5,
        comment: 'عمل ممتاز وسريع.',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    );

    upsertWorkerPortfolioItem(
      WorkerPortfolioItem(
        id: 'port_1',
        workerUserId: worker1.id,
        title: 'صب قواعد منزل',
        description: 'تنفيذ صبة قواعد مع ضبط المناسيب والتسليح.',
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 12)),
      ),
    );
    replaceWorkerPortfolioImages('port_1', <WorkerPortfolioImage>[
      WorkerPortfolioImage(
        id: 'port_img_1',
        portfolioItemId: 'port_1',
        imagePath: 'assets/images/ahmed.jpg',
        sortOrder: 0,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      WorkerPortfolioImage(
        id: 'port_img_2',
        portfolioItemId: 'port_1',
        imagePath: 'assets/images/ali.jpg',
        sortOrder: 1,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ]);
    upsertWorkerPortfolioItem(
      WorkerPortfolioItem(
        id: 'port_2',
        workerUserId: worker2.id,
        title: 'تمديد كهرباء شقة',
        description: 'أعمال التمديد الداخلي وربط القواطع واللوحة.',
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 8)),
      ),
    );
    replaceWorkerPortfolioImages('port_2', <WorkerPortfolioImage>[
      WorkerPortfolioImage(
        id: 'port_img_3',
        portfolioItemId: 'port_2',
        imagePath: 'assets/images/mohammed.jpg',
        sortOrder: 0,
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      WorkerPortfolioImage(
        id: 'port_img_4',
        portfolioItemId: 'port_2',
        imagePath: 'assets/images/khaled.jpg',
        sortOrder: 1,
        createdAt: now.subtract(const Duration(days: 8)),
      ),
    ]);

    upsertConversation(
      Conversation(
        id: 'conv_1',
        type: ConversationType.order,
        orderId: order2.id,
        lastMessageId: 'msg_2',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
    );
    replaceConversationParticipants('conv_1', <ConversationParticipant>[
      ConversationParticipant(
        id: 'conv_part_1',
        conversationId: 'conv_1',
        userId: client2.id,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      ConversationParticipant(
        id: 'conv_part_2',
        conversationId: 'conv_1',
        userId: worker2.id,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ]);
    upsertMessage(
      Message(
        id: 'msg_1',
        conversationId: 'conv_1',
        senderId: client2.id,
        receiverId: worker2.id,
        type: MessageType.text,
        body: 'متى ستصل؟',
        isRead: true,
        readAt: now.subtract(const Duration(hours: 1, minutes: 30)),
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    );
    upsertMessage(
      Message(
        id: 'msg_2',
        conversationId: 'conv_1',
        senderId: worker2.id,
        receiverId: client2.id,
        type: MessageType.text,
        body: 'أنا في الطريق الآن.',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    );

    upsertNotification(
      AppNotification(
        id: 'notif_1',
        recipientUserId: worker1.id,
        senderUserId: client1.id,
        type: AppNotificationType.order,
        title: 'طلب جديد',
        body: 'لديك طلب جديد لخدمة بناء عظم',
        relatedOrderId: order1.id,
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    );
  }
}
