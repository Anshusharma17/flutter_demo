/// Central registry of Hive `typeId`s.
///
/// Keeping every adapter id in one place prevents accidental collisions, which
/// Hive silently tolerates at write-time but corrupts on read.
abstract final class HiveTypeIds {
  static const int habitCategory = 0;
  static const int task = 1;
  static const int habit = 2;
  static const int focusSession = 3;
}

/// Names of the Hive boxes opened by [StorageService].
abstract final class HiveBoxes {
  static const String tasks = 'tasks';
  static const String habits = 'habits';
  static const String sessions = 'focus_sessions';

  /// Small key/value box for app settings (PIN hash, theme, last sync, ...).
  static const String settings = 'settings';
}

/// Keys used inside the [HiveBoxes.settings] box.
abstract final class SettingsKeys {
  static const String pinHash = 'pin_hash';
  static const String themeMode = 'theme_mode';
  static const String lastSyncEpochMs = 'last_sync_epoch_ms';
  static const String overdueCount = 'overdue_count';
  static const String pendingDeepLink = 'pending_deep_link';
}
