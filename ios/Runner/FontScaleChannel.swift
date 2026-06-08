import Flutter
import UIKit

/// Task 7 (iOS) — streams the system Dynamic Type scale to Dart over an
/// EventChannel.
///
/// Reads `UIApplication.shared.preferredContentSizeCategory` and emits a new
/// value whenever `UIContentSizeCategory.didChangeNotification` fires, so the
/// Flutter layout can reflow live without an app restart.
final class FontScaleChannel: NSObject, FlutterStreamHandler {
    static let channelName = "com.pulsetrack/font_scale"

    private var eventSink: FlutterEventSink?

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterEventChannel(name: channelName, binaryMessenger: messenger)
        channel.setStreamHandler(FontScaleChannel())
    }

    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        eventSink = events
        // Push the current value immediately.
        events(Self.scale(for: UIApplication.shared.preferredContentSizeCategory))
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contentSizeChanged),
            name: UIContentSizeCategory.didChangeNotification,
            object: nil
        )
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        NotificationCenter.default.removeObserver(self)
        eventSink = nil
        return nil
    }

    @objc private func contentSizeChanged() {
        eventSink?(Self.scale(for: UIApplication.shared.preferredContentSizeCategory))
    }

    /// Maps a content-size category to a numeric scale that lines up with the
    /// Dart `FontScale.fromSystemScale` buckets.
    private static func scale(for category: UIContentSizeCategory) -> Double {
        switch category {
        case .extraSmall, .small:
            return 0.85
        case .medium, .large:
            return 1.0
        case .extraLarge, .extraExtraLarge, .extraExtraExtraLarge:
            return 1.3
        case .accessibilityMedium,
             .accessibilityLarge,
             .accessibilityExtraLarge,
             .accessibilityExtraExtraLarge,
             .accessibilityExtraExtraExtraLarge:
            return 1.6
        default:
            return 1.0
        }
    }
}
