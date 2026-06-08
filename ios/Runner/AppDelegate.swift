import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Task 4: register the BGTaskScheduler handler BEFORE launch finishes, then
    // request the first refresh.
    BackgroundTaskHandler.shared.register()
    BackgroundTaskHandler.shared.schedule()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Flutter 3.44 implicit-engine hook. We register the GeneratedPluginRegistrant
  /// and then our own platform channels against the engine's binary messenger
  /// (obtained via a plugin registrar — the stable way to get a messenger).
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PulseTrackChannels") else {
      return
    }
    let messenger = registrar.messenger()

    HapticChannel.register(with: messenger)          // Task 2
    FontScaleChannel.register(with: messenger)        // Task 7
    DeepLinkChannel.shared.register(with: messenger)  // Task 5
  }
}
