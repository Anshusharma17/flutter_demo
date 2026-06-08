package com.pulsetrack.pulsetrack

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Task 5 (Android) — bridges incoming App Link / custom-scheme intents to Dart.
 *
 * Event + method channels use DISTINCT names (a channel name owns a single
 * binary handler). [MainActivity] feeds links in via [setInitialLink] /
 * [onNewLink].
 */
object DeepLinkChannel {
    private const val EVENT_CHANNEL = "com.pulsetrack/deeplinks/events"
    private const val METHOD_CHANNEL = "com.pulsetrack/deeplinks/methods"

    private var eventSink: EventChannel.EventSink? = null
    private var initialLink: String? = null
    private val bufferedWarmLinks = mutableListOf<String>()

    fun register(flutterEngine: FlutterEngine) {
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    eventSink = events
                    bufferedWarmLinks.forEach { events.success(it) }
                    bufferedWarmLinks.clear()
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "getInitialLink") {
                    result.success(initialLink)
                } else {
                    result.notImplemented()
                }
            }
    }

    /** Cold-start link captured before Dart is listening. */
    fun setInitialLink(link: String?) {
        if (link != null) initialLink = link
    }

    /** Warm link (app already running). */
    fun onNewLink(link: String?) {
        if (link == null) return
        val sink = eventSink
        if (sink != null) sink.success(link) else bufferedWarmLinks.add(link)
    }
}
