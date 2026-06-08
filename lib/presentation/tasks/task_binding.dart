import 'package:get/get.dart';

import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/use_cases/add_task.dart';
import '../../domain/use_cases/complete_task.dart';
import '../../domain/use_cases/get_tasks.dart';
import '../../domain/use_cases/reorder_tasks.dart';
import 'task_controller.dart';

/// Per-screen binding for the task board. Composes the data + domain layers
/// (repository -> use cases) and injects them into [TaskController].
class TaskBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.find<StorageService>();
    final TaskRepository repository = HiveTaskRepository(storage.taskBox);

    Get.lazyPut<TaskController>(
      () => TaskController(
        getTasks: GetTasks(repository),
        completeTask: CompleteTask(repository),
        reorderTasks: ReorderTasks(repository),
        addTask: AddTask(repository),
        haptics: Get.find<HapticService>(),
      ),
    );
  }
}
