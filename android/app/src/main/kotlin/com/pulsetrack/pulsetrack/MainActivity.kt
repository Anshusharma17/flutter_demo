package com.pulsetrack.pulsetrack

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * Extends [FlutterFragmentActivity] (NOT FlutterActivity) because `local_auth`'s
 * BiometricPrompt requires a FragmentActivity host (Task 1).
 *
 * Registers every platform channel and wires deep-link intents + the WorkManager
 * background sync.
 */
class MainActivity : FlutterFragmentActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        HapticChannel.register(flutterEngine, applicationContext)    // Task 2
        FontScaleChannel.register(flutterEngine, applicationContext) // Task 7
        DeepLinkChannel.register(flutterEngine)                      // Task 5

        SyncWorker.schedule(applicationContext)                      // Task 4

        // Cold-start deep link (app launched via the intent).
        if (intent?.action == Intent.ACTION_VIEW) {
            DeepLinkChannel.setInitialLink(intent.dataString)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == Intent.ACTION_VIEW) {
            DeepLinkChannel.onNewLink(intent.dataString)
        }
    }
}
