import '../enums/user_role.dart';
import '../models/client_profile.dart';
import '../models/user.dart';
import '../models/worker_profile.dart';
import 'contracts.dart';

abstract class UsersRepository {
  Future<User?> getUserById(String userId);

  Future<User?> getUserByEmail(String email);

  Future<List<User>> listUsers(UserQuery query);

  /// SPRINT-2 FIX: Fetch active workers along with their profiles, services, and areas
  /// in a single JOIN query to eliminate N+1 API calls.
  Future<List<Map<String, dynamic>>> listWorkersWithProfiles();

  Future<User> saveUser(User user);

  Future<void> updateAccountStatus({
    required String userId,
    required AccountStatus status,
    String? reason,
    String? changedByAdminId,
  });

  Future<ClientProfile?> getClientProfile(String userId);

  Future<void> saveClientProfile(ClientProfile profile);
}
