import 'package:hive/hive.dart';

import '../models/habit.dart';

/// Data-layer contract for habit persistence (drives the dashboard rings).
abstract interface class HabitRepository {
  List<Habit> getAll();
  Habit? getById(String id);
  Future<void> upsert(Habit habit);
  Future<void> upsertAll(Iterable<Habit> habits);
}

class HiveHabitRepository implements HabitRepository {
  HiveHabitRepository(this._box);

  final Box<Habit> _box;

  @override
  List<Habit> getAll() => _box.values.toList(growable: false);

  @override
  Habit? getById(String id) => _box.get(id);

  @override
  Future<void> upsert(Habit habit) => _box.put(habit.id, habit);

  @override
  Future<void> upsertAll(Iterable<Habit> habits) =>
      _box.putAll({for (final h in habits) h.id: h});
}
