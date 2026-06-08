import Flutter
import UIKit

/// Task 2 — native haptic engine wrapper exposed to Dart over a MethodChannel.
///
/// Implemented with `UIImpactFeedbackGenerator` driven by a *custom timing
/// pattern array* (the `[Beat]` sequences below): each pattern fires a distinct
/// series of impacts at hand-tuned intervals, so `light`, `success` and `error`
/// each feel different.
///
/// NOTE: Flutter's built-in `HapticFeedback` is deliberately NOT used anywhere
/// in this project — every vibration originates here.
final class HapticChannel {
    static let channelName = "com.pulsetrack/haptics"

    /// A single step of a haptic pattern: which impact to fire, and how long to
    /// wait before the next step.
    private struct Beat {
        let style: UIImpactFeedbackGenerator.FeedbackStyle
        let delayAfter: TimeInterval
    }

    /// Distinct waveforms per pattern (the "custom timing pattern array").
    private static let patterns: [String: [Beat]] = [
        // A single soft tap — used for PIN key presses / drag ticks.
        "light": [
            Beat(style: .light, delayAfter: 0)
        ],
        // Medium then light, ~90ms apart — an upbeat "done" double-tap.
        "success": [
            Beat(style: .medium, delayAfter: 0.09),
            Beat(style: .light, delayAfter: 0)
        ],
        // Three sharp heavy taps ~80ms apart — an unmistakable "rejected" buzz.
        "error": [
            Beat(style: .heavy, delayAfter: 0.08),
            Beat(style: .heavy, delayAfter: 0.08),
            Beat(style: .heavy, delayAfter: 0)
        ]
    ]

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        channel.setMethodCallHandler { call, result in
            guard let beats = patterns[call.method] else {
                result(FlutterMethodNotImplemented)
                return
            }
            play(beats)
            result(nil)
        }
    }

    private static func play(_ beats: [Beat]) {
        var cumulative: TimeInterval = 0
        for beat in beats {
            DispatchQueue.main.asyncAfter(deadline: .now() + cumulative) {
                let generator = UIImpactFeedbackGenerator(style: beat.style)
                generator.prepare()
                generator.impactOccurred()
            }
            cumulative += beat.delayAfter
        }
    }
}
