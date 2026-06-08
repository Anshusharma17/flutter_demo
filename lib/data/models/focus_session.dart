import 'package:hive/hive.dart';

import 'hive_type_ids.dart';

/// A completed (or in-progress) Pomodoro focus session (Task 6 / deep links).
class FocusSession {
  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.plannedDuration,
    this.completedAt,
  });

  final String id;
  final DateTime startedAt;
  final Duration plannedDuration;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  FocusSession copyWith({
    String? id,
    DateTime? startedAt,
    Duration? plannedDuration,
    DateTime? completedAt,
  }) {
    return FocusSession(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      plannedDuration: plannedDuration ?? this.plannedDuration,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

class FocusSessionAdapter extends TypeAdapter<FocusSession> {
  @override
  final int typeId = HiveTypeIds.focusSession;

  @override
  FocusSession read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return FocusSession(
      id: fields[0] as String,
      startedAt: fields[1] as DateTime,
      plannedDuration: Duration(seconds: fields[2] as int),
      completedAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, FocusSession obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startedAt)
      ..writeByte(2)
      ..write(obj.plannedDuration.inSeconds)
      ..writeByte(3)
      ..write(obj.completedAt);
  }
}
