package com.pulsetrack.pulsetrack

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Task 2 (Android) — native haptic engine wrapper over a MethodChannel.
 *
 * Each pattern is a distinct [VibrationEffect.createWaveform] (timings paired
 * with amplitudes), so `light`, `success` and `error` feel different. Flutter's
 * `HapticFeedback` is intentionally never used in this project.
 */
object HapticChannel {
    private const val CHANNEL = "com.pulsetrack/haptics"

    // timings = [waitMs, vibrateMs, waitMs, vibrateMs, ...]; amplitudes 0..255
    // are index-aligned (0 amplitude during the "wait" slots).
    private val lightTimings = longArrayOf(0, 20)
    private val lightAmplitudes = intArrayOf(0, 90)

    private val successTimings = longArrayOf(0, 40, 60, 25)
    private val successAmplitudes = intArrayOf(0, 160, 0, 90)

    private val errorTimings = longArrayOf(0, 60, 50, 60, 50, 60)
    private val errorAmplitudes = intArrayOf(0, 255, 0, 255, 0, 255)

    fun register(flutterEngine: FlutterEngine, context: Context) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                val vibrator = resolveVibrator(context)
                if (vibrator == null || !vibrator.hasVibrator()) {
                    result.success(null) // no hardware — degrade silently
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "light" -> vibrate(vibrator, lightTimings, lightAmplitudes)
                    "success" -> vibrate(vibrator, successTimings, successAmplitudes)
                    "error" -> vibrate(vibrator, errorTimings, errorAmplitudes)
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                result.success(null)
            }
    }

    private fun vibrate(vibrator: Vibrator, timings: LongArray, amplitudes: IntArray) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // -1 = do not repeat.
            vibrator.vibrate(VibrationEffect.createWaveform(timings, amplitudes, -1))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(timings, -1)
        }
    }

    private fun resolveVibrator(context: Context): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager =
                context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
}
