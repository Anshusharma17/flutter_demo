import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

/// Returns the tasks that are overdue at [now] (Task 4). [now] is injected so
/// the background-sync logic is deterministic and unit-testable.
class GetOverdueTasks {
  const GetOverdueTasks(this._repository);

  final TaskRepository _repository;

  List<Task> call({required DateTime now}) => _repository
      .getAll()
      .where((task) => task.isOverdueAt(now))
      .toList(growable: false);
}
