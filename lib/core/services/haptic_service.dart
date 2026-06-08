import 'package:flutter/services.dart'
    show MethodChannel, PlatformException, MissingPluginException;
import 'package:get/get.dart';

/// The three haptic patterns the brief (Task 2) requires, each backed by a
/// distinct native waveform.
enum HapticPattern { light, success, error }

/// Wraps a [MethodChannel] to the native haptic engines (Task 2).
///
/// IMPORTANT (brief constraint): Flutter's built-in `HapticFeedback` class is
/// **never** used anywhere in this project. Every vibration goes through this
/// service to the Swift (`UIImpactFeedbackGenerator`) / Kotlin
/// (`VibrationEffect.createWaveform`) implementations we wrote ourselves.
///
/// Registered as a [GetxService] (brief §3) because it is long-lived and
/// stateless — there is exactly one platform haptic engine.
class HapticService extends GetxService {
  HapticService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  /// Must match the channel name registered in `HapticChannel.swift` and
  /// `HapticChannel.kt`.
  static const String channelName = 'com.pulsetrack/haptics';

  final MethodChannel _channel;

  Future<void> light() => _play(HapticPattern.light);
  Future<void> success() => _play(HapticPattern.success);
  Future<void> error() => _play(HapticPattern.error);

  /// Plays [pattern] on the native engine. Failures (e.g. a device with no
  /// vibrator, or running on a simulator) are swallowed — haptics are a
  /// progressive enhancement and must never break a user flow.
  Future<void> _play(HapticPattern pattern) async {
    try {
      await _channel.invokeMethod<void>(pattern.name);
    } on MissingPluginException {
      // Native side not wired up (e.g. unit-test host) — ignore.
    } on PlatformException {
      // No haptic hardware / unsupported platform — degrade silently.
    }
  }
}
