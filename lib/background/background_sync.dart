import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/services/storage_service.dart';
import '../data/models/hive_type_ids.dart';
import '../data/models/task.dart';

/// Channel used to hand the background sync result back to the native worker so
/// it can mark the BGTask / WorkManager job finished.
const MethodChannel _backgroundChannel = MethodChannel('com.pulsetrack/background');

/// Headless Dart entrypoint for the background sync (Task 4).
///
/// This is run in a SEPARATE FlutterEngine/isolate spun up by the native side
/// (iOS `BackgroundTaskHandler.swift` BGAppRefreshTask handler / Android
/// `SyncWorker.kt` CoroutineWorker). It must therefore bootstrap its own
/// bindings and Hive — it shares nothing with the UI isolate.
///
/// `@pragma('vm:entry-point')` keeps it from being tree-shaken; the native code
/// looks it up by this exact function name.
@pragma('vm:entry-point')
Future<void> pulseTrackBackgroundSync() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();
    StorageService.registerAdapters();

    final taskBox = await Hive.openBox<Task>(HiveBoxes.tasks);
    final settingsBox = await Hive.openBox<dynamic>(HiveBoxes.settings);

    final now = DateTime.now();
    final overdue =
        taskBox.values.where((task) => task.isOverdueAt(now)).length;

    // Write results back to Hive — the UI isolate re-reads these on resume.
    await settingsBox.put(SettingsKeys.overdueCount, overdue);
    await settingsBox.put(
      SettingsKeys.lastSyncEpochMs,
      now.millisecondsSinceEpoch,
    );

    await taskBox.close();
    await settingsBox.close();

    // Tell the native worker we're done so it can report success.
    await _backgroundChannel.invokeMethod<void>('onSyncComplete', {
      'overdue': overdue,
    });
  } catch (error) {
    await _backgroundChannel.invokeMethod<void>('onSyncError', {
      'message': error.toString(),
    });
  }
}
