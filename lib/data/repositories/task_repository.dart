import 'package:hive/hive.dart';

import '../models/task.dart';

/// Data-layer contract for task persistence.
///
/// Controllers / use cases depend on this interface, never on Hive directly —
/// that is what lets the unit tests inject an in-memory fake and reach the
/// 60% coverage target without opening a real box.
abstract interface class TaskRepository {
  List<Task> getAll();
  Task? getById(String id);
  Future<void> upsert(Task task);
  Future<void> upsertAll(Iterable<Task> tasks);
  Future<void> delete(String id);
}

/// Hive-backed implementation. Keyed by [Task.id] so updates are O(1).
class HiveTaskRepository implements TaskRepository {
  HiveTaskRepository(this._box);

  final Box<Task> _box;

  @override
  List<Task> getAll() => _box.values.toList(growable: false);

  @override
  Task? getById(String id) => _box.get(id);

  @override
  Future<void> upsert(Task task) => _box.put(task.id, task);

  @override
  Future<void> upsertAll(Iterable<Task> tasks) =>
      _box.putAll({for (final t in tasks) t.id: t});

  @override
  Future<void> delete(String id) => _box.delete(id);
}
