import '../../data/models/focus_session.dart';
import '../../data/repositories/focus_session_repository.dart';

/// Persists a completed Pomodoro session (Task 6).
class SaveFocusSession {
  const SaveFocusSession(this._repository);

  final FocusSessionRepository _repository;

  Future<void> call(FocusSession session) => _repository.upsert(session);
}
