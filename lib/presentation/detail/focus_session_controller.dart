import 'package:get/get.dart';

import '../../data/models/focus_session.dart';
import '../../data/repositories/focus_session_repository.dart';

/// Backs the `/focus/:id` deep-link target screen (Task 5).
class FocusSessionController extends GetxController {
  FocusSessionController({
    required FocusSessionRepository repository,
    required this.sessionId,
  }) : _repository = repository;

  final FocusSessionRepository _repository;
  final String sessionId;

  final Rxn<FocusSession> session = Rxn<FocusSession>();

  @override
  void onInit() {
    super.onInit();
    session.value = _repository.getById(sessionId);
  }
}
