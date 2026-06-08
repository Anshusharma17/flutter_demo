import 'package:hive/hive.dart';

import 'habit_category.dart';
import 'hive_type_ids.dart';

/// A single actionable item on the task board (Task 3).
///
/// Immutable value object — mutations go through [copyWith] so that the
/// `RxList<Task>` in `TaskController` always replaces elements rather than
/// mutating them in place (which Obx cannot observe).
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.category,
    required this.order,
    required this.createdAt,
    this.isCompleted = false,
    this.dueAt,
  });

  final String id;
  final String title;
  final HabitCategory category;

  /// Stable sort key used by the drag-to-reorder gesture.
  final int order;
  final DateTime createdAt;
  final bool isCompleted;

  /// When set and in the past, the task counts as overdue — the signal the
  /// background sync (Task 4) reports on.
  final DateTime? dueAt;

  bool isOverdueAt(DateTime now) =>
      !isCompleted && dueAt != null && dueAt!.isBefore(now);

  Task copyWith({
    String? id,
    String? title,
    HabitCategory? category,
    int? order,
    DateTime? createdAt,
    bool? isCompleted,
    DateTime? dueAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      dueAt: dueAt ?? this.dueAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          other.id == id &&
          other.title == title &&
          other.category == category &&
          other.order == order &&
          other.createdAt == createdAt &&
          other.isCompleted == isCompleted &&
          other.dueAt == dueAt;

  @override
  int get hashCode =>
      Object.hash(id, title, category, order, createdAt, isCompleted, dueAt);
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = HiveTypeIds.task;

  @override
  Task read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      category: fields[2] as HabitCategory,
      order: fields[3] as int,
      createdAt: fields[4] as DateTime,
      isCompleted: fields[5] as bool? ?? false,
      dueAt: fields[6] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.order)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.isCompleted)
      ..writeByte(6)
      ..write(obj.dueAt);
  }
}
