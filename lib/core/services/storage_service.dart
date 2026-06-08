import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/models/focus_session.dart';
import '../../data/models/habit.dart';
import '../../data/models/habit_category.dart';
import '../../data/models/hive_type_ids.dart';
import '../../data/models/task.dart';

/// Long-lived persistence service (Task 3 / brief §3: "Use GetxService ... for
/// long-lived services: StorageService").
///
/// Owns Hive initialisation, adapter registration and box handles. Repositories
/// depend on this service rather than touching Hive directly, which keeps the
/// data layer testable (a repository can be swapped for a fake in tests without
/// opening a real box).
class StorageService extends GetxService {
  late final Box<Task> taskBox;
  late final Box<Habit> habitBox;
  late final Box<FocusSession> sessionBox;
  late final Box<dynamic> settingsBox;

  /// Opens every box. Call once via `Get.putAsync` before `runApp`.
  ///
  /// Returns `this` so it composes cleanly with `Get.putAsync(() =>
  /// StorageService().init())`.
  Future<StorageService> init() async {
    await Hive.initFlutter();
    registerAdapters();
    taskBox = await Hive.openBox<Task>(HiveBoxes.tasks);
    habitBox = await Hive.openBox<Habit>(HiveBoxes.habits);
    sessionBox = await Hive.openBox<FocusSession>(HiveBoxes.sessions);
    settingsBox = await Hive.openBox<dynamic>(HiveBoxes.settings);
    return this;
  }

  /// Registers every adapter exactly once. Safe to call from both the main
  /// isolate and the headless background isolate (Task 4), where the registry
  /// is separate and must be re-populated.
  static void registerAdapters() {
    if (!Hive.isAdapterRegistered(HiveTypeIds.habitCategory)) {
      Hive.registerAdapter(HabitCategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.task)) {
      Hive.registerAdapter(TaskAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.habit)) {
      Hive.registerAdapter(HabitAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.focusSession)) {
      Hive.registerAdapter(FocusSessionAdapter());
    }
  }

  // --- settings helpers --------------------------------------------------

  String? get pinHash => settingsBox.get(SettingsKeys.pinHash) as String?;
  set pinHash(String? value) => settingsBox.put(SettingsKeys.pinHash, value);

  String? get themeModeName =>
      settingsBox.get(SettingsKeys.themeMode) as String?;
  set themeModeName(String? value) =>
      settingsBox.put(SettingsKeys.themeMode, value);

  DateTime? get lastSync {
    final ms = settingsBox.get(SettingsKeys.lastSyncEpochMs) as int?;
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  set lastSync(DateTime? value) => settingsBox.put(
        SettingsKeys.lastSyncEpochMs,
        value?.millisecondsSinceEpoch,
      );

  int get overdueCount =>
      settingsBox.get(SettingsKeys.overdueCount, defaultValue: 0) as int;
  set overdueCount(int value) =>
      settingsBox.put(SettingsKeys.overdueCount, value);

  String? get pendingDeepLink =>
      settingsBox.get(SettingsKeys.pendingDeepLink) as String?;
  set pendingDeepLink(String? value) =>
      settingsBox.put(SettingsKeys.pendingDeepLink, value);
}
