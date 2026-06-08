import 'package:get/get.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/biometric_authenticator.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';
import 'auth_controller.dart';

/// Per-screen binding for the auth route (brief §3: every screen has its own
/// Binding; no `Get.put` in widget files).
///
/// Wires the concrete `local_auth` adapter into the controller while pulling the
/// long-lived services from the global container created by `InitialBinding`.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(
        biometrics: LocalAuthBiometricAuthenticator(),
        authService: Get.find<AuthService>(),
        storage: Get.find<StorageService>(),
        haptics: Get.find<HapticService>(),
      ),
    );
  }
}
