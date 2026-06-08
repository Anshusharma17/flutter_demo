import 'package:pulsetrack/core/services/biometric_authenticator.dart';
import 'package:pulsetrack/core/services/storage_service.dart';
import 'package:pulsetrack/data/models/focus_session.dart';
import 'package:pulsetrack/data/models/habit.dart';
import 'package:pulsetrack/data/models/task.dart';
import 'package:pulsetrack/data/repositories/focus_session_repository.dart';
import 'package:pulsetrack/data/repositories/habit_repository.dart';
import 'package:pulsetrack/data/repositories/task_repository.dart';

/// In-memory [StorageService] that overrides only the settings accessors used by
/// the controllers, so no Hive box is ever opened in tests.
class FakeStorageService extends StorageService {
  final Map<String, dynamic> data = {};

  @override
  String? get pinHash => data['pinHash'] as String?;
  @override
  set pinHash(String? value) => data['pinHash'] = value;

  @override
  String? get pendingDeepLink => data['pdl'] as String?;
  @override
  set pendingDeepLink(String? value) => data['pdl'] = value;

  @override
  String? get themeModeName => data['theme'] as String?;
  @override
  set themeModeName(String? value) => data['theme'] = value;

  @override
  DateTime? get lastSync => data['lastSync'] as DateTime?;
  @override
  set lastSync(DateTime? value) => data['lastSync'] = value;

  @override
  int get overdueCount => (data['overdue'] as int?) ?? 0;
  @override
  set overdueCount(int value) => data['overdue'] = value;
}

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository([Iterable<Task>? initial]) {
    if (initial != null) {
      for (final t in initial) {
        store[t.id] = t;
      }
    }
  }

  final Map<String, Task> store = {};

  @override
  List<Task> getAll() => store.values.toList(growable: false);

  @override
  Task? getById(String id) => store[id];

  @override
  Future<void> upsert(Task task) async => store[task.id] = task;

  @override
  Future<void> upsertAll(Iterable<Task> tasks) async {
    for (final t in tasks) {
      store[t.id] = t;
    }
  }

  @override
  Future<void> delete(String id) async => store.remove(id);
}

class FakeHabitRepository implements HabitRepository {
  FakeHabitRepository([Iterable<Habit>? initial]) {
    if (initial != null) {
      for (final h in initial) {
        store[h.id] = h;
      }
    }
  }

  final Map<String, Habit> store = {};

  @override
  List<Habit> getAll() => store.values.toList(growable: false);

  @override
  Habit? getById(String id) => store[id];

  @override
  Future<void> upsert(Habit habit) async => store[habit.id] = habit;

  @override
  Future<void> upsertAll(Iterable<Habit> habits) async {
    for (final h in habits) {
      store[h.id] = h;
    }
  }
}

class FakeFocusSessionRepository implements FocusSessionRepository {
  final Map<String, FocusSession> store = {};

  @override
  List<FocusSession> getAll() => store.values.toList(growable: false);

  @override
  FocusSession? getById(String id) => store[id];

  @override
  Future<void> upsert(FocusSession session) async => store[session.id] = session;
}

class FakeBiometricAuthenticator implements BiometricAuthenticator {
  FakeBiometricAuthenticator({this.available = true, this.willSucceed = true});

  bool available;
  bool willSucceed;
  int authenticateCalls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({required String reason}) async {
    authenticateCalls++;
    return willSucceed;
  }
}
