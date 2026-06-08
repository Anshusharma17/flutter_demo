import 'package:flutter/services.dart' show PlatformException;
import 'package:local_auth/local_auth.dart';

/// Thin abstraction over `local_auth` (Task 1).
///
/// AuthController depends on this interface, not on [LocalAuthentication]
/// directly, so unit tests inject a fake that returns scripted results — there
/// is no way to script Face ID from a Dart test otherwise.
abstract interface class BiometricAuthenticator {
  /// True only when the device both supports biometrics AND has at least one
  /// enrolled (fingerprint / face).
  Future<bool> isAvailable();

  /// Prompts the OS biometric sheet. Returns true on success.
  Future<bool> authenticate({required String reason});
}

class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  LocalAuthBiometricAuthenticator([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  // ---------------------------------------------------------------------------
  // SIMULATOR vs PHYSICAL DEVICE (brief Task 1 note):
  //
  // On the iOS Simulator `canCheckBiometrics` / `isDeviceSupported()` can
  // return true, but the OS will throw `notEnrolled` / `notAvailable` unless
  // Face ID is enrolled via  Simulator ▸ Features ▸ Face ID ▸ Enrolled, and a
  // matching/non-matching face must be sent manually from that same menu.
  // There is no real Secure Enclave on the Simulator, so a "successful" scan is
  // simulated, not authenticated. ==> Always test biometrics on a PHYSICAL
  // device; the Simulator is only useful for exercising the PIN fallback path.
  // ---------------------------------------------------------------------------

  @override
  Future<bool> isAvailable() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return false;
      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
    } on PlatformException {
      // notAvailable / notEnrolled / lockedOut etc. — treat as a failed scan;
      // the controller will translate this into a typed AuthFailure.
      return false;
    }
  }
}
