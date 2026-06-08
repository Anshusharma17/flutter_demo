import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../shared/category_visuals.dart';
import 'habit_detail_controller.dart';

class HabitDetailView extends GetView<HabitDetailController> {
  const HabitDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Habit')),
      body: Obx(() {
        final habit = controller.habit.value;
        if (habit == null) {
          return Center(
            child: Text('Habit "${controller.habitId}" not found'),
          );
        }
        final color = habit.category.color;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(habit.category.icon, color: color, size: 32),
                  const SizedBox(width: 12),
                  Text(habit.title, style: theme.textTheme.headlineSmall),
                ],
              ),
              const SizedBox(height: 24),
              LinearProgressIndicator(
                value: habit.completion,
                color: color,
                minHeight: 12,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 12),
              Text('${habit.progress} / ${habit.goal} ${habit.unit}',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('Opened via deep link: id=${controller.habitId}',
                  style: theme.textTheme.bodySmall),
            ],
          ),
        );
      }),
    );
  }
}
