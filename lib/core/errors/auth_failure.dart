/// Typed authentication error states (Task 1).
///
/// Modelled as a Dart 3 `sealed` hierarchy so that `switch` statements over an
/// [AuthFailure] are exhaustively checked by the analyzer — every consumer is
/// forced to handle each case, which is the whole point of "typed error
/// states" in the brief.
sealed class AuthFailure {
  const AuthFailure(this.message);
  final String message;
}

/// Hardware has no enrolled biometrics, or the platform reports biometrics as
/// unsupported. The UI falls back to the PIN pad.
class BiometricNotAvailable extends AuthFailure {
  const BiometricNotAvailable([
    super.message = 'Biometric authentication is not available on this device.',
  ]);
}

/// Biometrics are available but the scan was rejected / cancelled.
class BiometricFailed extends AuthFailure {
  const BiometricFailed([
    super.message = 'Biometric authentication failed. Try again or use your PIN.',
  ]);
}

/// The user entered an incorrect 4-digit PIN.
class PinIncorrect extends AuthFailure {
  const PinIncorrect([super.message = 'Incorrect PIN. Please try again.']);
}

/// No PIN has been set up yet (first launch) — the UI should route to PIN
/// creation rather than verification.
class PinNotConfigured extends AuthFailure {
  const PinNotConfigured([super.message = 'No PIN has been set up yet.']);
}
