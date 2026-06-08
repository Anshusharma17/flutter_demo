import 'package:get/get.dart';

/// Long-lived holder of the "is the app currently unlocked" flag (Task 1 / §3).
///
/// Why a [GetxService] and not just state on AuthController:
///   * The route guard ([AuthMiddleware]) runs on EVERY navigation, including
///     before a screen's own binding executes. It therefore needs an
///     always-present dependency to read. A permanent service is the natural
///     home; AuthController is created per auth-screen visit.
///   * Keeps the "session" concern (unlocked/locked) separate from the auth
///     *flow* concern (biometrics, PIN entry, typed errors) that lives in
///     AuthController.
class AuthService extends GetxService {
  final RxBool _isUnlocked = false.obs;

  bool get isUnlocked => _isUnlocked.value;

  /// Reactive accessor so widgets/middleware can listen if needed.
  RxBool get unlocked => _isUnlocked;

  void unlock() => _isUnlocked.value = true;

  void lock() => _isUnlocked.value = false;
}
