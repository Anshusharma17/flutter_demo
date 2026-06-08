import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../data/repositories/habit_repository.dart';
import 'habit_detail_controller.dart';

class HabitDetailBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.find<StorageService>();
    Get.lazyPut<HabitDetailController>(
      () => HabitDetailController(
        repository: HiveHabitRepository(storage.habitBox),
        habitId: Get.parameters['id'] ?? '',
      ),
    );
  }
}
