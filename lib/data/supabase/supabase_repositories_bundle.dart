import '../../domain/domain.dart';
import '../local/local_memory_store.dart';
import '../repositories_bundle.dart';
import '../local/local_admin_repository.dart';
import 'supabase_chat_repository.dart';
import 'supabase_notifications_repository.dart';
import 'supabase_orders_repository.dart';
import 'supabase_users_repository.dart';
import 'supabase_worker_repository.dart';
import 'supabase_services_repository.dart';
import 'supabase_client_provider.dart';

class SupabaseRepositoriesBundle implements RepositoriesBundle {
  factory SupabaseRepositoriesBundle._() {
    final store = LocalMemoryStore.createEmpty();
    return SupabaseRepositoriesBundle._internal(store);
  }

  SupabaseRepositoriesBundle._internal(this.store)
    : usersRepository = SupabaseUsersRepository(store: store),
      ordersRepository = SupabaseOrdersRepository(store: store),
      chatRepository = SupabaseChatRepository(store: store),
      notificationsRepository = SupabaseNotificationsRepository(store: store),
      adminRepository = LocalAdminRepository(store),
      workerRepository = SupabaseWorkerRepository(SupabaseClientProvider.client),
      servicesRepository = SupabaseServicesRepository(SupabaseClientProvider.client);

  static final SupabaseRepositoriesBundle instance =
      SupabaseRepositoriesBundle._();

  @override
  final LocalMemoryStore store;
  @override
  final UsersRepository usersRepository;
  @override
  final OrdersRepository ordersRepository;
  @override
  final ChatRepository chatRepository;
  @override
  final NotificationsRepository notificationsRepository;
  @override
  final AdminRepository adminRepository;
  @override
  final WorkerRepository workerRepository;
  @override
  final ServicesRepository servicesRepository;
}
