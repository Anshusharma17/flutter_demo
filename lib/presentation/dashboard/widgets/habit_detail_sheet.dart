import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/habit.dart';
import '../../shared/category_visuals.dart';
import '../dashboard_controller.dart';

/// Opens the custom habit detail sheet (Task 6). We pass
/// `backgroundColor: transparent` and draw our own surface + drag handle so it
/// is explicitly NOT the `showModalBottomSheet` default chrome.
void showHabitDetailSheet(Habit habit) {
  Get.bottomSheet(
    _HabitDetailSheet(habitId: habit.id),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

class _HabitDetailSheet extends StatelessWidget {
  const _HabitDetailSheet({required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // GetBuilder (not Obx): habit data is a plain list refreshed via
    // `update(['rings'])`; we only need to rebuild when it actually changes,
    // which is exactly when that id fires.
    return GetBuilder<DashboardController>(
      id: 'rings',
      builder: (controller) {
        final habit = controller.habitById(habitId);
        if (habit == null) return const SizedBox.shrink();
        final color = habit.category.color;
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Custom drag handle.
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(habit.category.icon, color: color, size: 30),
              ),
              const SizedBox(height: 14),
              Text(habit.title, style: theme.textTheme.headlineSmall),
              Text(
                habit.category.label,
                style: theme.textTheme.bodyMedium?.copyWith(color: color),
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: habit.completion,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
                minHeight: 10,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 8),
              Text(
                '${habit.progress} / ${habit.goal} ${habit.unit}',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: color),
                  onPressed: () => controller.incrementHabit(habit),
                  icon: const Icon(Icons.add),
                  label: const Text('Log progress'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
