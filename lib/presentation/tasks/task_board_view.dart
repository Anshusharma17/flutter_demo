import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../data/models/habit_category.dart';
import '../shared/category_visuals.dart';
import 'task_controller.dart';
import 'widgets/spring_task_card.dart';
import 'widgets/task_skeleton.dart';

/// The gesture task board (Task 3).
class TaskBoardView extends GetView<TaskController> {
  const TaskBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Board'),
        actions: [
          IconButton(
            tooltip: 'Dashboard',
            icon: const Icon(Icons.dashboard_outlined),
            onPressed: () => Get.toNamed(AppRoutes.dashboard),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const TaskSkeletonList();
        }
        if (controller.tasks.isEmpty) {
          return const _EmptyBoard();
        }
        return ReorderableListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          buildDefaultDragHandles: true,
          // Live haptic feedback on the long-press pick-up and on drop.
          onReorderStart: (_) => controller.onReorderTick(),
          // Using the classic `onReorder` (insertion-index) semantics on
          // purpose: TaskController.reorder performs the `newIndex -= 1`
          // adjustment itself and is unit-tested against that contract.
          // ignore: deprecated_member_use
          onReorder: controller.reorder,
          proxyDecorator: (child, index, animation) => Material(
            color: Colors.transparent,
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            child: child,
          ),
          itemCount: controller.tasks.length,
          itemBuilder: (context, index) {
            final task = controller.tasks[index];
            return SpringTaskCard(
              key: ValueKey(task.id),
              task: task,
              onComplete: () => controller.toggleComplete(task),
            );
          },
        );
      }),
    );
  }

  void _showAddSheet(BuildContext context) {
    final textController = TextEditingController();
    final selected = HabitCategory.move.obs;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New task', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: textController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'What do you want to track?',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _submit(textController, selected.value),
            ),
            const SizedBox(height: 16),
            Obx(
              () => Wrap(
                spacing: 8,
                children: [
                  for (final c in HabitCategory.values)
                    ChoiceChip(
                      label: Text(c.label),
                      avatar: Icon(c.icon, size: 18, color: c.color),
                      selected: selected.value == c,
                      onSelected: (_) => selected.value = c,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _submit(textController, selected.value),
                child: const Text('Add task'),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _submit(TextEditingController text, HabitCategory category) {
    final title = text.text.trim();
    if (title.isEmpty) return;
    controller.addTask(title: title, category: category);
    Get.back<void>();
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.checklist_rtl,
              size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          const Text('No tasks yet — tap + to add one'),
        ],
      ),
    );
  }
}
