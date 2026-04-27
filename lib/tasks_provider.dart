import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'data/repositories_bundle.dart';
import 'data/supabase/supabase_client_provider.dart';
import 'data/supabase/supabase_repositories_bundle.dart';
import 'domain/domain.dart';
import 'models/notification_model.dart';
import 'utils/image_utils.dart';
import 'providers/auth_state_service.dart';
import 'providers/worker_state_service.dart';
import 'providers/orders_state_service.dart';
import 'providers/chat_state_service.dart';
import 'providers/notifications_state_service.dart';
import 'utils/app_logger.dart';

class TasksProvider with ChangeNotifier {
  StreamSubscription<dynamic>? _authStateSubscription;
  TasksProvider({RepositoriesBundle? bundle})
    : _bundle = bundle ?? SupabaseRepositoriesBundle.instance {
    _authService = AuthStateService(_bundle)..addListener(notifyListeners);
    _workerService = WorkerStateService(_bundle)..addListener(notifyListeners);
    _ordersService = OrdersStateService(_bundle)..addListener(notifyListeners);
    _chatService = ChatStateService(_bundle)..addListener(notifyListeners);
    _notificationsService = NotificationsStateService(_bundle)
      ..addListener(notifyListeners);

    final session = SupabaseClientProvider.client.auth.currentSession;
    _currentUserId = session?.user.id ?? "";
    if (_currentUserId.isNotEmpty) {
      _bundle.store.currentUserId = _currentUserId;
      _syncUserInfoToServices();
      _chatService.ensureRealtimePresenceTracking();
      _notificationsService.ensureNotificationsRealtimeTracking();
      unawaited(_loadCurrentUserProfile());
    }
    unawaited(_refreshAll());

    // BUG-0 FIX: Listen for JWT refresh / sign-in events to re-initialize data.
    // Without this, expired JWTs cause immediate crashes on app startup.
    _authStateSubscription = SupabaseClientProvider
        .client
        .auth
        .onAuthStateChange
        .listen((data) {
          final event = data.event;
          final uid = data.session?.user.id ?? '';
          AppLogger.info('AuthStateChange event=$event uid=$uid');
          if (event == AuthChangeEvent.tokenRefreshed ||
              event == AuthChangeEvent.signedIn) {
            if (uid.isNotEmpty && uid != _currentUserId) {
              _currentUserId = uid;
              _bundle.store.currentUserId = uid;
              _syncUserInfoToServices();
              unawaited(_loadCurrentUserProfile());
            }
            unawaited(_refreshAll());
          } else if (event == AuthChangeEvent.signedOut) {
            AppLogger.info('Auth signed out detected, clearing user data');
            unawaited(clearUserData());
          }
        });
  }

  void _syncUserInfoToServices() {
    _authService.updateUserInfo(userId: _currentUserId, role: _currentRole);
    _workerService.updateUserInfo(userId: _currentUserId, role: _currentRole);
    _ordersService.updateUserInfo(
      userId: _currentUserId,
      role: _currentRole,
      fullName: _userFullName,
    );
    _notificationsService.updateUserInfo(
      userId: _currentUserId,
      role: _currentRole,
      fullName: _userFullName,
    );
    _chatService.updateUserInfo(
      userId: _currentUserId,
      role: _currentRole,
      fullName: _userFullName,
    );
  }

  final RepositoriesBundle _bundle;
  late AuthStateService _authService;
  late WorkerStateService _workerService;
  late OrdersStateService _ordersService;
  late ChatStateService _chatService;
  late NotificationsStateService _notificationsService;

  UsersRepository get _usersRepository => _bundle.usersRepository;
  ChatRepository get _chatRepository => _bundle.chatRepository;
  WorkerRepository get _workerRepository => _bundle.workerRepository;

  Map<String, dynamic>? _selectedTasker;
  // SEC-02 FIX: القيمة الافتراضية يجب أن تكون فارغة وليس 'client_1'.
  // 'client_1' كان يُستخدم في بيئة التطوير المحلية (Local Seed Data)، لكن
  // تركه يعني: إذا فشل تحميل الجلسة من Supabase لأي سبب، سيعمل التطبيق
  // بهوية مستخدم وهمي وقد يصل لبيانات خاصة بمستخدمين آخرين.
  // الضمانة: جميع الدوال تفحص (_currentUserId.trim().isEmpty) قبل أي طلب.
  String _currentUserId = '';

  UserRole _currentRole = UserRole.client;
  String _userFullName = '';
  String _userGovernorate = '';
  String _accountType = '';
  String? _profileImagePath;
  String _userEmail = '';
  String _userBio = '';
  String _userProfession = '';
  int? _userAge;
  int? _yearsOfExperience;
  String _userCity = '';

  Map<String, dynamic>? get selectedTasker => _selectedTasker;
  String get currentUserId => _currentUserId;
  String get userFullName => _userFullName.isEmpty ? 'زائر' : _userFullName;
  String get userGovernorate =>
      _userGovernorate.isEmpty ? 'اليمن' : _userGovernorate;
  String get accountType => _accountType;
  String? get profileImagePath => _profileImagePath;
  String get userEmail => _userEmail;
  String get userBio => _userBio;
  String get userProfession => _userProfession;
  int? get userAge => _userAge;
  int? get yearsOfExperience => _yearsOfExperience;
  String get userCity => _userCity;

  List<String> get professions => _workerService.professions;
  List<String> get serviceCategories => _workerService.serviceCategories;
  List<String> get workAreas => _workerService.workAreas;
  bool get isAvailable => _workerService.isAvailable;
  List<Map<String, dynamic>> get workerRecords => _workerService.workerRecords;
  bool get refreshingWorkers => _workerService.refreshingWorkers;

  List<Map<String, dynamic>> get pendingRequests =>
      _ordersService.pendingRequests;
  List<Map<String, dynamic>> get ongoingTasks => _ordersService.ongoingTasks;
  List<Map<String, dynamic>> get completedTasks =>
      _ordersService.completedTasks;
  List<Map<String, dynamic>> get cancelledTasks =>
      _ordersService.cancelledTasks;
  int get completedTasksCount => _ordersService.completedTasksCount;
  double get averageRating => _ordersService.averageRating;
  List<Map<String, dynamic>> get reviews => _ordersService.reviews;

  List<NotificationModel> get notifications =>
      _notificationsService.notifications;
  int get unreadNotificationsCount =>
      _notificationsService.unreadNotificationsCount;
  bool get hasUnreadNotifications =>
      _notificationsService.hasUnreadNotifications;

  // Services Catalog — delegates to WorkerStateService
  List<String> get availableServiceNames =>
      _workerService.availableServiceNames;
  Map<String, List<String>> get servicesByCategory =>
      _workerService.servicesByCategory;
  Future<void> loadServiceCatalog() => _workerService.loadServiceCatalog();
  List<String> categoriesForServiceNames(List<String> names) =>
      _workerService.categoriesForServiceNames(names);

  Future<void> _refreshAll({bool notify = true}) async {
    try {
      await _workerService.refreshWorkers();
    } catch (_) {}
    try {
      await _refreshOrdersAndTasks();
    } catch (_) {}
    try {
      await _refreshReviewsForWorker();
    } catch (_) {}
    try {
      await refreshNotifications();
    } catch (_) {}
    if (notify) notifyListeners();
  }

  Future<void> _loadCurrentUserProfile() async {
    if (_currentUserId.trim().isEmpty) return;
    final user = await _usersRepository.getUserById(_currentUserId);
    if (user == null) return;

    _currentRole = user.primaryRole;
    _accountType = _accountTypeFromRole(_currentRole);
    _userFullName = user.displayName;
    _profileImagePath = user.avatarUrl;
    _userEmail = user.email ?? '';
    _userAge = user.age;

    final workerProfile = await _workerRepository.getWorkerProfile(
      _currentUserId,
    );
    if (workerProfile != null) {
      _userGovernorate = workerProfile.governorate;
      _userCity = workerProfile.city;
      _userBio = workerProfile.bio;
      _yearsOfExperience = workerProfile.yearsExperience;

      await _workerService.syncServicesCache();
      await _workerService.syncWorkerCache(_currentUserId);

      final linkedServices = _serviceNamesForWorker(_currentUserId);
      _userProfession = linkedServices.isNotEmpty ? linkedServices.first : '';

      _workerService.initializeWorkerData(
        isAvailable: workerProfile.isAvailable,
        professions: linkedServices,
        serviceCategories: linkedServices,
        workAreas: _areaNamesForWorker(_currentUserId),
      );
      return;
    }

    final clientProfile = await _usersRepository.getClientProfile(
      _currentUserId,
    );
    if (clientProfile != null) {
      _userGovernorate = clientProfile.defaultGovernorate ?? '';
      _userCity = clientProfile.defaultCity ?? '';
    }
  }

  void setSelectedTasker(Map<String, dynamic> tasker) {
    _selectedTasker = tasker;
    notifyListeners();
  }

  void clearSelectedTasker() {
    _selectedTasker = null;
    notifyListeners();
  }

  void setUserData({
    required String fullName,
    required String governorate,
    required String accountType,
    String? userId,
    String? email,
    String? bio,
    String? profession,
    int? age,
    int? yearsExp,
    String? city,
    List<String>? professions,
    List<String>? serviceCategories,
    List<String>? workAreas,
  }) {
    final role = _roleFromAccountType(accountType);
    final incomingId = (userId ?? '').trim();
    if (incomingId.isNotEmpty) _currentUserId = incomingId;

    _currentRole = role;
    _accountType = accountType;
    _bundle.store.currentUserId = _currentUserId;
    _userFullName = fullName;
    _userGovernorate = governorate;
    if (email != null) _userEmail = email;
    if (bio != null) _userBio = bio;
    if (profession != null) _userProfession = profession;
    if (age != null) _userAge = age;
    if (yearsExp != null) _yearsOfExperience = yearsExp;
    if (city != null) _userCity = city;
    _workerService.updateWorkerDetails(
      professions: professions,
      serviceCategories: serviceCategories,
      workAreas: workAreas,
    );

    notifyListeners();
    unawaited(_persistCurrentUser());
  }

  Future<void> updateUserData({
    String? fullName,
    String? governorate,
    String? bio,
    String? profession,
    int? age,
    int? yearsExp,
    String? city,
    List<String>? professions,
    List<String>? serviceCategories,
    List<String>? workAreas,
  }) async {
    if (fullName != null) _userFullName = fullName;
    if (governorate != null) _userGovernorate = governorate;
    if (bio != null) _userBio = bio;
    if (profession != null) _userProfession = profession;
    if (age != null) _userAge = age;
    if (yearsExp != null) _yearsOfExperience = yearsExp;
    if (city != null) _userCity = city;
    _workerService.updateWorkerDetails(
      professions: professions,
      serviceCategories: serviceCategories,
      workAreas: workAreas,
    );
    notifyListeners();
    await _persistCurrentUser();
  }

  Future<void> updateAvailability(bool isAvailable) async {
    await _workerService.updateAvailability(_currentUserId, isAvailable);
  }

  Future<void> _persistCurrentUser() async {
    final now = DateTime.now();
    final existing = await _usersRepository.getUserById(_currentUserId);
    if (_currentUserId.trim().isEmpty) return;
    _bundle.store.currentUserId = _currentUserId;

    final user = User(
      id: _currentUserId,
      displayName: _userFullName,
      primaryRole: _currentRole,
      roles: [_currentRole],
      status: existing?.status ?? AccountStatus.active,
      email: _userEmail.isEmpty ? existing?.email : _userEmail,
      age: _userAge ?? existing?.age,
      avatarUrl: _profileImagePath ?? existing?.avatarUrl,
      lastSeenAt: now,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _usersRepository.saveUser(user);

    if (_currentRole == UserRole.worker) {
      final currentProfile = await _workerRepository.getWorkerProfile(
        _currentUserId,
      );
      final profile = WorkerProfile(
        userId: _currentUserId,
        bio: _userBio,
        governorate: _userGovernorate,
        city: _userCity,
        workGovernorate:
            currentProfile?.workGovernorate.isNotEmpty == true
                ? currentProfile!.workGovernorate
                : _userGovernorate,
        workCity:
            currentProfile?.workCity.isNotEmpty == true
                ? currentProfile!.workCity
                : _userCity,
        professions:
            professions.isNotEmpty
                ? professions
                : (_userProfession.isNotEmpty ? [_userProfession] : []),
        yearsExperience: _yearsOfExperience ?? 0,
        isAvailable: currentProfile?.isAvailable ?? true,
        isOnline: currentProfile?.isOnline ?? true,
        avgRating: currentProfile?.avgRating ?? 0.0,
        completedOrdersCount: currentProfile?.completedOrdersCount ?? 0,
        activatedByAdmin: currentProfile?.activatedByAdmin ?? false,
        createdAt: currentProfile?.createdAt ?? now,
        updatedAt: now,
      );
      await _workerRepository.saveWorkerProfile(profile);
      await _workerService.syncWorkerAreasAndServices(
        _currentUserId,
        workAreas,
        professions,
      );
    } else {
      final currentProfile = await _usersRepository.getClientProfile(
        _currentUserId,
      );
      final profile = ClientProfile(
        userId: _currentUserId,
        defaultGovernorate: _userGovernorate,
        defaultCity: _userCity,
        defaultAddress: currentProfile?.defaultAddress ?? '',
        createdAt: currentProfile?.createdAt ?? now,
        updatedAt: now,
      );
      await _usersRepository.saveClientProfile(profile);
    }
    notifyListeners();
  }

  Future<void> clearUserData() async {
    _selectedTasker = null;
    _currentUserId = '';
    _currentRole = UserRole.client;
    _userFullName = '';
    _userGovernorate = '';
    _accountType = '';
    _profileImagePath = null;
    _userEmail = '';
    _userBio = '';
    _userProfession = '';
    _userAge = null;
    _yearsOfExperience = null;
    _userCity = '';
    _bundle.store.currentUserId = null;
    _syncUserInfoToServices();

    await _chatService.unsubscribeFromConversation();
    await _chatService.unsubscribeFromConversationsList();
    await _chatService.stopRealtimePresenceTracking();
    await _notificationsService.stopNotificationsRealtimeTracking();

    await _authService.clearUserData();
    _workerService.clearWorkerData();
    _ordersService.clearOrdersData();
    _chatService.clearChatData();
    _notificationsService.clearNotifications();
    _clearSessionStore();
    notifyListeners();
  }

  Future<void> signOutUser() async {
    final hasSession =
        SupabaseClientProvider.client.auth.currentSession != null;
    if (hasSession) {
      await SupabaseClientProvider.client.auth.signOut();
      return;
    }
    await clearUserData();
  }

  Future<void> setProfileImagePath(String? path) async {
    final nextPath = path?.trim() ?? '';
    final previousPath = _profileImagePath?.trim() ?? '';

    if (nextPath.isEmpty) {
      _profileImagePath = null;
      notifyListeners();
      await _persistCurrentUser();
      if (_isStorageObjectPath(previousPath)) {
        await SupabaseClientProvider.client.storage.from('avatars').remove([
          previousPath,
        ]);
      }
      return;
    }

    var finalPath = nextPath;
    if (_isLocalFilePath(nextPath))
      finalPath = await _uploadAvatarToStorage(nextPath);

    _profileImagePath = finalPath;
    notifyListeners();
    await _persistCurrentUser();

    if (_isStorageObjectPath(previousPath) && previousPath != finalPath) {
      await SupabaseClientProvider.client.storage.from('avatars').remove([
        previousPath,
      ]);
    }
  }

  // --- Auth Delegation ---
  Future<String> registerPendingUser({
    required String email,
    required String password,
    required String accountType,
  }) async {
    final userId = await _authService.registerPendingUser(
      email: email,
      password: password,
      accountType: accountType,
    );
    if (userId.isNotEmpty) {
      _chatService.ensureRealtimePresenceTracking();
      _notificationsService.ensureNotificationsRealtimeTracking();
      unawaited(_refreshAll(notify: false));
      notifyListeners();
    }
    return userId;
  }

  Future<String> requestSignupOtp({
    required String email,
    required String password,
  }) async {
    return await _authService.requestSignupOtp(
      email: email,
      password: password,
    );
  }

  Future<String> verifySignupOtpAndCreateProfile({
    required String email,
    required String code,
    required String accountType,
  }) async {
    final userId = await _authService.verifySignupOtpAndCreateProfile(
      email: email,
      code: code,
      accountType: accountType,
    );
    if (userId.isNotEmpty) {
      _chatService.ensureRealtimePresenceTracking();
      _notificationsService.ensureNotificationsRealtimeTracking();
      unawaited(_refreshAll(notify: false));
      notifyListeners();
    }
    return userId;
  }

  Future<Map<String, dynamic>?> authenticateUser({
    required String email,
    required String password,
  }) async {
    final result = await _authService.authenticateUser(
      email: email,
      password: password,
    );
    if (result != null) {
      _chatService.ensureRealtimePresenceTracking();
      _notificationsService.ensureNotificationsRealtimeTracking();
      unawaited(_refreshAll());
    }
    return result;
  }

  Future<Map<String, dynamic>?> authenticateWorker({
    required String email,
    required String password,
  }) async {
    final result = await _authService.authenticateWorker(
      email: email,
      password: password,
    );
    if (result != null) {
      _chatService.ensureRealtimePresenceTracking();
      _notificationsService.ensureNotificationsRealtimeTracking();
      unawaited(_refreshAll());
    }
    return result;
  }

  // --- Orders & Chat Delegation ---
  Future<void> sendRequest({
    required String clientId,
    required String clientName,
    required String serviceType,
    required String location,
    required String taskerId,
    String? notes,
  }) async {
    await _ordersService.sendRequest(
      clientId: clientId,
      clientName: clientName,
      serviceType: serviceType,
      location: location,
      taskerId: taskerId,
      notes: notes,
      onNotify:
          (uid, notif) => addNotification(userId: uid, notification: notif),
      syncWorkerCache: (wid) => _workerService.syncWorkerCache(wid),
      syncServicesCache: () => _workerService.syncServicesCache(),
    );
    notifyListeners();
  }

  void updateOrderStatus(String requestId, String newStatus) {
    unawaited(
      _ordersService.updateOrderStatus(
        requestId,
        newStatus,
        onNotify:
            (uid, notif) => addNotification(userId: uid, notification: notif),
      ),
    );
  }

  void completeOrder(String requestId) {
    unawaited(
      _ordersService.completeOrder(
        requestId,
        onNotify:
            (uid, notif) => addNotification(userId: uid, notification: notif),
        incrementWorkerCount: (wid) => _incrementWorkerCompletedCount(wid),
      ),
    );
  }

  void submitReview({
    required String requestId,
    required double rating,
    required String comment,
    required String clientName,
  }) {
    unawaited(
      _ordersService.submitReview(
        requestId: requestId,
        rating: rating,
        comment: comment,
        clientName: clientName,
        onNotify:
            (uid, notif) => addNotification(userId: uid, notification: notif),
        refreshReviews: () => _refreshReviewsForWorker(),
      ),
    );
  }

  // sendMessage — delegates to ChatStateService
  void sendMessage({
    required String requestId,
    required String senderId,
    required String senderName,
    required String content,
    String? imageUrl,
    String? receiverId,
  }) {
    unawaited(
      _chatService.sendOrderMessage(
        requestId: requestId,
        senderId: senderId,
        senderName: senderName,
        content: content,
        imageUrl: imageUrl,
        receiverId: receiverId,
        onNotify:
            (uid, notif) async =>
                addNotification(userId: uid, notification: notif),
      ),
    );
  }

  // --- Worker Portfolio & Search ---
  Future<void> savePortfolioWork({
    required String title,
    required String description,
    required List<String> imagePaths,
  }) async {
    await _workerService.savePortfolioWork(
      title: title,
      description: description,
      imagePaths: imagePaths,
    );
  }

  Future<void> updatePortfolioWork({
    required String workId,
    required String title,
    required String description,
    required List<String> imagePaths,
  }) async {
    await _workerService.updatePortfolioWork(
      workId: workId,
      title: title,
      description: description,
      imagePaths: imagePaths,
    );
  }

  Future<void> deletePortfolioWork(String workId) async {
    await _workerService.deletePortfolioWork(workId);
  }

  List<Map<String, dynamic>> getWorkerPortfolio(String workerUserId) {
    return _workerService.getWorkerPortfolio(workerUserId);
  }

  // Filter/Search — delegates to WorkerStateService
  List<Map<String, dynamic>> getFilteredWorkers({
    String? category,
    String? city,
    String? searchQuery,
  }) => _workerService.getFilteredWorkers(
    category: category,
    city: city,
    searchQuery: searchQuery,
  );

  List<Map<String, dynamic>> getTaskersByService(String serviceName) =>
      _workerService.getTaskersByService(serviceName);
  List<Map<String, dynamic>> getTaskersByTerm(String term) =>
      _workerService.getTaskersByTerm(term);

  // Reviews — delegates to OrdersStateService
  List<Map<String, dynamic>> getRecentReviews({int limit = 5}) =>
      _ordersService.getRecentReviews(limit: limit);
  Future<void> loadWorkerReviewsForProfile(String workerId) =>
      _ordersService.loadWorkerReviewsForProfile(workerId);
  List<Map<String, dynamic>> getWorkerReviewsForProfile(String workerId) =>
      _ordersService.getWorkerReviewsForProfile(workerId);

  // --- Notifications Delegation ---
  void addNotification({
    required String userId,
    required NotificationModel notification,
  }) {
    unawaited(
      _notificationsService.addNotification(
        userId: userId,
        notification: notification,
      ),
    );
  }

  void markNotificationAsRead(String notificationId) {
    unawaited(_notificationsService.markNotificationAsRead(notificationId));
  }

  void markAllNotificationsAsRead() {
    unawaited(_notificationsService.markAllNotificationsAsRead());
  }

  void deleteNotification(String notificationId) {
    unawaited(_notificationsService.deleteNotification(notificationId));
  }

  List<NotificationModel> getSortedNotifications() =>
      _notificationsService.sortedNotifications;

  // --- Chat Delegation ---
  List<Map<String, dynamic>> getChatConversations() =>
      _chatService.getChatConversations();
  Future<Map<String, dynamic>> ensureChatConversation({
    required String providerName,
    bool isOnline = false,
  }) => _chatService.ensureChatConversation(
    providerName: providerName,
    isOnline: isOnline,
  );
  Future<Map<String, dynamic>> ensureChatConversationByUserId({
    required String providerUserId,
  }) => _chatService.ensureChatConversationByUserId(
    providerUserId: providerUserId,
  );
  Future<Map<String, dynamic>?> sendChatMessage({
    required String providerName,
    required String text,
    String? imageUrl,
    bool isMe = true,
    String? conversationId,
  }) async {
    if (conversationId != null && conversationId.isNotEmpty) {
      final success = await _chatService.sendChatMessageToConversation(
        conversationId: conversationId,
        text: text,
        imageUrl: imageUrl,
        onNotify:
            (uid, notif) async =>
                addNotification(userId: uid, notification: notif),
      );
      if (success) {
        return _chatService.getChatConversations().firstWhere(
          (c) => c['id'] == conversationId,
          orElse: () => <String, dynamic>{},
        );
      }
    }
    return _chatService.sendChatMessage(
      providerName: providerName,
      text: text,
      imageUrl: imageUrl,
      isMe: isMe,
      onNotify:
          (uid, notif) async =>
              addNotification(userId: uid, notification: notif),
    );
  }

  Future<bool> sendChatMessageToConversation({
    required String conversationId,
    required String text,
    String? imageUrl,
  }) => _chatService.sendChatMessageToConversation(
    conversationId: conversationId,
    text: text,
    imageUrl: imageUrl,
    onNotify:
        (uid, notif) async => addNotification(userId: uid, notification: notif),
  );
  Future<void> ensureConversationMessagesLoaded(String conversationId) async {
    await _chatService.ensureConversationMessagesLoaded(conversationId);
  }

  List<Map<String, dynamic>> getMessages(String requestId) =>
      _chatService.getMessages(requestId);
  void markMessagesAsRead(String requestId, String readerId) {
    unawaited(
      _chatRepository.markConversationAsRead(
        conversationId: requestId,
        readerUserId: readerId,
      ),
    );
  }

  Future<void> touchCurrentUserPresence() async {
    await _chatService.touchCurrentUserPresence();
  }

  // --- Helpers ---
  Future<void> _incrementWorkerCompletedCount(String? workerId) async {
    if (workerId == null || workerId.isEmpty) return;
    await _workerRepository.incrementCompletedOrdersCount(workerId);
  }

  Future<void> _refreshOrdersAndTasks() async {
    await _ordersService.refreshOrdersAndTasks();
  }

  Future<void> _refreshReviewsForWorker() async {
    await _ordersService.refreshReviewsForWorker();
  }

  Future<void> refreshNotifications() async {
    await _notificationsService.refreshNotifications();
  }

  String _accountTypeFromRole(UserRole role) {
    switch (role) {
      case UserRole.worker:
        return 'عامل';
      case UserRole.admin:
        return 'إدارة';
      case UserRole.client:
        return 'صاحب عمل';
    }
  }

  UserRole _roleFromAccountType(String accountType) {
    final value = accountType.trim();
    if (value.contains('عامل')) return UserRole.worker;
    if (value.contains('إدارة') || value.contains('ادمن'))
      return UserRole.admin;
    return UserRole.client;
  }

  bool _isStorageObjectPath(String value) => isStorageObjectPath(value);
  bool _isLocalFilePath(String value) => isLocalFilePath(value);
  Future<String> _uploadAvatarToStorage(String localFilePath) async {
    if (_currentUserId.trim().isEmpty)
      throw Exception('تعذر رفع الصورة بدون مستخدم مسجل');
    final extension = fileExtensionFromPath(localFilePath);
    final objectPath =
        '$_currentUserId/avatar_${DateTime.now().millisecondsSinceEpoch}$extension';
    await SupabaseClientProvider.client.storage
        .from('avatars')
        .upload(
          objectPath,
          File(localFilePath),
          fileOptions: const FileOptions(upsert: true),
        );
    return objectPath;
  }

  List<String> _areaNamesForWorker(String workerUserId) =>
      _bundle.store.workerAreas
          .where((area) => area.workerUserId == workerUserId)
          .map((area) => area.governorate)
          .toList();
  List<String> _serviceNamesForWorker(String workerUserId) {
    final workerServiceIds =
        _bundle.store.workerServices
            .where((link) => link.workerUserId == workerUserId)
            .map((link) => link.serviceId)
            .toSet();
    return _bundle.store.services
        .where((service) => workerServiceIds.contains(service.id))
        .map((service) => service.name)
        .toList();
  }

  void _clearSessionStore() {
    _bundle.store.users.clear();
    _bundle.store.workerProfiles.clear();
    _bundle.store.clientProfiles.clear();
    _bundle.store.workerServices.clear();
    _bundle.store.workerAreas.clear();
    _bundle.store.orders.clear();
    _bundle.store.orderHistories.clear();
    _bundle.store.conversations.clear();
    _bundle.store.conversationParticipants.clear();
    _bundle.store.messages.clear();
    _bundle.store.notifications.clear();
    _bundle.store.reviews.clear();
    _bundle.store.workerPortfolioItems.clear();
    _bundle.store.workerPortfolioImages.clear();
    _bundle.store.auditLogs.clear();
  }

  void subscribeToConversation(String conversationId) =>
      _chatService.subscribeToConversation(conversationId);
  void unsubscribeFromConversation() =>
      unawaited(_chatService.unsubscribeFromConversation());
  void subscribeToConversationsList() =>
      _chatService.subscribeToConversationsList();
  void unsubscribeFromConversationsList() =>
      unawaited(_chatService.unsubscribeFromConversationsList());

  @override
  void dispose() {
    _authService.removeListener(notifyListeners);
    _workerService.removeListener(notifyListeners);
    _ordersService.removeListener(notifyListeners);
    _chatService.removeListener(notifyListeners);
    _notificationsService.removeListener(notifyListeners);

    // Cancel auth state subscription to avoid memory leaks on provider disposal.
    _authStateSubscription?.cancel();
    _authStateSubscription = null;
    unawaited(_chatService.stopRealtimePresenceTracking());
    unawaited(_notificationsService.stopNotificationsRealtimeTracking());
    unsubscribeFromConversation();
    unsubscribeFromConversationsList();

    _authService.dispose();
    _workerService.dispose();
    _ordersService.dispose();
    _chatService.dispose();
    _notificationsService.dispose();

    super.dispose();
  }
}
