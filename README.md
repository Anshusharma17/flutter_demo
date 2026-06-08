# PulseTrack — Smart Habit & Focus Tracker

A gesture-driven habit & focus tracker built with **GetX + Clean Architecture**,
custom physics/painter animations, and **hand-written Swift + Kotlin platform
channels** (no `HapticFeedback`, no chart/shimmer/PIN packages).

> Built and statically verified with **Flutter 3.44.1 (stable) / Dart 3.12**.
> `flutter analyze` → *No issues found!* · `flutter test` → **50 passing**.

---

## 1. Setup

```bash
flutter --version            # 3.x stable
flutter pub get
flutter analyze              # -> No issues found!
flutter test                 # -> All tests passed! (50)
flutter test --coverage      # -> coverage/lcov.info
flutter run                  # on a connected physical device
```

No code generation is required — Hive `TypeAdapter`s are **hand-written**
(`lib/data/models/*.dart`), so there is no `build_runner` step.

### Bundle id / org
`com.pulsetrack.pulsetrack` (Android `applicationId`, iOS `PRODUCT_BUNDLE_IDENTIFIER`).

### Android note
`minSdk` is raised to **23** (`maxOf(23, flutter.minSdkVersion)`) because
`local_auth`'s `BiometricPrompt` and a reliable `VibrationEffect` path require it.
The brief targets 21+, and 23 keeps the vast majority of devices supported.

---

## 2. Native integration — manual Xcode/Studio steps

The committed native files live at `ios/Runner/*.swift` and
`android/app/src/main/kotlin/com/pulsetrack/pulsetrack/*.kt`. Two steps are
**manual** because they touch Xcode project/capability state that isn't in
version control:

### iOS (in Xcode → `ios/Runner.xcworkspace`)
1. **Add the new Swift files to the Runner target.** Drag `HapticChannel.swift`,
   `BackgroundTaskHandler.swift`, `FontScaleChannel.swift`, `DeepLinkChannel.swift`
   into the *Runner* group → check **Target Membership: Runner**. (Files dropped
   into the folder are not auto-added to the Xcode target.)
2. **Signing & Capabilities → + Capability:**
   - **Background Modes** → tick *Background fetch* **and** *Background processing*
     (Task 4). _Screenshot of this panel is required in the submission — see
     `docs/` placeholder below._
   - **Associated Domains** → adds `Runner.entitlements`
     (`applinks:pulsetrack.app`) for Universal Links (Task 5).

`Info.plist` already declares: `NSFaceIDUsageDescription`, the `pulsetrack://`
URL scheme, `UIBackgroundModes`, and `BGTaskSchedulerPermittedIdentifiers`
(`com.pulsetrack.sync.refresh`).

> **Background Modes capability screenshot:** place your Xcode screenshot at
> `docs/ios_background_modes.png` and it will render here:
>
> `![iOS Background Modes capability](docs/ios_background_modes.png)`

### Android
Everything is wired in `AndroidManifest.xml` + `build.gradle.kts` already
(VIBRATE / USE_BIOMETRIC permissions, deep-link intent filters, WorkManager +
coroutines deps, `FlutterFragmentActivity`). No manual step.

### Deep-link domain files (Task 5)
Universal/App Links need **server-hosted** association files — see
[`deeplink_association/`](deeplink_association/) for `apple-app-site-association`,
`assetlinks.json`, and hosting/placeholder instructions. The `pulsetrack://`
custom scheme works without any hosting.

---

## 3. Known iOS Simulator limitations

- **Biometrics:** the Simulator has no Secure Enclave. Face ID must be enrolled
  via *Simulator ▸ Features ▸ Face ID ▸ Enrolled*, and a match/non-match is
  injected manually from that menu — it is *simulated*, not authenticated. Always
  verify Task 1 on a **physical device**. The PIN fallback works everywhere. This
  is documented in code at `lib/core/services/biometric_authenticator.dart`.
- **BGTaskScheduler:** background refresh does not fire on a normal Simulator
  run. Test on device, or trigger it from the Xcode debugger console while paused:
  `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"com.pulsetrack.sync.refresh"]`.
- **Haptics:** the Simulator has no haptic hardware — calls succeed but you feel
  nothing. Verify Task 2 on device.

### Testing deep links
```bash
# Android (custom scheme + app link)
adb shell am start -a android.intent.action.VIEW -d "pulsetrack://habit/h_move"
adb shell am start -a android.intent.action.VIEW -d "pulsetrack://focus/abc"
# iOS Simulator
xcrun simctl openurl booted "pulsetrack://habit/h_move"
```
Launch one while locked to see `DeepLinkMiddleware` stash the link, route to auth,
and resume to the target after unlock.

---

## 4. Tests & coverage

`flutter test` output (`docs/test_output.txt`):

```
$ flutter test
00:01 +50: All tests passed!
```

> Replace with your terminal screenshot at `docs/flutter_test.png` for submission.

Coverage on **Controllers + Use Cases** (the brief's scope), measured from
`coverage/lcov.info`:

| Layer | Line coverage |
|---|---|
| Use cases (`lib/domain/use_cases/`) | **100%** |
| Controllers (`*_controller.dart`) | **67%** |
| **Combined** | **71%** ✅ (≥ 60% required) |

Test files: `use_cases_test.dart`, `auth_controller_test.dart`,
`task_controller_test.dart`, `dashboard_controller_test.dart`, `sync_test.dart`,
`detail_controllers_test.dart`, `deep_link_service_test.dart`,
`font_scale_test.dart`, `haptic_service_test.dart` (+ shared `test_helpers.dart`).

Controllers are testable because every dependency is an **interface** injected
through the constructor (repositories, `BiometricAuthenticator`, use cases) — no
controller touches Hive or `local_auth` directly, so fakes replace them in tests.

---

## 5. Architecture decision log

**GetX layering.** I split GetX responsibilities by lifetime. *Long-lived,
stateless* concerns are `GetxService`s registered permanently in
`InitialBinding` (`StorageService`, `HapticService`, `FontScaleService`,
`DeepLinkService`, `AuthService`, `SyncService`); *per-screen* state lives in
`GetxController`s created by each screen's own `Binding`
(`AuthBinding`, `DashboardBinding`, `TaskBinding`, detail bindings). No widget
file calls `Get.put` — `main()` and the bindings own all registration.

**Auth state is split on purpose.** The route guard (`AuthMiddleware`) runs on
*every* navigation, before a target screen's binding executes, so it cannot
depend on a per-screen controller. The persisted "unlocked" flag therefore lives
in the permanent `AuthService`, while the *flow* (biometrics, PIN entry, typed
`AuthFailure` states) lives in `AuthController`. Errors are surfaced with
`Get.snackbar` (guarded by `Get.testMode` so unit tests need no overlay).

**Controllers are widget-free & Clean.** Controllers import only `get`, services
and pure-Dart models — never `BuildContext`/`Text`/`StatefulWidget`. They depend
on **domain use cases** (`GetTasks`, `CompleteTask`, `ReorderTasks`,
`GetOverdueTasks`, `SaveFocusSession`) which depend on **repository interfaces**;
Hive sits only behind those interfaces (`HiveTaskRepository`, …). This is what
makes 60%+ unit coverage reachable without a device.

**Obx vs GetBuilder.** `Obx` drives fine-grained reactive UI (PIN dots, the
per-second Pomodoro arc, task list). `GetBuilder(id: 'rings')` drives the
dashboard rings/habit-detail sheet because that data changes coarsely (load /
increment) and the rings animate via their own `AnimationController` — a targeted
`update(['rings'])` avoids per-tick rebuilds (justified in code comments).

**Workers, not raw subscriptions.** `ThemeController` uses an `ever` worker to
apply + persist theme changes from a single source of truth; the native
font-scale `EventChannel` is consumed as a platform stream (not an `Rx.listen`).

**Native isolation.** Platform channels are wrapped in services so the rest of
the app is platform-agnostic and the channels are the only place that knows about
Swift/Kotlin. Background sync shares one Dart entrypoint
(`pulseTrackBackgroundSync`) across BGTaskScheduler and WorkManager.

---

## 6. Feature → code map

| Task | Key files |
|---|---|
| 1 — Biometric + PIN | `presentation/auth/**`, `core/services/{auth_service,biometric_authenticator}.dart`, `core/middleware/auth_middleware.dart`, PIN pad = `auth/widgets/{pin_dots,pin_pad}.dart` (CustomPainter + AnimatedContainer) |
| 2 — Haptic channel | `core/services/haptic_service.dart` ↔ `ios/Runner/HapticChannel.swift` (`UIImpactFeedbackGenerator`) / `android/.../HapticChannel.kt` (`VibrationEffect.createWaveform`) |
| 3 — Gesture board | `presentation/tasks/**`; spring swipe = `widgets/spring_task_card.dart` (`SpringSimulation`, no `Dismissible`); checkmark = `widgets/checkmark_painter.dart`; skeleton = `widgets/task_skeleton.dart`; `RxList<Task>` + Hive |
| 4 — Background sync | `core/services/sync_service.dart`, `presentation/sync/sync_controller.dart`, `lib/background/background_sync.dart` ↔ `ios/Runner/BackgroundTaskHandler.swift` / `android/.../SyncWorker.kt` |
| 5 — Deep links | `core/services/deep_link_service.dart`, `core/middleware/deep_link_middleware.dart`, `presentation/detail/**`, `deeplink_association/`, Info.plist / AndroidManifest |
| 6 — Dashboard | `presentation/dashboard/**`; rings = `widgets/activity_rings_painter.dart` + `animated_activity_rings.dart`; Pomodoro arc = `CountdownArcPainter`; custom sheet = `widgets/habit_detail_sheet.dart` |
| 7 — Theme + font scale | `core/theme/theme_controller.dart`, `core/services/font_scale_service.dart` ↔ `FontScaleChannel.swift` (`preferredContentSizeCategory`) / `FontScaleChannel.kt` (`Configuration.fontScale`); layout reflow in `dashboard_view.dart` |

---

## 7. Submission checklist (for the candidate)

- [ ] Push to a **private** GitHub repo; invite the reviewer as collaborator.
- [ ] Record **one** screen recording showing a **physical iOS** *and* **physical
      Android** device.
- [ ] Add `docs/ios_background_modes.png` (Xcode Background Modes capability).
- [ ] Add `docs/flutter_test.png` (terminal `flutter test` output).
- [ ] In Xcode: add the 4 Swift files to the Runner target + enable the two
      capabilities (see §2).
- [ ] Replace deep-link placeholders (Team ID, package, SHA-256) and host the
      `.well-known/` files (see `deeplink_association/`).
