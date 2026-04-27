import 'dart:async';
import 'package:flutter/foundation.dart';
import '../domain/domain.dart';
import '../data/repositories_bundle.dart';

class WorkerStateService extends ChangeNotifier {
  final RepositoriesBundle _bundle;

  bool _isAvailable = true;
  List<String> _professions = <String>[];
  List<String> _serviceCategories = <String>[];
  List<String> _workAreas = <String>[];
  List<Map<String, dynamic>> _workerRecords = <Map<String, dynamic>>[];
  bool _refreshingWorkers = false;
  String _currentUserId = '';

  WorkerStateService(this._bundle);

  void updateUserInfo({
    required String userId,
    required UserRole role,
    String? fullName,
  }) {
    _currentUserId = userId;
    notifyListeners();
  }

  bool get isAvailable => _isAvailable;
  List<String> get professions => _professions;
  List<String> get serviceCategories => _serviceCategories;
  List<String> get workAreas => _workAreas;
  List<Map<String, dynamic>> get workerRecords => _workerRecords;
  bool get refreshingWorkers => _refreshingWorkers;

  UsersRepository get _usersRepository => _bundle.usersRepository;
  WorkerRepository get _workerRepository => _bundle.workerRepository;

  void initializeWorkerData({
    required bool isAvailable,
    required List<String> professions,
    required List<String> serviceCategories,
    required List<String> workAreas,
  }) {
    _isAvailable = isAvailable;
    _professions = professions;
    _serviceCategories = serviceCategories;
    _workAreas = workAreas;
    notifyListeners();
  }

  Future<void> updateAvailability(String currentUserId, bool isAvailable) async {
    if (currentUserId.trim().isEmpty) return;
    try {
      await _workerRepository.updateAvailability(currentUserId, isAvailable);
      _isAvailable = isAvailable;
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating availability: $e');
    }
  }

  void updateWorkerDetails({
    List<String>? professions,
    List<String>? serviceCategories,
    List<String>? workAreas,
  }) {
    if (professions != null) _professions = List<String>.from(professions);
    if (serviceCategories != null) {
      _serviceCategories = List<String>.from(serviceCategories);
    }
    if (workAreas != null) _workAreas = List<String>.from(workAreas);
    notifyListeners();
  }

  void clearWorkerData() {
    _isAvailable = true;
    _professions.clear();
    _serviceCategories.clear();
    _workAreas.clear();
    _workerRecords.clear();
    notifyListeners();
  }

  Future<void> syncWorkerCache(String workerUserId) async {
    if (workerUserId.trim().isEmpty) return;
    await Future.wait([
      _syncWorkerServicesCache(workerUserId),
      _syncWorkerAreasCache(workerUserId),
      _syncPortfolioCache(workerUserId),
    ]);
    notifyListeners();
  }

  Future<void> _syncWorkerServicesCache(String workerUserId) async {
    final services = await _workerRepository.listWorkerServices(workerUserId);
    _bundle.store.replaceWorkerServices(workerUserId, services);
  }

  Future<void> _syncWorkerAreasCache(String workerUserId) async {
    final areas = await _workerRepository.listWorkerAreas(workerUserId);
    _bundle.store.replaceWorkerAreas(workerUserId, areas);
  }

  Future<void> _syncPortfolioCache(String workerUserId) async {
    final items = await _workerRepository.listPortfolioItems(workerUserId);
    _bundle.store.workerPortfolioItems
      ..removeWhere((item) => item.workerUserId == workerUserId)
      ..addAll(items);

    for (final item in items) {
      final images = await _workerRepository.listPortfolioImages(item.id);
      _bundle.store.replaceWorkerPortfolioImages(item.id, images);
    }
  }

  Future<void> refreshWorkers() async {
    _refreshingWorkers = true;
    notifyListeners();
    try {
      // SPRINT-2 FIX: Replace N+1 queries with a single JOIN query
      final rows = await _usersRepository.listWorkersWithProfiles();
      _workerRecords = rows.map(_flattenWorkerRow).toList();
    } finally {
      _refreshingWorkers = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _flattenWorkerRow(Map<String, dynamic> row) {
    final profile = row['worker_profiles'] as Map<String, dynamic>?;
    
    // Extract services
    final rawServices = row['worker_services'] as List?;
    final professions = <String>[];
    final serviceCategories = <String>[];
    if (rawServices != null) {
      for (final s in rawServices) {
        final nested = s['services'] as Map<String, dynamic>?;
        if (nested != null) {
          if (nested['name'] != null) professions.add(nested['name'] as String);
          if (nested['category'] != null) serviceCategories.add(nested['category'] as String);
        }
      }
    }
    
    // Extract areas
    final rawAreas = row['worker_areas'] as List?;
    final workAreas = <String>[];
    if (rawAreas != null) {
      for (final a in rawAreas) {
        final gov = a['governorate'] as String?;
        if (gov != null && gov.isNotEmpty) workAreas.add(gov);
      }
    }

    final primaryProfession = professions.isNotEmpty ? professions.first : '';
    final primaryCategory = serviceCategories.isNotEmpty ? serviceCategories.first : '';

    return <String, dynamic>{
      'id': row['id'] as String? ?? '',
      'fullName': row['display_name'] as String? ?? '',
      'email': row['email'] as String? ?? '',
      'age': row['age'] as int? ?? 0,
      'governorate': profile?['governorate'] as String? ?? '',
      'city': profile?['city'] as String? ?? '',
      'workGovernorate': profile?['work_governorate'] as String? ?? '',
      'workCity': profile?['work_city'] as String? ?? '',
      'workAreas': workAreas,
      'professions': professions,
      'primaryProfession': primaryProfession,
      'serviceCategories': serviceCategories,
      'yearsOfExperience': profile?['years_experience'] as int? ?? 0,
      'category': primaryCategory,
      'rating': (profile?['avg_rating'] as num?)?.toDouble() ?? 0.0,
      'completedTasks': profile?['completed_orders_count'] as int? ?? 0,
      'isAvailable': profile?['is_available'] as bool? ?? true,
      'isOnline': profile?['is_online'] as bool? ?? false,
      'profileImage': row['avatar_url'] as String? ?? '',
      'bio': profile?['bio'] as String? ?? '',
    };
  }

  Map<String, dynamic> toWorkerMap(User user, WorkerProfile? profile) {
    final linkedServiceNames = _serviceNamesForWorker(user.id);
    final professions = (profile?.professions.isNotEmpty ?? false) ? profile!.professions : linkedServiceNames;
    final primaryProfession = professions.isNotEmpty ? professions.first : '';
    final linkedCategories = _serviceCategoriesForWorker(user.id);
    
    return <String, dynamic>{
      'id': user.id,
      'fullName': user.displayName,
      'email': user.email ?? '',
      'age': user.age ?? 0,
      'governorate': profile?.governorate ?? '',
      'city': profile?.city ?? '',
      'workGovernorate': profile?.workGovernorate ?? '',
      'workCity': profile?.workCity ?? '',
      'workAreas': _areaNamesForWorker(user.id),
      'professions': professions,
      'primaryProfession': primaryProfession,
      'serviceCategories': linkedCategories,
      'yearsOfExperience': profile?.yearsExperience ?? 0,
      'category': linkedCategories.isNotEmpty ? linkedCategories.first : '',
      'rating': profile?.avgRating ?? 0.0,
      'completedTasks': profile?.completedOrdersCount ?? 0,
      'isAvailable': profile?.isAvailable ?? true,
      'isOnline': profile?.isOnline ?? false,
      'profileImage': user.avatarUrl ?? '',
      'bio': profile?.bio ?? '',
    };
  }

  List<String> _areaNamesForWorker(String workerUserId) {
    return _bundle.store.workerAreas
        .where((area) => area.workerUserId == workerUserId)
        .map((area) => area.governorate)
        .toList(growable: false);
  }

  List<String> _serviceNamesForWorker(String workerUserId) {
    final workerServiceIds = _bundle.store.workerServices
        .where((link) => link.workerUserId == workerUserId)
        .map((link) => link.serviceId)
        .toSet();

    return _bundle.store.services
        .where((service) => workerServiceIds.contains(service.id))
        .map((service) => service.name)
        .toList();
  }

  List<String> _serviceCategoriesForWorker(String workerUserId) {
    final workerServiceIds = _bundle.store.workerServices
        .where((link) => link.workerUserId == workerUserId)
        .map((link) => link.serviceId)
        .toSet();
    return _bundle.store.services
        .where((service) => workerServiceIds.contains(service.id))
        .map((service) => service.category)
        .where((category) => category.trim().isNotEmpty)
        .toSet()
        .toList();
  }

  Future<void> syncWorkerAreasAndServices(String workerUserId, List<String> areas, List<String> services) async {
    await _workerRepository.syncWorkerAreasAndServices(workerUserId, areas, services);
    notifyListeners();
  }

  Future<void> savePortfolioWork({
    required String title,
    required String description,
    required List<String> imagePaths,
  }) async {
    if (_currentUserId.trim().isEmpty) return;
    final item = await _workerRepository.savePortfolioItem(_currentUserId, title, description);
    _bundle.store.upsertWorkerPortfolioItem(item);

    await _workerRepository.savePortfolioImages(item.id, imagePaths);
    final images = await _workerRepository.listPortfolioImages(item.id);
    _bundle.store.replaceWorkerPortfolioImages(item.id, images);
    notifyListeners();
  }

  Future<void> updatePortfolioWork({
    required String workId,
    required String title,
    required String description,
    required List<String> imagePaths,
  }) async {
    if (_currentUserId.trim().isEmpty) return;
    await _workerRepository.updatePortfolioItem(workId, title, description);
    await _workerRepository.deletePortfolioImages(workId);
    await _workerRepository.savePortfolioImages(workId, imagePaths);
    
    final images = await _workerRepository.listPortfolioImages(workId);
    final existingItem = _bundle.store.workerPortfolioItems.firstWhere((item) => item.id == workId);
    
    _bundle.store.upsertWorkerPortfolioItem(WorkerPortfolioItem(
      id: workId,
      workerUserId: _currentUserId,
      title: title,
      description: description,
      createdAt: existingItem.createdAt,
      updatedAt: DateTime.now(),
    ));
    _bundle.store.replaceWorkerPortfolioImages(workId, images);
    notifyListeners();
  }

  Future<void> deletePortfolioWork(String workId) async {
    if (_currentUserId.trim().isEmpty) return;
    await _workerRepository.deletePortfolioImages(workId);
    await _workerRepository.deletePortfolioItem(workId, _currentUserId);
    _bundle.store.deleteWorkerPortfolioItem(workId);
    notifyListeners();
  }

  List<Map<String, dynamic>> getWorkerPortfolio(String workerUserId) {
    final works = _bundle.store.workerPortfolioItems
        .where((item) => item.workerUserId == workerUserId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return works.map((item) {
      final images = _bundle.store.workerPortfolioImages
          .where((img) => img.portfolioItemId == item.id)
          .map((img) => img.imagePath)
          .toList();
      return {
        'id': item.id,
        'title': item.title,
        'description': item.description,
        'images': images,
        'thumbnail': images.isNotEmpty ? images.first : '',
        'createdAt': item.createdAt.toIso8601String(),
      };
    }).toList();
  }

  // ─── Services Catalog (moved from TasksProvider) ─────────────────────────

  ServicesRepository get _servicesRepository => _bundle.servicesRepository;
  Map<String, List<String>>? _servicesByCategoryCache;

  List<String> get availableServiceNames {
    final names = _bundle.store.services
        .where((s) => s.isActive)
        .map((s) => s.name.trim())
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList()..sort();
    return names;
  }

  Map<String, List<String>> get servicesByCategory {
    if (_servicesByCategoryCache != null) return _servicesByCategoryCache!;
    final grouped = <String, List<String>>{};
    for (final s in _bundle.store.services) {
      if (!s.isActive) continue;
      final cat = s.category.trim();
      final name = s.name.trim();
      if (cat.isEmpty || name.isEmpty) continue;
      grouped.putIfAbsent(cat, () => <String>[]).add(name);
    }
    final sorted = <String, List<String>>{};
    for (final key in (grouped.keys.toList()..sort())) {
      sorted[key] = List<String>.unmodifiable(grouped[key]!..sort());
    }
    _servicesByCategoryCache = Map<String, List<String>>.unmodifiable(sorted);
    return _servicesByCategoryCache!;
  }

  Future<void> loadServiceCatalog() async {
    await syncServicesCache();
    _servicesByCategoryCache = null;
    notifyListeners();
  }

  List<String> categoriesForServiceNames(List<String> names) {
    if (names.isEmpty) return const <String>[];
    final selected = names.map((n) => n.trim()).toSet();
    final cats = _bundle.store.services
        .where((s) => selected.contains(s.name.trim()))
        .map((s) => s.category.trim())
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList()..sort();
    return cats;
  }

  Future<void> syncServicesCache() async {
    final services = await _servicesRepository.listActiveServices();
    _bundle.store.services..clear()..addAll(services);
    _servicesByCategoryCache = null;
  }

  // ─── Worker Filter / Search (moved from TasksProvider) ───────────────────

  DateTime? _lastWorkersRefresh;

  List<Map<String, dynamic>> getFilteredWorkers({
    String? category,
    String? city,
    String? searchQuery,
  }) {
    final now = DateTime.now();
    final stale = _lastWorkersRefresh == null ||
        now.difference(_lastWorkersRefresh!) > const Duration(minutes: 5);
    if (stale) {
      _lastWorkersRefresh = now;
      unawaited(refreshWorkers());
    }

    final normCat   = (category?.trim().isNotEmpty == true) ? _normalizeCategory(category!) : null;
    final normCity  = city?.trim().toLowerCase();
    final normQuery = searchQuery?.trim().toLowerCase();

    final filtered = workerRecords.where((w) {
      if (normCat != null && !_workerMatchesCategory(w, normCat)) return false;
      if (normCity != null) {
        final wCity = (w['city'] ?? '').toString().toLowerCase();
        final areas = (w['workAreas'] as List? ?? []).map((e) => e.toString().toLowerCase()).join(' ');
        if (!wCity.contains(normCity) && !areas.contains(normCity)) return false;
      }
      if (normQuery != null) {
        final name  = (w['fullName'] ?? '').toString().toLowerCase();
        final prof  = (w['primaryProfession'] ?? '').toString().toLowerCase();
        final profs = (w['professions'] as List? ?? []).map((e) => e.toString().toLowerCase()).join(' ');
        if (!name.contains(normQuery) && !prof.contains(normQuery) && !profs.contains(normQuery)) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final ra = _asDouble(a['rating']), rb = _asDouble(b['rating']);
      if (rb != ra) return rb.compareTo(ra);
      return _asInt(b['completedTasks']).compareTo(_asInt(a['completedTasks']));
    });
    return filtered.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  List<Map<String, dynamic>> getTaskersByService(String serviceName) => getTaskersByTerm(serviceName);

  List<Map<String, dynamic>> getTaskersByTerm(String term) {
    final bySearch = getFilteredWorkers(searchQuery: term);
    return bySearch.isNotEmpty ? bySearch : getFilteredWorkers(category: term);
  }

  String _normalizeCategory(String value) {
    final n = value.trim().toLowerCase();
    if (n.contains('كهرب') || n.contains('سباك') || n.contains('شبكات')) return 'الكهرباء والسباكة والشبكات';
    if (n.contains('بناء') || n.contains('ترميم') || n.contains('حداد')) return 'مهن التشييد والترميم والحدادة';
    if (n.contains('تنظيف') || n.contains('طبخ') || n.contains('ضيافة')) return 'الخدمات المنزلية والضيافة';
    return n;
  }

  bool _workerMatchesCategory(Map<String, dynamic> w, String normCat) {
    final profs = (w['professions'] as List? ?? []).map((e) => _normalizeCategory(e.toString())).toList();
    final cats  = (w['serviceCategories'] as List? ?? []).map((e) => _normalizeCategory(e.toString())).toList();
    final prim  = _normalizeCategory((w['primaryProfession'] ?? '').toString());
    final cat   = _normalizeCategory((w['category'] ?? '').toString());
    return prim.contains(normCat) || cat.contains(normCat) ||
        cats.any((c) => c.contains(normCat)) || profs.any((p) => p.contains(normCat));
  }

  int    _asInt(dynamic v)    => (v is int) ? v : (v is num ? v.toInt()    : int.tryParse(v?.toString() ?? '')    ?? 0);
  double _asDouble(dynamic v) => (v is double) ? v : (v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0);
}

