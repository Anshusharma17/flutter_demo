import '../core/services/storage_service.dart';
import 'models/habit.dart';
import 'models/habit_category.dart';
import 'models/task.dart';

/// Seeds demo content on first launch so the rings/board aren't empty.
///
/// Idempotent: only writes when the relevant box is empty, so it never clobbers
/// real user data on later launches.
Future<void> seedInitialData(StorageService storage, {DateTime? now}) async {
  final at = now ?? DateTime.now();

  if (storage.habitBox.isEmpty) {
    final habits = <Habit>[
      const Habit(
        id: 'h_move',
        title: 'Move',
        category: HabitCategory.move,
        goal: 30,
        progress: 18,
        unit: 'min',
      ),
      const Habit(
        id: 'h_focus',
        title: 'Deep Work',
        category: HabitCategory.focus,
        goal: 4,
        progress: 2,
        unit: 'sessions',
      ),
      const Habit(
        id: 'h_mind',
        title: 'Meditate',
        category: HabitCategory.mindfulness,
        goal: 10,
        progress: 7,
        unit: 'min',
      ),
    ];
    await storage.habitBox.putAll({for (final h in habits) h.id: h});
  }

  if (storage.taskBox.isEmpty) {
    final tasks = <Task>[
      Task(
        id: 't_run',
        title: 'Morning run',
        category: HabitCategory.move,
        order: 0,
        createdAt: at,
        dueAt: at.subtract(const Duration(hours: 2)), // overdue (for sync demo)
      ),
      Task(
        id: 't_plan',
        title: 'Write project plan',
        category: HabitCategory.focus,
        order: 1,
        createdAt: at,
        dueAt: at.add(const Duration(hours: 4)),
      ),
      Task(
        id: 't_breathe',
        title: '10 min breathing',
        category: HabitCategory.mindfulness,
        order: 2,
        createdAt: at,
      ),
      Task(
        id: 't_stretch',
        title: 'Evening stretch',
        category: HabitCategory.move,
        order: 3,
        createdAt: at,
        isCompleted: true,
      ),
    ];
    await storage.taskBox.putAll({for (final t in tasks) t.id: t});
  }
}
