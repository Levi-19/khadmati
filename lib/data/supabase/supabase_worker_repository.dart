import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/domain.dart';
import 'supabase_mappers.dart';

class SupabaseWorkerRepository implements WorkerRepository {
  final SupabaseClient _client;

  SupabaseWorkerRepository(this._client);

  @override
  Future<void> updateAvailability(String workerId, bool isAvailable) async {
    await _client.from('worker_profiles').update({
      'is_available': isAvailable,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('user_id', workerId);
  }

  @override
  Future<WorkerProfile?> getWorkerProfile(String userId) async {
    final row = await _client.from('worker_profiles').select().eq('user_id', userId).maybeSingle();
    if (row == null) return null;

    final serviceRows = await _client
        .from('worker_services')
        .select('service_id, services(name)')
        .eq('worker_user_id', userId);
    
    final professions = (serviceRows as List)
        .map((item) => (item as Map<String, dynamic>)['services']?['name']?.toString())
        .whereType<String>()
        .toList();

    return mapWorkerProfileFromDb(Map<String, dynamic>.from(row), professions: professions);
  }

  @override
  Future<void> saveWorkerProfile(WorkerProfile profile) async {
    // Use mapWorkerProfileToDb to ensure correct snake_case column names (e.g., activated_by_admin)
    // profile.toMap() sends camelCase keys which Supabase rejects (PGRST204)
    // avg_rating and completed_orders_count are excluded from mapWorkerProfileToDb (DB trigger owns them)
    await _client.from('worker_profiles').upsert(mapWorkerProfileToDb(profile));
  }

  @override
  Future<void> incrementCompletedOrdersCount(String workerId) async {
    // SPRINT-1 FIX: Use raw SQL for an atomic increment instead of read-modify-write.
    // The read-modify-write pattern (getProfile → +1 → saveProfile) was overwriting avg_rating
    // with a stale Flutter-cached value, corrupting the DB trigger's calculated value.
    await _client.rpc('increment_completed_orders_count', params: {
      'p_worker_id': workerId,
    });
  }

  @override
  Future<void> syncWorkerAreasAndServices(String workerId, List<String> areas, List<String> professions) async {
    // Delete existing (table name is 'worker_areas', NOT 'worker_work_areas' — confirmed in DB)
    await _client.from('worker_areas').delete().eq('worker_user_id', workerId);
    await _client.from('worker_services').delete().eq('worker_user_id', workerId);

    // Insert new areas (table is 'worker_areas', confirmed from DB schema)
    if (areas.isNotEmpty) {
      final areaPayload = areas.map((a) => {'worker_user_id': workerId, 'governorate': a}).toList();
      await _client.from('worker_areas').insert(areaPayload);
    }

    // Insert new services/professions
    if (professions.isNotEmpty) {
      final serviceRows = await _client.from('services').select('id, name').inFilter('name', professions);
      if (serviceRows.isNotEmpty) {
        final servicePayload = serviceRows.map((s) => {
          'worker_user_id': workerId,
          'service_id': s['id'],
        }).toList();
        await _client.from('worker_services').insert(servicePayload);
      }
    }
  }

  @override
  Future<WorkerPortfolioItem> savePortfolioItem(String workerId, String title, String description) async {
    final row = await _client.from('worker_portfolio_items').insert({
      'worker_user_id': workerId,
      'title': title.trim(),
      'description': description.trim(),
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    }).select().single();
    return mapWorkerPortfolioItemFromDb(Map<String, dynamic>.from(row));
  }

  @override
  Future<void> savePortfolioImages(String itemId, List<String> imagePaths) async {
    if (imagePaths.isEmpty) return;
    final payload = imagePaths.asMap().entries.map((e) => {
      'portfolio_item_id': itemId,
      'image_path': e.value,
      'sort_order': e.key,
      'created_at': DateTime.now().toIso8601String(),
    }).toList();
    await _client.from('worker_portfolio_images').insert(payload);
  }

  @override
  Future<void> updatePortfolioItem(String itemId, String title, String description) async {
    await _client.from('worker_portfolio_items').update({
      'title': title.trim(),
      'description': description.trim(),
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', itemId);
  }

  @override
  Future<void> deletePortfolioImages(String itemId) async {
    await _client.from('worker_portfolio_images').delete().eq('portfolio_item_id', itemId);
  }

  @override
  Future<void> deletePortfolioItem(String itemId, String workerId) async {
    await _client.from('worker_portfolio_items').delete().eq('id', itemId).eq('worker_user_id', workerId);
  }

  @override
  Future<List<WorkerPortfolioItem>> listPortfolioItems(String workerId) async {
    final rows = await _client.from('worker_portfolio_items').select().eq('worker_user_id', workerId).order('created_at', ascending: false);
    return (rows as List).map((r) => mapWorkerPortfolioItemFromDb(Map<String, dynamic>.from(r))).toList();
  }

  @override
  Future<List<WorkerPortfolioImage>> listPortfolioImages(String itemId) async {
    final rows = await _client.from('worker_portfolio_images').select().eq('portfolio_item_id', itemId).order('sort_order');
    return (rows as List).map((r) => mapWorkerPortfolioImageFromDb(Map<String, dynamic>.from(r))).toList();
  }

  @override
  Future<List<WorkerService>> listWorkerServices(String workerId) async {
    final rows = await _client.from('worker_services').select().eq('worker_user_id', workerId);
    return (rows as List).map((r) => mapWorkerServiceFromDb(Map<String, dynamic>.from(r))).toList();
  }

  @override
  Future<List<WorkerArea>> listWorkerAreas(String workerId) async {
    final rows = await _client.from('worker_areas').select().eq('worker_user_id', workerId);
    return (rows as List).map((r) => mapWorkerAreaFromDb(Map<String, dynamic>.from(r))).toList();
  }
}
