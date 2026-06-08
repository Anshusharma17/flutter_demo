import 'package:get/get.dart';

import '../../core/errors/auth_failure.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/biometric_authenticator.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/pin_hasher.dart';

/// High-level state of the auth screen.
enum AuthStatus { locked, authenticating, authenticated }

/// Drives biometric + PIN authentication (Task 1).
///
/// NOTE (brief §3): this controller imports NO Flutter widget types — only
/// `get`, services and pure-Dart models. Snackbars are raised via `Get.snackbar`
/// (guarded by `Get.testMode` so unit tests don't need a live overlay). The
/// persisted unlocked flag is delegated to [AuthService] so the route guard can
/// read it app-wide.
class AuthController extends GetxController {
  AuthController({
    required BiometricAuthenticator biometrics,
    required AuthService authService,
    required StorageService storage,
    HapticService? haptics,
  })  : _biometrics = biometrics,
        _authService = authService,
        _storage = storage,
        _haptics = haptics;

  final BiometricAuthenticator _biometrics;
  final AuthService _authService;
  final StorageService _storage;
  final HapticService? _haptics;

  static const int pinLength = 4;

  final Rx<AuthStatus> status = AuthStatus.locked.obs;
  final Rxn<AuthFailure> failure = Rxn<AuthFailure>();
  final RxBool biometricAvailable = false.obs;

  /// Digits typed so far on the PIN pad. The view renders one dot per char.
  final RxString pinEntry = ''.obs;

  /// Incremented on a wrong PIN so the dots widget can fire its shake
  /// animation. A bare counter is the simplest reactive "event" trigger in
  /// GetX (an Rx fires on value change, so we just bump it).
  final RxInt errorTick = 0.obs;

  bool get isAuthenticated => status.value == AuthStatus.authenticated;
  bool get hasPin => _storage.pinHash != null;

  /// True on first launch — the PIN pad is in "create" mode rather than
  /// "verify" mode.
  bool get isCreatingPin => !hasPin;

  @override
  void onInit() {
    super.onInit();
    refreshBiometricAvailability();
    // Auto-prompt biometrics on entry; if unavailable the PIN pad shows.
    authenticateWithBiometrics();
  }

  Future<void> refreshBiometricAvailability() async {
    biometricAvailable.value = await _biometrics.isAvailable();
  }

  /// Attempts biometric unlock. On any failure a typed [AuthFailure] is
  /// published and the user is left on the PIN fallback.
  Future<void> authenticateWithBiometrics() async {
    failure.value = null;
    if (!await _biometrics.isAvailable()) {
      _fail(const BiometricNotAvailable());
      return;
    }
    status.value = AuthStatus.authenticating;
    final ok = await _biometrics.authenticate(reason: 'Unlock PulseTrack');
    if (ok) {
      _succeed();
    } else {
      _fail(const BiometricFailed());
    }
  }

  // --- PIN pad input -----------------------------------------------------

  void pushDigit(String digit) {
    if (pinEntry.value.length >= pinLength) return;
    _haptics?.light();
    pinEntry.value = pinEntry.value + digit;
    if (pinEntry.value.length == pinLength) {
      _onPinComplete();
    }
  }

  void backspace() {
    if (pinEntry.value.isEmpty) return;
    pinEntry.value =
        pinEntry.value.substring(0, pinEntry.value.length - 1);
  }

  void _onPinComplete() {
    final entered = pinEntry.value;
    if (isCreatingPin) {
      setupPin(entered);
    } else {
      verifyPin(entered);
    }
  }

  /// Verifies [pin] against the stored hash. Returns true on success.
  Future<bool> verifyPin(String pin) async {
    final stored = _storage.pinHash;
    if (stored == null) {
      _fail(const PinNotConfigured());
      return false;
    }
    if (PinHasher.matches(pin, stored)) {
      _succeed();
      return true;
    }
    _haptics?.error();
    pinEntry.value = '';
    errorTick.value++;
    _fail(const PinIncorrect());
    return false;
  }

  /// First-launch PIN creation.
  Future<void> setupPin(String pin) async {
    _storage.pinHash = PinHasher.hash(pin);
    _succeed();
  }

  void lock() {
    _authService.lock();
    status.value = AuthStatus.locked;
    pinEntry.value = '';
    failure.value = null;
  }

  void _succeed() {
    failure.value = null;
    pinEntry.value = '';
    status.value = AuthStatus.authenticated;
    _authService.unlock();
    _haptics?.success();
    _resumeNavigation();
  }

  /// Restore a deep link captured while locked (Task 5), else go home.
  /// Skipped under unit tests (no navigator/overlay).
  void _resumeNavigation() {
    if (Get.testMode) return;
    final pending = _storage.pendingDeepLink;
    if (pending != null && pending.isNotEmpty) {
      _storage.pendingDeepLink = null;
      Get.offNamed(pending);
    } else {
      Get.offAllNamed(AppRoutes.dashboard);
    }
  }

  void _fail(AuthFailure f) {
    status.value = AuthStatus.locked;
    failure.value = f;
    _notify(f);
  }

  /// Surfaces an error via `Get.snackbar` (brief §3). Skipped under unit tests
  /// because snackbars require a live overlay.
  void _notify(AuthFailure f) {
    if (Get.testMode) return;
    Get.snackbar('Authentication', f.message);
  }
}
