import BackgroundTasks
import Flutter
import UIKit

/// Task 4 (iOS) — background sync via Apple's BackgroundTasks framework.
///
/// Registers a `BGAppRefreshTask`, and when iOS grants execution time it spins
/// up a *headless* `FlutterEngine` running the Dart entrypoint
/// `pulseTrackBackgroundSync` (see `lib/background/background_sync.dart`). The
/// Dart side writes the overdue count to Hive and calls back over the
/// `com.pulsetrack/background` channel so we can mark the task finished.
///
/// Xcode setup required (documented in README):
///   * Signing & Capabilities ▸ Background Modes ▸ Background fetch + processing.
///   * Info.plist ▸ BGTaskSchedulerPermittedIdentifiers contains the id below.
final class BackgroundTaskHandler {
    static let shared = BackgroundTaskHandler()
    static let taskIdentifier = "com.pulsetrack.sync.refresh"

    private var backgroundEngine: FlutterEngine?

    /// Must be called from `didFinishLaunchingWithOptions`, before launch ends.
    func register() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.taskIdentifier,
            using: nil
        ) { [weak self] task in
            guard let refreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            self?.handleAppRefresh(task: refreshTask)
        }
    }

    /// Requests the next run no sooner than ~15 minutes out. iOS ultimately
    /// decides exact timing based on usage/battery.
    func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: Self.taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            NSLog("PulseTrack: failed to schedule background refresh: \(error)")
        }
    }

    private func handleAppRefresh(task: BGAppRefreshTask) {
        // Re-arm immediately so the chain continues.
        schedule()

        let engine = FlutterEngine(name: "pulsetrack-bg-sync")
        backgroundEngine = engine

        let started = engine.run(withEntrypoint: "pulseTrackBackgroundSync")
        guard started else {
            task.setTaskCompleted(success: false)
            cleanup()
            return
        }

        let channel = FlutterMethodChannel(
            name: "com.pulsetrack/background",
            binaryMessenger: engine.binaryMessenger
        )
        channel.setMethodCallHandler { [weak self] call, result in
            switch call.method {
            case "onSyncComplete":
                result(nil)
                task.setTaskCompleted(success: true)
                self?.cleanup()
            case "onSyncError":
                result(nil)
                task.setTaskCompleted(success: false)
                self?.cleanup()
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        // If iOS pulls our time slice, fail cleanly and tear the engine down.
        task.expirationHandler = { [weak self] in
            task.setTaskCompleted(success: false)
            self?.cleanup()
        }
    }

    private func cleanup() {
        backgroundEngine?.destroyContext()
        backgroundEngine = nil
    }
}
