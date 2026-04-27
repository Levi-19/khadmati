import '../models/worker_profile.dart';
import '../models/worker_portfolio_item.dart';
import '../models/worker_portfolio_image.dart';
import '../models/worker_service.dart';
import '../models/worker_area.dart';

abstract class WorkerRepository {
  Future<void> updateAvailability(String workerId, bool isAvailable);
  Future<void> syncWorkerAreasAndServices(String workerId, List<String> areas, List<String> professions);
  Future<WorkerProfile?> getWorkerProfile(String userId);
  Future<void> saveWorkerProfile(WorkerProfile profile);
  /// Atomically increments completed_orders_count in DB.
  /// Use this instead of saveWorkerProfile() to avoid overwriting
  /// DB-trigger-managed fields like avg_rating.
  Future<void> incrementCompletedOrdersCount(String workerId);
  Future<WorkerPortfolioItem> savePortfolioItem(String workerId, String title, String description);
  Future<void> savePortfolioImages(String itemId, List<String> imagePaths);
  Future<void> updatePortfolioItem(String itemId, String title, String description);
  Future<void> deletePortfolioImages(String itemId);
  Future<void> deletePortfolioItem(String itemId, String workerId);
  Future<List<WorkerPortfolioItem>> listPortfolioItems(String workerId);
  Future<List<WorkerPortfolioImage>> listPortfolioImages(String itemId);
  Future<List<WorkerService>> listWorkerServices(String workerId);
  Future<List<WorkerArea>> listWorkerAreas(String workerId);
}
