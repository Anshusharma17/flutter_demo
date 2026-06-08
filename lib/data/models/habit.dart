import 'package:hive/hive.dart';

import 'habit_category.dart';
import 'hive_type_ids.dart';

/// A tracked habit that drives one of the dashboard activity rings (Task 6).
///
/// [progress] / [goal] yields the ring fill fraction.
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.goal,
    required this.progress,
    this.unit = 'reps',
  });

  final String id;
  final String title;
  final HabitCategory category;

  /// Target value for the day (denominator of the ring).
  final int goal;

  /// Current accumulated value (numerator of the ring).
  final int progress;
  final String unit;

  /// Clamped 0..1 fill fraction for the ring painter.
  double get completion => goal <= 0 ? 0 : (progress / goal).clamp(0.0, 1.0);

  Habit copyWith({
    String? id,
    String? title,
    HabitCategory? category,
    int? goal,
    int? progress,
    String? unit,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      goal: goal ?? this.goal,
      progress: progress ?? this.progress,
      unit: unit ?? this.unit,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Habit &&
          other.id == id &&
          other.title == title &&
          other.category == category &&
          other.goal == goal &&
          other.progress == progress &&
          other.unit == unit;

  @override
  int get hashCode =>
      Object.hash(id, title, category, goal, progress, unit);
}

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = HiveTypeIds.habit;

  @override
  Habit read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return Habit(
      id: fields[0] as String,
      title: fields[1] as String,
      category: fields[2] as HabitCategory,
      goal: fields[3] as int,
      progress: fields[4] as int,
      unit: fields[5] as String? ?? 'reps',
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.goal)
      ..writeByte(4)
      ..write(obj.progress)
      ..writeByte(5)
      ..write(obj.unit);
  }
}
