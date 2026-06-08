import 'package:get/get.dart';

import '../../data/repositories/task_repository.dart';
import '../../domain/use_cases/get_overdue_tasks.dart';
import '../../presentation/sync/sync_controller.dart';
import '../services/auth_service.dart';
import '../services/deep_link_service.dart';
import '../services/font_scale_service.dart';
import '../services/haptic_service.dart';
import '../services/storage_service.dart';
import '../services/sync_service.dart';
import '../theme/theme_controller.dart';

/// Registers every long-lived (permanent) dependency the app + middleware need
/// before any route is shown (brief §3).
///
/// Called explicitly from `main()` AFTER `StorageService` has been
/// `putAsync`-initialised, so the synchronous `Get.find<StorageService>()`
/// below is guaranteed to resolve and everything is in place before the first
/// `GetMaterialApp` build (avoids the route guards finding a missing service).
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.find<StorageService>();

    // Stateless, long-lived services (brief §3: GetxService for these).
    Get.put<HapticService>(HapticService(), permanent: true);
    Get.put<FontScaleService>(FontScaleService(), permanent: true);
    Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<DeepLinkService>(DeepLinkService(), permanent: true);

    // Theme + font-scale (Task 7).
    Get.put<ThemeController>(
      ThemeController(
        storage: storage,
        fontScaleService: Get.find<FontScaleService>(),
      ),
      permanent: true,
    );

    // Background sync (Task 4).
    final TaskRepository taskRepository =
        HiveTaskRepository(storage.taskBox);
    final syncService = Get.put<SyncService>(
      SyncService(
        getOverdueTasks: GetOverdueTasks(taskRepository),
        storage: storage,
      ),
      permanent: true,
    );
    Get.put<SyncController>(
      SyncController(syncService: syncService, storage: storage),
      permanent: true,
    );
  }
}
