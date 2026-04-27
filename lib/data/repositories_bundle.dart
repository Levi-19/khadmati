import '../domain/domain.dart';
import 'local/local_memory_store.dart';
import 'supabase/supabase_worker_repository.dart';
import 'supabase/supabase_services_repository.dart';

abstract class RepositoriesBundle {
  LocalMemoryStore get store;
  UsersRepository get usersRepository;
  OrdersRepository get ordersRepository;
  ChatRepository get chatRepository;
  NotificationsRepository get notificationsRepository;
  AdminRepository get adminRepository;
  WorkerRepository get workerRepository;
  ServicesRepository get servicesRepository;
}
