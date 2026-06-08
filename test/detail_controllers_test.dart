import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/data/models/focus_session.dart';
import 'package:pulsetrack/data/models/habit.dart';
import 'package:pulsetrack/data/models/habit_category.dart';
import 'package:pulsetrack/presentation/detail/focus_session_controller.dart';
import 'package:pulsetrack/presentation/detail/habit_detail_controller.dart';

import 'test_helpers.dart';

void main() {
  group('HabitDetailController', () {
    test('loads habit by id on init', () {
      const habit = Habit(
        id: 'h1',
        title: 'Move',
        category: HabitCategory.move,
        goal: 10,
        progress: 3,
      );
      final c = HabitDetailController(
        repository: FakeHabitRepository([habit]),
        habitId: 'h1',
      )..onInit();
      expect(c.habit.value, isNotNull);
      expect(c.habit.value!.title, 'Move');
    });

    test('missing id yields null habit', () {
      final c = HabitDetailController(
        repository: FakeHabitRepository(),
        habitId: 'nope',
      )..onInit();
      expect(c.habit.value, isNull);
    });
  });

  group('FocusSessionController', () {
    test('loads session by id on init', () {
      final repo = FakeFocusSessionRepository();
      repo.store['s1'] = FocusSession(
        id: 's1',
        startedAt: DateTime(2024, 1, 1),
        plannedDuration: const Duration(minutes: 25),
        completedAt: DateTime(2024, 1, 1, 0, 25),
      );
      final c = FocusSessionController(repository: repo, sessionId: 's1')
        ..onInit();
      expect(c.session.value, isNotNull);
      expect(c.session.value!.isCompleted, isTrue);
    });

    test('missing id yields null session', () {
      final c = FocusSessionController(
        repository: FakeFocusSessionRepository(),
        sessionId: 'x',
      )..onInit();
      expect(c.session.value, isNull);
    });
  });
}
