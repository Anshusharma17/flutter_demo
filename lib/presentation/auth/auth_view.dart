import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'auth_controller.dart';
import 'widgets/pin_dots.dart';
import 'widgets/pin_pad.dart';

/// Lock screen (Task 1). Auto-prompts biometrics on entry (handled in the
/// controller's `onInit`); falls back to the custom PIN pad on failure or when
/// biometrics are unavailable.
class AuthView extends GetView<AuthController> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 24),
                Icon(Icons.shield_outlined,
                    size: 56, color: theme.colorScheme.primary),
                const SizedBox(height: 20),
                Obx(
                  () => Text(
                    controller.isCreatingPin
                        ? 'Create a 4-digit PIN'
                        : 'Enter your PIN',
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'PulseTrack is locked',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 36),
                Obx(
                  () => PinDots(
                    length: AuthController.pinLength,
                    filled: controller.pinEntry.value.length,
                    errorTick: controller.errorTick.value,
                  ),
                ),
                const SizedBox(height: 28),
                Obx(
                  () => controller.biometricAvailable.value
                      ? TextButton.icon(
                          onPressed: controller.authenticateWithBiometrics,
                          icon: const Icon(Icons.fingerprint),
                          label: const Text('Use Face ID / Fingerprint'),
                        )
                      : const SizedBox(height: 36),
                ),
                const SizedBox(height: 12),
                PinPad(
                  onDigit: controller.pushDigit,
                  onBackspace: controller.backspace,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
