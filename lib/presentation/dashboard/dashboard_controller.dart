import 'dart:async';

import 'package:get/get.dart';

import '../../core/services/haptic_service.dart';
import '../../data/models/focus_session.dart';
import '../../data/models/habit.dart';
import '../../data/repositories/habit_repository.dart';
import '../../domain/use_cases/save_focus_session.dart';

/// Backs the home dashboard (Task 6): the three activity rings + the Pomodoro
/// focus timer. No Flutter widget imports.
class DashboardController extends GetxController {
  DashboardController({
    required HabitRepository habitRepository,
    required SaveFocusSession saveFocusSession,
    HapticService? haptics,
  })  : _habitRepository = habitRepository,
        _saveFocusSession = saveFocusSession,
        _haptics = haptics;

  final HabitRepository _habitRepository;
  final SaveFocusSession _saveFocusSession;
  final HapticService? _haptics;

  static const Duration defaultFocus = Duration(minutes: 25);

  /// Habits are stored as a plain list and surfaced via GetBuilder rather than
  /// Obx (see DashboardView). They change coarsely (load / increment), so a
  /// targeted `update(['rings'])` is cheaper than per-element Rx observation.
  final List<Habit> habits = <Habit>[];
  bool isLoading = true;

  // --- Pomodoro (per-second updates -> Rx + Obx) -------------------------
  final RxInt remainingSeconds = defaultFocus.inSeconds.obs;
  final RxBool isRunning = false.obs;
  Timer? _timer;

  double get focusProgress =>
      1 - (remainingSeconds.value / defaultFocus.inSeconds);

  String get formattedRemaining {
    final m = (remainingSeconds.value ~/ 60).toString().padLeft(2, '0');
    final s = (remainingSeconds.value % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void onInit() {
    super.onInit();
    loadHabits();
  }

  Future<void> loadHabits() async {
    isLoading = true;
    update(['rings']);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    habits
      ..clear()
      ..addAll(_habitRepository.getAll());
    isLoading = false;
    update(['rings']);
  }

  Future<void> incrementHabit(Habit habit) async {
    final updated = habit.copyWith(progress: habit.progress + 1);
    await _habitRepository.upsert(updated);
    final i = habits.indexWhere((h) => h.id == habit.id);
    if (i != -1) habits[i] = updated;
    _haptics?.light();
    update(['rings']);
  }

  Habit? habitById(String id) {
    for (final h in habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  // --- Pomodoro controls -------------------------------------------------

  void startFocus() {
    if (isRunning.value) return;
    isRunning.value = true;
    _haptics?.light();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pauseFocus() {
    isRunning.value = false;
    _timer?.cancel();
  }

  void resetFocus() {
    pauseFocus();
    remainingSeconds.value = defaultFocus.inSeconds;
  }

  void _tick() {
    if (remainingSeconds.value > 1) {
      remainingSeconds.value -= 1;
      return;
    }
    remainingSeconds.value = 0;
    _completeFocus();
  }

  void _completeFocus() {
    pauseFocus();
    _haptics?.success();
    final now = DateTime.now();
    _saveFocusSession(
      FocusSession(
        id: 'focus_${now.microsecondsSinceEpoch}',
        startedAt: now.subtract(defaultFocus),
        plannedDuration: defaultFocus,
        completedAt: now,
      ),
    );
    remainingSeconds.value = defaultFocus.inSeconds;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
