import 'package:hive/hive.dart';

import '../models/focus_session.dart';

abstract interface class FocusSessionRepository {
  List<FocusSession> getAll();
  FocusSession? getById(String id);
  Future<void> upsert(FocusSession session);
}

class HiveFocusSessionRepository implements FocusSessionRepository {
  HiveFocusSessionRepository(this._box);

  final Box<FocusSession> _box;

  @override
  List<FocusSession> getAll() => _box.values.toList(growable: false);

  @override
  FocusSession? getById(String id) => _box.get(id);

  @override
  Future<void> upsert(FocusSession session) => _box.put(session.id, session);
}
