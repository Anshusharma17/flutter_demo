import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pulsetrack/core/errors/auth_failure.dart';
import 'package:pulsetrack/core/services/auth_service.dart';
import 'package:pulsetrack/core/utils/pin_hasher.dart';
import 'package:pulsetrack/presentation/auth/auth_controller.dart';

import 'test_helpers.dart';

void main() {
  // Skips snackbars + navigation that need a live overlay/navigator.
  setUp(() => Get.testMode = true);

  AuthController build({
    bool biometricAvailable = true,
    bool biometricSucceeds = true,
    String? existingPin,
    FakeStorageService? storage,
    AuthService? authService,
  }) {
    final store = storage ?? FakeStorageService();
    if (existingPin != null) store.pinHash = PinHasher.hash(existingPin);
    return AuthController(
      biometrics: FakeBiometricAuthenticator(
        available: biometricAvailable,
        willSucceed: biometricSucceeds,
      ),
      authService: authService ?? AuthService(),
      storage: store,
    );
  }

  group('biometrics', () {
    test('unavailable -> BiometricNotAvailable, stays locked', () async {
      final c = build(biometricAvailable: false);
      await c.authenticateWithBiometrics();
      expect(c.failure.value, isA<BiometricNotAvailable>());
      expect(c.isAuthenticated, isFalse);
    });

    test('available but rejected -> BiometricFailed', () async {
      final c = build(biometricSucceeds: false);
      await c.authenticateWithBiometrics();
      expect(c.failure.value, isA<BiometricFailed>());
      expect(c.isAuthenticated, isFalse);
    });

    test('success -> authenticated + AuthService unlocked', () async {
      final auth = AuthService();
      final c = build(authService: auth);
      await c.authenticateWithBiometrics();
      expect(c.isAuthenticated, isTrue);
      expect(auth.isUnlocked, isTrue);
      expect(c.failure.value, isNull);
    });
  });

  group('PIN', () {
    test('first run creates PIN and authenticates', () async {
      final store = FakeStorageService();
      final c = build(storage: store);
      expect(c.isCreatingPin, isTrue);
      await c.setupPin('1234');
      expect(store.pinHash, isNotNull);
      expect(c.isAuthenticated, isTrue);
    });

    test('correct PIN authenticates', () async {
      final c = build(existingPin: '4321');
      final ok = await c.verifyPin('4321');
      expect(ok, isTrue);
      expect(c.isAuthenticated, isTrue);
    });

    test('wrong PIN -> PinIncorrect, clears entry, bumps errorTick', () async {
      final c = build(existingPin: '4321');
      final tickBefore = c.errorTick.value;
      final ok = await c.verifyPin('0000');
      expect(ok, isFalse);
      expect(c.failure.value, isA<PinIncorrect>());
      expect(c.pinEntry.value, isEmpty);
      expect(c.errorTick.value, tickBefore + 1);
    });

    test('verify with no stored PIN -> PinNotConfigured', () async {
      final c = build();
      final ok = await c.verifyPin('1111');
      expect(ok, isFalse);
      expect(c.failure.value, isA<PinNotConfigured>());
    });
  });

  group('PIN pad input', () {
    test('pushDigit appends up to length then auto-submits', () async {
      final c = build(existingPin: '1234');
      c.pushDigit('1');
      c.pushDigit('2');
      c.pushDigit('3');
      expect(c.pinEntry.value, '123');
      c.pushDigit('4'); // completes -> verifies -> success clears entry
      await Future<void>.delayed(Duration.zero);
      expect(c.isAuthenticated, isTrue);
    });

    test('backspace removes last digit', () {
      final c = build(existingPin: '1234');
      c.pushDigit('9');
      c.pushDigit('8');
      c.backspace();
      expect(c.pinEntry.value, '9');
    });

    test('does not exceed pinLength', () {
      final c = build(); // creating mode, no auto verify failure
      for (var i = 0; i < 10; i++) {
        c.pushDigit('1');
      }
      // 4 digits triggers setupPin -> success clears to empty.
      expect(c.pinEntry.value.length, lessThanOrEqualTo(AuthController.pinLength));
    });
  });
}
