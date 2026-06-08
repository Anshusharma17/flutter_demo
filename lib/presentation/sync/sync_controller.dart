import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../core/services/sync_service.dart';

/// Exposes background-sync state to the UI (Task 4).
///
/// The actual sync may run in a separate background isolate (native
/// BGTaskScheduler / WorkManager -> headless FlutterEngine), which cannot touch
/// this isolate's Rx vars. So the contract is: background work writes to Hive;
/// this controller re-reads Hive (on resume, via [refreshFromStorage]) and
/// publishes it reactively.
class SyncController extends GetxController {
  SyncController({
    required SyncService syncService,
    required StorageService storage,
  })  : _syncService = syncService,
        _storage = storage;

  final SyncService _syncService;
  final StorageService _storage;

  final RxBool isSyncing = false.obs;
  final Rxn<DateTime> lastSync = Rxn<DateTime>();
  final RxInt overdueCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    refreshFromStorage();
  }

  /// Pulls the latest persisted sync result (written by either isolate).
  void refreshFromStorage() {
    lastSync.value = _storage.lastSync;
    overdueCount.value = _storage.overdueCount;
  }

  /// Foreground "Sync now".
  Future<void> syncNow() async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      final result = await _syncService.runSync();
      overdueCount.value = result.overdueCount;
      lastSync.value = result.syncedAt;
    } finally {
      isSyncing.value = false;
    }
  }
}
