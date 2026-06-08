import 'package:get/get.dart';

import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/focus_session_repository.dart';
import '../../data/repositories/habit_repository.dart';
import '../../domain/use_cases/save_focus_session.dart';
import 'dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.find<StorageService>();
    final habitRepository = HiveHabitRepository(storage.habitBox);
    final sessionRepository = HiveFocusSessionRepository(storage.sessionBox);

    Get.lazyPut<DashboardController>(
      () => DashboardController(
        habitRepository: habitRepository,
        saveFocusSession: SaveFocusSession(sessionRepository),
        haptics: Get.find<HapticService>(),
      ),
    );
  }
}
