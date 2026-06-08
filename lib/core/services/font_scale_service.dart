import 'package:flutter/services.dart' show EventChannel;
import 'package:get/get.dart';

/// Bridges the native accessibility font-scale [EventChannel] (Task 7).
///
/// The native sides push the *system* content-size scale:
///   * iOS (Swift): derived from `UIApplication.shared.preferredContentSizeCategory`.
///   * Android (Kotlin): `Configuration.fontScale` from the Activity.
///
/// We listen to a platform stream here (NOT an Rx `.listen`, which the brief
/// forbids) and re-expose it as a broadcast Dart stream the ThemeController
/// maps into its `Rx<FontScale>`.
class FontScaleService extends GetxService {
  FontScaleService({EventChannel? channel})
      : _channel = channel ?? const EventChannel(channelName);

  static const String channelName = 'com.pulsetrack/font_scale';

  final EventChannel _channel;

  /// Emits the raw system font scale (e.g. 1.0, 1.3, ...). Falls back silently
  /// if the native side is absent (e.g. unit-test host).
  Stream<double> get scaleStream => _channel
      .receiveBroadcastStream()
      .map((dynamic event) => (event as num).toDouble())
      .handleError((Object _) {/* no native channel — ignore */});
}
