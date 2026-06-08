import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/data/models/habit_category.dart';
import 'package:pulsetrack/data/models/task.dart';
import 'package:pulsetrack/domain/use_cases/add_task.dart';
import 'package:pulsetrack/domain/use_cases/complete_task.dart';
import 'package:pulsetrack/domain/use_cases/get_tasks.dart';
import 'package:pulsetrack/domain/use_cases/reorder_tasks.dart';
import 'package:pulsetrack/presentation/tasks/task_controller.dart';

import 'test_helpers.dart';

Task _task(String id, int order) => Task(
      id: id,
      title: 'Task $id',
      category: HabitCategory.move,
      order: order,
      createdAt: DateTime(2024, 1, 1),
    );

void main() {
  TaskController build(FakeTaskRepository repo) => TaskController(
        getTasks: GetTasks(repo),
        completeTask: CompleteTask(repo),
        reorderTasks: ReorderTasks(repo),
        addTask: AddTask(repo),
      );

  test('load populates tasks and clears loading flag', () async {
    final repo = FakeTaskRepository([_task('a', 0), _task('b', 1)]);
    final c = build(repo);
    expect(c.isLoading.value, isTrue);
    await c.load();
    expect(c.isLoading.value, isFalse);
    expect(c.tasks.length, 2);
  });

  test('toggleComplete completes and sinks task to bottom', () async {
    final repo = FakeTaskRepository([_task('a', 0), _task('b', 1)]);
    final c = build(repo);
    await c.load();
    await c.toggleComplete(c.tasks.first); // completes 'a'
    expect(repo.getById('a')!.isCompleted, isTrue);
    expect(c.tasks.last.id, 'a'); // completed sinks
  });

  test('reorder moves item and reindexes order', () async {
    final repo =
        FakeTaskRepository([_task('a', 0), _task('b', 1), _task('c', 2)]);
    final c = build(repo);
    await c.load();
    await c.reorder(0, 2); // move 'a' down
    expect(c.tasks.map((t) => t.id), ['b', 'a', 'c']);
    expect(c.tasks[0].order, 0);
    expect(c.tasks[1].order, 1);
    expect(repo.getById('b')!.order, 0);
  });

  test('addTask appends to board and persists', () async {
    final repo = FakeTaskRepository([_task('a', 0)]);
    final c = build(repo);
    await c.load();
    await c.addTask(title: 'New one', category: HabitCategory.focus);
    expect(c.tasks.any((t) => t.title == 'New one'), isTrue);
    expect(repo.getAll().length, 2);
  });
}
