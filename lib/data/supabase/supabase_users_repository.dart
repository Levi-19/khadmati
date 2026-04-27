import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../../domain/domain.dart';
import '../local/local_memory_store.dart';
import 'supabase_client_provider.dart';
import 'supabase_mappers.dart';

class SupabaseUsersRepository implements UsersRepository {
  SupabaseUsersRepository({LocalMemoryStore? store})
    : _store = store,
      _client = SupabaseClientProvider.client;

  final LocalMemoryStore? _store;
  final SupabaseClient _client;

  @override
  Future<User?> getUserById(String userId) async {
    if (userId.trim().isEmpty) return null;
    final row =
        await _client.from('users').select().eq('id', userId).maybeSingle();
    if (row == null) return null;
    final user = mapUserFromDb(Map<String, dynamic>.from(row));
    _store?.upsertUser(user);
    return user;
  }

  @override
  Future<User?> getUserByEmail(String email) async {
    final trimmed = email.trim().toLowerCase();
    if (trimmed.isEmpty) return null;
    final row =
        await _client.from('users').select().eq('email', trimmed).maybeSingle();
    if (row == null) return null;
    final user = mapUserFromDb(Map<String, dynamic>.from(row));
    _store?.upsertUser(user);
    return user;
  }

  @override
  Future<List<User>> listUsers(UserQuery query) async {
    final role = query.role?.value;
    final status = query.status?.value;
    final search = (query.search ?? '').trim();

    var request = _client.from('users').select();

    if (role != null && role.isNotEmpty) {
      request = request.or('primary_role.eq.$role,roles.cs.{$role}');
    }
    if (status != null && status.isNotEmpty) {
      request = request.eq('status', status);
    }
    if (search.isNotEmpty) {
      final escaped = search.replaceAll('%', r'\%');
      request = request.or(
        'display_name.ilike.%$escaped%,email.ilike.%$escaped%',
      );
    }

    final start = query.pagination.offset;
    final end = start + query.pagination.limit - 1;
    final rows = await request
        .order('created_at', ascending: false)
        .range(start, end);

    final users =
        (rows as List)
            .map((row) => mapUserFromDb(Map<String, dynamic>.from(row)))
            .toList();

    if (_store != null) {
      _store.users
        ..clear()
        ..addAll(users);
    }
    return users;
  }

  @override
  Future<List<Map<String, dynamic>>> listWorkersWithProfiles() async {
    // SPRINT-2 FIX: Single JOIN query to fetch everything at once
    final rows = await _client
        .from('users')
        .select('*, worker_profiles(*), worker_services(service_id, services(name, category)), worker_areas(governorate, city)')
        .eq('primary_role', 'worker')
        .eq('status', 'active');
    return (rows as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<User> saveUser(User user) async {
    final payload = mapUserToDb(user);
    final row =
        await _client
            .from('users')
            .upsert(payload)
            .select()
            .maybeSingle();
    final saved =
        row == null
            ? user
            : mapUserFromDb(Map<String, dynamic>.from(row));
    _store?.upsertUser(saved);
    return saved;
  }

  @override
  Future<void> updateAccountStatus({
    required String userId,
    required AccountStatus status,
    String? reason,
    String? changedByAdminId,
  }) async {
    if (userId.trim().isEmpty) return;
    await _client
        .from('users')
        .update({'status': status.value, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', userId);
    final existing = await getUserById(userId);
    if (existing != null) {
      _store?.upsertUser(existing);
    }
  }


  @override
  Future<ClientProfile?> getClientProfile(String userId) async {
    if (userId.trim().isEmpty) return null;
    final row =
        await _client
            .from('client_profiles')
            .select()
            .eq('user_id', userId)
            .maybeSingle();
    if (row == null) return null;
    final profile = mapClientProfileFromDb(Map<String, dynamic>.from(row));
    _store?.upsertClientProfile(profile);
    return profile;
  }


  @override
  Future<void> saveClientProfile(ClientProfile profile) async {
    final payload = mapClientProfileToDb(profile);
    final row =
        await _client
            .from('client_profiles')
            .upsert(payload)
            .select()
            .maybeSingle();
    final saved =
        row == null ? profile : mapClientProfileFromDb(Map<String, dynamic>.from(row));
    _store?.upsertClientProfile(saved);
  }
}
