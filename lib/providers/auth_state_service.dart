import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../domain/domain.dart';
import '../data/repositories_bundle.dart';
import '../data/supabase/supabase_client_provider.dart';

class AuthStateService extends ChangeNotifier {
  final RepositoriesBundle _bundle;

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

  AuthStateService(this._bundle);

  // Getters
  String get currentUserId => _currentUserId;
  UserRole get currentRole => _currentRole;
  String get userFullName => _userFullName.isEmpty ? 'زائر' : _userFullName;
  String get userGovernorate => _userGovernorate.isEmpty ? 'اليمن' : _userGovernorate;
  String get accountType => _accountType;
  String? get profileImagePath => _profileImagePath;
  String get userEmail => _userEmail;
  String get userBio => _userBio;
  String get userProfession => _userProfession;
  int? get userAge => _userAge;
  int? get yearsOfExperience => _yearsOfExperience;
  String get userCity => _userCity;

  // Repositories
  UsersRepository get _usersRepository => _bundle.usersRepository;
  WorkerRepository get _workerRepository => _bundle.workerRepository;

  void updateUserInfo({
    required String userId,
    required UserRole role,
    String? fullName,
  }) {
    _currentUserId = userId;
    _currentRole = role;
    if (fullName != null) _userFullName = fullName;
    notifyListeners();
  }

  void setUserId(String id) {
    _currentUserId = id;
    notifyListeners();
  }

  String _normalizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  String _normalizeOtpCode(String code) {
    const map = <String, String>{
      '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
      '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
      '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4',
      '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
    };
    final trimmed = code.trim();
    if (trimmed.isEmpty) return '';
    final buffer = StringBuffer();
    for (final char in trimmed.split('')) {
      if (char == ' ') continue;
      buffer.write(map[char] ?? char);
    }
    return buffer.toString();
  }

  UserRole _roleFromAccountType(String accountType) {
    final value = accountType.trim();
    if (value.contains('عامل')) return UserRole.worker;
    if (value.contains('إدارة') || value.contains('ادمن')) {
      return UserRole.admin;
    }
    return UserRole.client;
  }

  Future<String> _createUserRecords({
    required String userId,
    required String accountType,
    required String email,
  }) async {
    final role = _roleFromAccountType(accountType);
    final now = DateTime.now();

    final user = User(
      id: userId,
      displayName: '',
      primaryRole: role,
      roles: <UserRole>[role],
      status: AccountStatus.active,
      email: email,
      age: null,
      avatarUrl: null,
      lastSeenAt: now,
      createdAt: now,
      updatedAt: now,
    );
    await _usersRepository.saveUser(user);

    if (role == UserRole.worker) {
      await _workerRepository.saveWorkerProfile(
        WorkerProfile(
          userId: userId,
          bio: '',
          governorate: '',
          city: '',
          professions: const <String>[],
          yearsExperience: 0,
          isAvailable: true,
          isOnline: true,
          avgRating: 0.0,
          completedOrdersCount: 0,
          activatedByAdmin: false,
          createdAt: now,
          updatedAt: now,
        ),
      );
    } else if (role == UserRole.client) {
      await _usersRepository.saveClientProfile(
        ClientProfile(
          userId: userId,
          defaultGovernorate: '',
          defaultCity: '',
          defaultAddress: '',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    _currentUserId = userId;
    _currentRole = role;
    _accountType = accountType;
    _userEmail = email;
    _bundle.store.currentUserId = userId;
    await loadCurrentUserProfile();
    notifyListeners();
    return userId;
  }

  Future<String> registerPendingUser({
    required String email,
    required String password,
    required String accountType,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    if (normalizedEmail.isEmpty || password.trim().isEmpty) return '';

    final authResponse = await SupabaseClientProvider.client.auth.signUp(
      email: normalizedEmail,
      password: password.trim(),
    );

    final authUser = authResponse.user;
    if (authUser == null) return '';

    return await _createUserRecords(
      userId: authUser.id,
      accountType: accountType,
      email: normalizedEmail,
    );
  }

  Future<String> requestSignupOtp({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    if (normalizedEmail.isEmpty || password.trim().isEmpty) {
      throw Exception('يرجى إدخال بريد وكلمة مرور صحيحة');
    }
    try {
      await SupabaseClientProvider.client.auth.signUp(
        email: normalizedEmail,
        password: password.trim(),
      );
    } on AuthException catch (error) {
      throw Exception(error.message);
    }
    return normalizedEmail;
  }

  Future<String> verifySignupOtpAndCreateProfile({
    required String email,
    required String code,
    required String accountType,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final normalizedCode = _normalizeOtpCode(code);
    if (normalizedEmail.isEmpty || normalizedCode.isEmpty) {
      throw Exception('يرجى إدخال كود التحقق');
    }
    try {
      final response = await SupabaseClientProvider.client.auth.verifyOTP(
        email: normalizedEmail,
        token: normalizedCode,
        type: OtpType.signup,
      );
      final authUser = response.user ?? SupabaseClientProvider.client.auth.currentUser;
      if (authUser == null) {
        throw Exception('تعذر التحقق من الحساب');
      }
      return await _createUserRecords(
        userId: authUser.id,
        accountType: accountType,
        email: normalizedEmail,
      );
    } on AuthException catch (error) {
      final message = error.message.toLowerCase();
      if (message.contains('expired')) {
        throw Exception('انتهت صلاحية كود التحقق، اطلب كود جديد');
      }
      if (message.contains('invalid') || message.contains('token')) {
        throw Exception('كود التحقق غير صحيح');
      }
      throw Exception(error.message);
    }
  }

  Future<Map<String, dynamic>?> authenticateUser({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final normalizedPassword = password.trim();
    if (normalizedEmail.isEmpty || normalizedPassword.isEmpty) return null;

    final authResponse = await SupabaseClientProvider.client.auth.signInWithPassword(
      email: normalizedEmail,
      password: normalizedPassword,
    );
    final authUser = authResponse.user;
    if (authUser == null) return null;

    _currentUserId = authUser.id;
    _bundle.store.currentUserId = _currentUserId;
    final user = await _usersRepository.getUserById(_currentUserId);
    if (user == null) return null;

    if ((user.status == AccountStatus.suspended) ||
        (user.status == AccountStatus.banned) ||
        (user.status == AccountStatus.deleted)) {
      await SupabaseClientProvider.client.auth.signOut();
      return null;
    }

    _currentRole = user.primaryRole;
    _accountType = _accountTypeFromRole(_currentRole);
    await loadCurrentUserProfile();
    notifyListeners();

    if (user.primaryRole == UserRole.worker) {
      final workerProfile = await _workerRepository.getWorkerProfile(user.id);
      final isActivated = workerProfile?.activatedByAdmin ?? false;
      return <String, dynamic>{
        'accountType': _accountTypeFromRole(user.primaryRole),
        'nextRoute': isActivated ? '/prov_home' : '/pending_approval',
        'profile': _toWorkerMap(user, workerProfile),
      };
    }

    if (user.primaryRole == UserRole.client) {
      final clientProfile = await _usersRepository.getClientProfile(user.id);
      return <String, dynamic>{
        'accountType': _accountTypeFromRole(user.primaryRole),
        'nextRoute': '/home',
        'profile': _toClientMap(user, clientProfile),
      };
    }

    return <String, dynamic>{
      'accountType': _accountTypeFromRole(user.primaryRole),
      'nextRoute': '',
      'profile': <String, dynamic>{
        'id': user.id,
        'fullName': user.displayName,
        'email': user.email ?? '',
      },
    };
  }

  Future<Map<String, dynamic>?> authenticateWorker({
    required String email,
    required String password,
  }) async {
    final result = await authenticateUser(email: email, password: password);
    if (result == null) return null;
    if ((result['accountType'] ?? '').toString() != 'عامل') return null;
    return Map<String, dynamic>.from(
      result['profile'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
  }

  Map<String, dynamic> _toWorkerMap(User user, WorkerProfile? profile) {
    return {
      'id': user.id,
      'fullName': user.displayName,
      'email': user.email ?? '',
      'bio': profile?.bio ?? '',
      'governorate': profile?.governorate ?? '',
      'city': profile?.city ?? '',
      'professions': profile?.professions ?? [],
      'yearsExperience': profile?.yearsExperience ?? 0,
      'isAvailable': profile?.isAvailable ?? false,
      'avgRating': profile?.avgRating ?? 0.0,
      'completedOrdersCount': profile?.completedOrdersCount ?? 0,
    };
  }

  Map<String, dynamic> _toClientMap(User user, ClientProfile? profile) {
    return {
      'id': user.id,
      'fullName': user.displayName,
      'email': user.email ?? '',
      'defaultGovernorate': profile?.defaultGovernorate ?? '',
      'defaultCity': profile?.defaultCity ?? '',
      'defaultAddress': profile?.defaultAddress ?? '',
    };
  }

  Future<void> clearUserData() async {
    _currentUserId = '';
    _currentRole = UserRole.client;
    _accountType = '';
    _userFullName = '';
    _userGovernorate = '';
    _profileImagePath = null;
    _userEmail = '';
    _userBio = '';
    _userProfession = '';
    _userAge = null;
    _yearsOfExperience = null;
    _userCity = '';
    _bundle.store.currentUserId = null;
    notifyListeners();
  }

  Future<WorkerProfile?> loadCurrentUserProfile() async {
    if (_currentUserId.trim().isEmpty) return null;
    final user = await _usersRepository.getUserById(_currentUserId);
    if (user == null) return null;

    _currentRole = user.primaryRole;
    _accountType = _accountTypeFromRole(_currentRole);
    _userFullName = user.displayName;
    _profileImagePath = user.avatarUrl;
    _userEmail = user.email ?? '';
    _userAge = user.age;

    final workerProfile = await _workerRepository.getWorkerProfile(_currentUserId);
    if (workerProfile != null) {
      _userGovernorate = workerProfile.governorate;
      _userCity = workerProfile.city;
      _userBio = workerProfile.bio;
      _yearsOfExperience = workerProfile.yearsExperience;
    }
    notifyListeners();
    return workerProfile;
  }

  Future<void> updateUserData({
    String? fullName,
    String? governorate,
    String? bio,
    String? profession,
    int? age,
    int? yearsExp,
    String? city,
  }) async {
    if (fullName != null) _userFullName = fullName;
    if (governorate != null) _userGovernorate = governorate;
    if (bio != null) _userBio = bio;
    if (profession != null) _userProfession = profession;
    if (age != null) _userAge = age;
    if (yearsExp != null) _yearsOfExperience = yearsExp;
    if (city != null) _userCity = city;
    notifyListeners();
  }

  String _accountTypeFromRole(UserRole role) {
    switch (role) {
      case UserRole.worker: return 'عامل';
      case UserRole.admin: return 'إدارة';
      case UserRole.client: return 'صاحب عمل';
    }
  }
}
