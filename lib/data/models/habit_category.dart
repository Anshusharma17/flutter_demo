import 'package:hive/hive.dart';

import 'hive_type_ids.dart';

/// The three habit "rings" surfaced on the dashboard, inspired by the Apple
/// Watch activity rings. Stored in Hive by index via [HabitCategoryAdapter].
///
/// NOTE: this is a pure-Dart model. It intentionally carries no `Color`/UI
/// concern — the mapping to colours lives in the presentation layer
/// (`presentation/dashboard/widgets/activity_rings_painter.dart`).
enum HabitCategory {
  move('Move'),
  focus('Focus'),
  mindfulness('Mindfulness');

  const HabitCategory(this.label);

  final String label;

  static HabitCategory fromName(String name) =>
      HabitCategory.values.firstWhere(
        (c) => c.name == name,
        orElse: () => HabitCategory.move,
      );
}

class HabitCategoryAdapter extends TypeAdapter<HabitCategory> {
  @override
  final int typeId = HiveTypeIds.habitCategory;

  @override
  HabitCategory read(BinaryReader reader) {
    final index = reader.readByte();
    if (index < 0 || index >= HabitCategory.values.length) {
      return HabitCategory.move;
    }
    return HabitCategory.values[index];
  }

  @override
  void write(BinaryWriter writer, HabitCategory obj) {
    writer.writeByte(obj.index);
  }
}
