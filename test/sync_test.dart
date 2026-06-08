import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/core/services/sync_service.dart';
import 'package:pulsetrack/data/models/habit_category.dart';
import 'package:pulsetrack/data/models/task.dart';
import 'package:pulsetrack/domain/use_cases/get_overdue_tasks.dart';
import 'package:pulsetrack/presentation/sync/sync_controller.dart';

import 'test_helpers.dart';

Task _due(String id, DateTime due) => Task(
      id: id,
      title: id,
      category: HabitCategory.move,
      order: 0,
      createdAt: DateTime(2024, 1, 1),
      dueAt: due,
    );

void main() {
  group('SyncService', () {
    test('runSync writes overdue count + last sync to storage', () async {
      final now = DateTime(2024, 6, 1, 12);
      final repo = FakeTaskRepository([
        _due('a', now.subtract(const Duration(hours: 1))),
        _due('b', now.subtract(const Duration(hours: 5))),
        _due('c', now.add(const Duration(hours: 1))),
      ]);
      final storage = FakeStorageService();
      final service = SyncService(
        getOverdueTasks: GetOverdueTasks(repo),
        storage: storage,
      );

      final result = await service.runSync(now: now);
      expect(result.overdueCount, 2);
      expect(storage.overdueCount, 2);
      expect(storage.lastSync, now);
    });
  });

  group('SyncController', () {
    test('syncNow toggles flag and publishes result', () async {
      final now = DateTime(2024, 6, 1, 12);
      final repo = FakeTaskRepository([
        _due('a', now.subtract(const Duration(hours: 1))),
      ]);
      final storage = FakeStorageService();
      final controller = SyncController(
        syncService: SyncService(
          getOverdueTasks: GetOverdueTasks(repo),
          storage: storage,
        ),
        storage: storage,
      );

      final future = controller.syncNow();
      expect(controller.isSyncing.value, isTrue);
      await future;
      expect(controller.isSyncing.value, isFalse);
      expect(controller.overdueCount.value, 1);
      expect(controller.lastSync.value, isNotNull);
    });

    test('refreshFromStorage reflects values written by background isolate',
        () {
      final storage = FakeStorageService()
        ..overdueCount = 4
        ..lastSync = DateTime(2024, 5, 5);
      final controller = SyncController(
        syncService: SyncService(
          getOverdueTasks: GetOverdueTasks(FakeTaskRepository()),
          storage: storage,
        ),
        storage: storage,
      );
      controller.refreshFromStorage();
      expect(controller.overdueCount.value, 4);
      expect(controller.lastSync.value, DateTime(2024, 5, 5));
    });
  });
}
