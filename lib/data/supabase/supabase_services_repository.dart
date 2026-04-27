import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/domain.dart';
import 'supabase_mappers.dart';

class SupabaseServicesRepository implements ServicesRepository {
  final SupabaseClient _client;

  SupabaseServicesRepository(this._client);

  @override
  Future<List<Service>> listActiveServices() async {
    final rows = await _client
        .from('services')
        .select()
        .eq('is_active', true)
        .order('name');
    return (rows as List)
        .map((row) => mapServiceFromDb(Map<String, dynamic>.from(row)))
        .toList();
  }
}
