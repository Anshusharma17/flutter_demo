import 'package:get/get.dart';

import '../../core/services/haptic_service.dart';
import '../../data/models/habit_category.dart';
import '../../data/models/task.dart';
import '../../domain/use_cases/add_task.dart';
import '../../domain/use_cases/complete_task.dart';
import '../../domain/use_cases/get_tasks.dart';
import '../../domain/use_cases/reorder_tasks.dart';

/// State for the gesture task board (Task 3).
///
/// All board state is a single `RxList<Task>` (brief requirement). Persistence
/// flows through use cases -> repository -> Hive. The controller imports no
/// Flutter widget types.
class TaskController extends GetxController {
  TaskController({
    required GetTasks getTasks,
    required CompleteTask completeTask,
    required ReorderTasks reorderTasks,
    required AddTask addTask,
    HapticService? haptics,
  })  : _getTasks = getTasks,
        _completeTask = completeTask,
        _reorderTasks = reorderTasks,
        _addTask = addTask,
        _haptics = haptics;

  final GetTasks _getTasks;
  final CompleteTask _completeTask;
  final ReorderTasks _reorderTasks;
  final AddTask _addTask;
  final HapticService? _haptics;

  final RxList<Task> tasks = <Task>[].obs;

  /// Drives the skeleton loader while the cold-start Hive read completes.
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    // Hive reads are synchronous once the box is open, but on a true cold start
    // the box-open IO has a few hundred ms of latency. We yield a frame so the
    // skeleton screen is actually shown rather than flashing.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    tasks.assignAll(_getTasks());
    isLoading.value = false;
  }

  /// Tap-to-complete (and swipe-to-complete) — toggles, persists, re-sorts so
  /// completed tasks sink, and fires a success haptic.
  Future<void> toggleComplete(Task task) async {
    final updated = await _completeTask(task);
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = updated;
    }
    _sort();
    if (updated.isCompleted) {
      _haptics?.success();
    } else {
      _haptics?.light();
    }
  }

  /// Live haptic "tick" emitted as a card is dragged over a new slot (Task 3b).
  void onReorderTick() => _haptics?.light();

  /// Commits a drag-to-reorder. Reassigns [Task.order] to the new index and
  /// persists so the ordering survives a cold start.
  Future<void> reorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final moved = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, moved);
    _haptics?.success();
    final persisted = await _reorderTasks(tasks.toList(growable: false));
    tasks.assignAll(persisted);
  }

  Future<void> addTask({
    required String title,
    required HabitCategory category,
    DateTime? dueAt,
  }) async {
    final now = DateTime.now();
    await _addTask(
      id: 'task_${now.microsecondsSinceEpoch}',
      title: title,
      category: category,
      createdAt: now,
      dueAt: dueAt,
    );
    tasks.assignAll(_getTasks());
    _haptics?.light();
  }

  void _sort() {
    tasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.order.compareTo(b.order);
    });
    tasks.refresh();
  }
}
