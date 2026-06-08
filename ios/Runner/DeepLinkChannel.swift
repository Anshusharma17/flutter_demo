import Flutter
import UIKit

/// Task 5 (iOS) — bridges incoming Universal Links / custom-scheme URLs to Dart.
///
/// Exposes:
///   * EventChannel `com.pulsetrack/deeplinks` — warm links while running.
///   * MethodChannel `getInitialLink`          — the cold-start link.
///
/// `SceneDelegate` feeds URLs in via `handle(url:isInitial:)`.
final class DeepLinkChannel: NSObject, FlutterStreamHandler {
    static let shared = DeepLinkChannel()
    // Distinct names: one channel name = one binary handler.
    static let eventChannelName = "com.pulsetrack/deeplinks/events"
    static let methodChannelName = "com.pulsetrack/deeplinks/methods"

    private var eventSink: FlutterEventSink?
    private var initialLink: String?
    private var bufferedWarmLinks: [String] = []

    func register(with messenger: FlutterBinaryMessenger) {
        let events = FlutterEventChannel(name: Self.eventChannelName, binaryMessenger: messenger)
        events.setStreamHandler(self)

        let method = FlutterMethodChannel(name: Self.methodChannelName, binaryMessenger: messenger)
        method.setMethodCallHandler { [weak self] call, result in
            if call.method == "getInitialLink" {
                result(self?.initialLink)
            } else {
                result(FlutterMethodNotImplemented)
            }
        }
    }

    /// Entry point called from SceneDelegate when any URL arrives.
    func handle(url: URL?, isInitial: Bool) {
        guard let link = url?.absoluteString else { return }
        if isInitial {
            initialLink = link
        }
        if let sink = eventSink {
            sink(link)
        } else if !isInitial {
            // Arrived before Dart started listening — replay on first listen.
            bufferedWarmLinks.append(link)
        }
    }

    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        eventSink = events
        for link in bufferedWarmLinks {
            events(link)
        }
        bufferedWarmLinks.removeAll()
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}
