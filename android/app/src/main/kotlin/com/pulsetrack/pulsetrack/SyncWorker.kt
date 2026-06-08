package com.pulsetrack.pulsetrack

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.util.concurrent.TimeUnit

/**
 * Task 4 (Android) — periodic background sync via WorkManager + a headless
 * FlutterEngine.
 *
 * Spins up a background [FlutterEngine] running the Dart entrypoint
 * `pulseTrackBackgroundSync`, which checks overdue habits, writes the result to
 * Hive, and calls back over `com.pulsetrack/background`. We await that callback
 * and map it to a WorkManager [Result].
 */
class SyncWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {

    // FlutterEngine must be created + driven on the main thread.
    override suspend fun doWork(): Result = withContext(Dispatchers.Main) {
        val engine = FlutterEngine(applicationContext)

        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)

        val outcome = CompletableDeferred<Result>()

        // Register the handler BEFORE running Dart so the completion call lands.
        MethodChannel(engine.dartExecutor.binaryMessenger, "com.pulsetrack/background")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "onSyncComplete" -> {
                        result.success(null)
                        outcome.complete(Result.success())
                    }
                    "onSyncError" -> {
                        result.success(null)
                        outcome.complete(Result.retry())
                    }
                    else -> result.notImplemented()
                }
            }

        val entrypoint = DartExecutor.DartEntrypoint(
            loader.findAppBundlePath(),
            "pulseTrackBackgroundSync",
        )
        engine.dartExecutor.executeDartEntrypoint(entrypoint)

        val result = outcome.await()
        engine.destroy()
        result
    }

    companion object {
        private const val UNIQUE_NAME = "pulsetrack-periodic-sync"

        /** Enqueues the ~15-minute periodic sync (idempotent via KEEP policy). */
        fun schedule(context: Context) {
            val request = PeriodicWorkRequestBuilder<SyncWorker>(15, TimeUnit.MINUTES).build()
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                UNIQUE_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                request,
            )
        }
    }
}
