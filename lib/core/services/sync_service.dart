import 'package:get/get.dart';

import '../../domain/use_cases/get_overdue_tasks.dart';
import 'storage_service.dart';

/// Outcome of a sync run.
class SyncResult {
  const SyncResult({required this.overdueCount, required this.syncedAt});
  final int overdueCount;
  final DateTime syncedAt;
}

/// Dart-side background-sync logic (Task 4), as a long-lived [GetxService].
///
/// Invoked both from the foreground ("Sync now") and — via the headless
/// FlutterEngine entrypoint in `background/background_sync.dart` — from the
/// native BGTaskScheduler / WorkManager jobs. It computes the overdue-habit
/// count and writes the result back to Hive; [SyncController] then reflects it.
class SyncService extends GetxService {
  SyncService({
    required GetOverdueTasks getOverdueTasks,
    required StorageService storage,
  })  : _getOverdueTasks = getOverdueTasks,
        _storage = storage;

  final GetOverdueTasks _getOverdueTasks;
  final StorageService _storage;

  Future<SyncResult> runSync({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final overdue = _getOverdueTasks(now: at);
    _storage.overdueCount = overdue.length;
    _storage.lastSync = at;
    return SyncResult(overdueCount: overdue.length, syncedAt: at);
  }
}
