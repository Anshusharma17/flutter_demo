import 'dart:math' as math;

import '../../data/models/habit_category.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

/// Creates a new task at the end of the board and persists it.
///
/// [id] and [createdAt] are injected (rather than generated internally) so the
/// use case stays deterministic and unit-testable.
class AddTask {
  const AddTask(this._repository);

  final TaskRepository _repository;

  Future<Task> call({
    required String id,
    required String title,
    required HabitCategory category,
    required DateTime createdAt,
    DateTime? dueAt,
  }) async {
    final existing = _repository.getAll();
    final nextOrder = existing.isEmpty
        ? 0
        : existing.map((t) => t.order).reduce(math.max) + 1;
    final task = Task(
      id: id,
      title: title,
      category: category,
      order: nextOrder,
      createdAt: createdAt,
      dueAt: dueAt,
    );
    await _repository.upsert(task);
    return task;
  }
}
