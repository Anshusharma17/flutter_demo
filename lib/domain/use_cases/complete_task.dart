import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

/// Toggles (or explicitly sets) a task's completion and persists it.
/// Returns the updated immutable [Task] for the controller to swap into its
/// `RxList`.
class CompleteTask {
  const CompleteTask(this._repository);

  final TaskRepository _repository;

  Future<Task> call(Task task, {bool? completed}) async {
    final updated = task.copyWith(isCompleted: completed ?? !task.isCompleted);
    await _repository.upsert(updated);
    return updated;
  }
}
