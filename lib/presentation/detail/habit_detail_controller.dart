import 'package:get/get.dart';

import '../../data/models/habit.dart';
import '../../data/repositories/habit_repository.dart';

/// Backs the `/habit/:id` deep-link target screen (Task 5).
class HabitDetailController extends GetxController {
  HabitDetailController({
    required HabitRepository repository,
    required this.habitId,
  }) : _repository = repository;

  final HabitRepository _repository;
  final String habitId;

  final Rxn<Habit> habit = Rxn<Habit>();

  @override
  void onInit() {
    super.onInit();
    habit.value = _repository.getById(habitId);
  }
}
