import Flutter
import UIKit

/// Task 5 (iOS) — forwards Universal Links + custom-scheme URLs to Dart.
///
/// On the modern UIScene lifecycle (Flutter 3.44), URL/userActivity delivery
/// happens here rather than on the AppDelegate. We hand everything to
/// `DeepLinkChannel.shared`, calling `super` so Flutter's own scene handling
/// still runs.
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)

    // Cold-start custom scheme (pulsetrack://...).
    if let urlContext = connectionOptions.urlContexts.first {
      DeepLinkChannel.shared.handle(url: urlContext.url, isInitial: true)
    } else if let activity = connectionOptions.userActivities.first,
              activity.activityType == NSUserActivityTypeBrowsingWeb {
      // Cold-start Universal Link (https://...).
      DeepLinkChannel.shared.handle(url: activity.webpageURL, isInitial: true)
    }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    if let url = URLContexts.first?.url {
      DeepLinkChannel.shared.handle(url: url, isInitial: false)
    }
  }

  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    super.scene(scene, continue: userActivity)
    if userActivity.activityType == NSUserActivityTypeBrowsingWeb {
      DeepLinkChannel.shared.handle(url: userActivity.webpageURL, isInitial: false)
    }
  }
}
