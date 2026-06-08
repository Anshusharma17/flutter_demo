package com.pulsetrack.pulsetrack

import android.content.ComponentCallbacks2
import android.content.Context
import android.content.res.Configuration
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

/**
 * Task 7 (Android) — streams `Configuration.fontScale` to Dart over an
 * EventChannel and re-emits whenever the system font scale changes, so the
 * Flutter layout reflows live (no restart).
 */
object FontScaleChannel {
    private const val CHANNEL = "com.pulsetrack/font_scale"

    fun register(flutterEngine: FlutterEngine, context: Context) {
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                private var callbacks: ComponentCallbacks2? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    // Emit the current scale immediately.
                    events.success(context.resources.configuration.fontScale.toDouble())

                    val cb = object : ComponentCallbacks2 {
                        override fun onConfigurationChanged(newConfig: Configuration) {
                            events.success(newConfig.fontScale.toDouble())
                        }

                        override fun onLowMemory() {}

                        @Deprecated("Required by ComponentCallbacks2")
                        override fun onTrimMemory(level: Int) {}
                    }
                    callbacks = cb
                    context.registerComponentCallbacks(cb)
                }

                override fun onCancel(arguments: Any?) {
                    callbacks?.let { context.unregisterComponentCallbacks(it) }
                    callbacks = null
                }
            })
    }
}
