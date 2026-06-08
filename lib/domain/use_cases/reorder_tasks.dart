import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

/// Persists a new board ordering after a drag-to-reorder gesture (Task 3).
/// Reassigns the [Task.order] field to the list index so the order survives a
/// cold start.
class ReorderTasks {
  const ReorderTasks(this._repository);

  final TaskRepository _repository;

  Future<List<Task>> call(List<Task> ordered) async {
    final reindexed = <Task>[
      for (var i = 0; i < ordered.length; i++) ordered[i].copyWith(order: i),
    ];
    await _repository.upsertAll(reindexed);
    return reindexed;
  }
}
