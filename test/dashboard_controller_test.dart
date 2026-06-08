import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/data/models/habit.dart';
import 'package:pulsetrack/data/models/habit_category.dart';
import 'package:pulsetrack/domain/use_cases/save_focus_session.dart';
import 'package:pulsetrack/presentation/dashboard/dashboard_controller.dart';

import 'test_helpers.dart';

void main() {
  DashboardController build(FakeHabitRepository habits) => DashboardController(
        habitRepository: habits,
        saveFocusSession: SaveFocusSession(FakeFocusSessionRepository()),
      );

  test('loadHabits populates list and clears loading', () async {
    final repo = FakeHabitRepository([
      const Habit(
          id: 'h',
          title: 'Move',
          category: HabitCategory.move,
          goal: 10,
          progress: 5),
    ]);
    final c = build(repo);
    await c.loadHabits();
    expect(c.isLoading, isFalse);
    expect(c.habits.length, 1);
  });

  test('incrementHabit bumps progress and persists', () async {
    final habit = const Habit(
        id: 'h',
        title: 'Move',
        category: HabitCategory.move,
        goal: 10,
        progress: 5);
    final repo = FakeHabitRepository([habit]);
    final c = build(repo);
    await c.loadHabits();
    await c.incrementHabit(habit);
    expect(repo.getById('h')!.progress, 6);
    expect(c.habitById('h')!.progress, 6);
  });

  test('habit completion fraction clamps at 1', () {
    const habit = Habit(
        id: 'h',
        title: 'x',
        category: HabitCategory.focus,
        goal: 4,
        progress: 8);
    expect(habit.completion, 1.0);
  });

  group('pomodoro', () {
    test('initial state is 25:00 and 0 progress', () {
      final c = build(FakeHabitRepository());
      expect(c.formattedRemaining, '25:00');
      expect(c.focusProgress, 0);
      expect(c.isRunning.value, isFalse);
    });

    test('reset restores full duration', () {
      final c = build(FakeHabitRepository());
      c.remainingSeconds.value = 100;
      c.resetFocus();
      expect(c.remainingSeconds.value, DashboardController.defaultFocus.inSeconds);
      expect(c.isRunning.value, isFalse);
    });

    test('formattedRemaining pads correctly', () {
      final c = build(FakeHabitRepository());
      c.remainingSeconds.value = 65;
      expect(c.formattedRemaining, '01:05');
    });
  });
}
