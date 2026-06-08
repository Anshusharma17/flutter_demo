import 'package:flutter/material.dart';

import '../../data/models/habit_category.dart';

/// Presentation-layer mapping from the pure-Dart [HabitCategory] enum to its
/// colour + icon. Lives here (not on the model) so the data layer stays free of
/// Flutter imports.
extension CategoryVisuals on HabitCategory {
  Color get color => switch (this) {
        HabitCategory.move => const Color(0xFFFF375F), // activity red/pink
        HabitCategory.focus => const Color(0xFF34C759), // green
        HabitCategory.mindfulness => const Color(0xFF0A84FF), // blue
      };

  IconData get icon => switch (this) {
        HabitCategory.move => Icons.directions_run,
        HabitCategory.focus => Icons.center_focus_strong,
        HabitCategory.mindfulness => Icons.self_improvement,
      };
}
