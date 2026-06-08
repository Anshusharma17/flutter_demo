import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/data/models/focus_session.dart';
import 'package:pulsetrack/data/models/habit_category.dart';
import 'package:pulsetrack/data/models/task.dart';
import 'package:pulsetrack/domain/use_cases/add_task.dart';
import 'package:pulsetrack/domain/use_cases/complete_task.dart';
import 'package:pulsetrack/domain/use_cases/get_overdue_tasks.dart';
import 'package:pulsetrack/domain/use_cases/get_tasks.dart';
import 'package:pulsetrack/domain/use_cases/reorder_tasks.dart';
import 'package:pulsetrack/domain/use_cases/save_focus_session.dart';

import 'test_helpers.dart';

Task _task(
  String id, {
  int order = 0,
  bool done = false,
  HabitCategory category = HabitCategory.move,
  DateTime? due,
}) =>
    Task(
      id: id,
      title: 'Task $id',
      category: category,
      order: order,
      createdAt: DateTime(2024, 1, 1),
      isCompleted: done,
      dueAt: due,
    );

void main() {
  group('GetTasks', () {
    test('sorts incomplete-first then by order', () {
      final repo = FakeTaskRepository([
        _task('a', order: 2),
        _task('b', order: 0, done: true),
        _task('c', order: 1),
      ]);
      final result = GetTasks(repo)();
      expect(result.map((t) => t.id), ['c', 'a', 'b']);
    });

    test('returns empty for empty repo', () {
      expect(GetTasks(FakeTaskRepository())(), isEmpty);
    });
  });

  group('CompleteTask', () {
    test('toggles completion and persists', () async {
      final repo = FakeTaskRepository([_task('a')]);
      final updated = await CompleteTask(repo)(_task('a'));
      expect(updated.isCompleted, isTrue);
      expect(repo.getById('a')!.isCompleted, isTrue);
    });

    test('honours explicit completed flag', () async {
      final repo = FakeTaskRepository([_task('a', done: true)]);
      final updated = await CompleteTask(repo)(_task('a', done: true),
          completed: false);
      expect(updated.isCompleted, isFalse);
    });
  });

  group('ReorderTasks', () {
    test('reassigns order to list index and persists', () async {
      final repo = FakeTaskRepository();
      final reordered = await ReorderTasks(repo)([
        _task('x', order: 5),
        _task('y', order: 3),
      ]);
      expect(reordered[0].order, 0);
      expect(reordered[1].order, 1);
      expect(repo.getById('x')!.order, 0);
    });
  });

  group('AddTask', () {
    test('appends with next order', () async {
      final repo = FakeTaskRepository([_task('a', order: 0), _task('b', order: 1)]);
      final created = await AddTask(repo)(
        id: 'c',
        title: 'New',
        category: HabitCategory.focus,
        createdAt: DateTime(2024, 2, 2),
      );
      expect(created.order, 2);
      expect(repo.getById('c'), isNotNull);
    });

    test('first task gets order 0', () async {
      final repo = FakeTaskRepository();
      final created = await AddTask(repo)(
        id: 'first',
        title: 'First',
        category: HabitCategory.move,
        createdAt: DateTime(2024, 2, 2),
      );
      expect(created.order, 0);
    });
  });

  group('GetOverdueTasks', () {
    test('returns only past-due incomplete tasks', () {
      final now = DateTime(2024, 6, 1, 12);
      final repo = FakeTaskRepository([
        _task('overdue', due: now.subtract(const Duration(hours: 1))),
        _task('future', due: now.add(const Duration(hours: 1))),
        _task('done', done: true, due: now.subtract(const Duration(hours: 1))),
        _task('no-due'),
      ]);
      final result = GetOverdueTasks(repo)(now: now);
      expect(result.map((t) => t.id), ['overdue']);
    });
  });

  group('SaveFocusSession', () {
    test('persists the session', () async {
      final repo = FakeFocusSessionRepository();
      await SaveFocusSession(repo)(
        FocusSession(
          id: 's1',
          startedAt: DateTime(2024, 1, 1),
          plannedDuration: const Duration(minutes: 25),
          completedAt: DateTime(2024, 1, 1, 0, 25),
        ),
      );
      expect(repo.getById('s1'), isNotNull);
      expect(repo.getById('s1')!.isCompleted, isTrue);
    });
  });
}
