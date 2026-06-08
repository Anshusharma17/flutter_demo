import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../data/repositories/focus_session_repository.dart';
import 'focus_session_controller.dart';

class FocusSessionBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.find<StorageService>();
    Get.lazyPut<FocusSessionController>(
      () => FocusSessionController(
        repository: HiveFocusSessionRepository(storage.sessionBox),
        sessionId: Get.parameters['id'] ?? '',
      ),
    );
  }
}
