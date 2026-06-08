import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

/// Returns all tasks in board order: incomplete first (by their drag order),
/// completed tasks sink to the bottom. Pure, synchronous, fully unit-tested.
class GetTasks {
  const GetTasks(this._repository);

  final TaskRepository _repository;

  List<Task> call() {
    final tasks = _repository.getAll();
    tasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.order.compareTo(b.order);
    });
    return tasks;
  }
}
