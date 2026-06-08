import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';

/// Receives deep links from native and maps them to GetX named routes (Task 5).
///
/// Supports both forms:
///   * custom scheme   `pulsetrack://habit/:id`   (host = type)
///   * universal/app link `https://<domain>/habit/:id` (first path seg = type)
///
/// Native delivers links via:
///   * EventChannel `com.pulsetrack/deeplinks` — warm links while running.
///   * MethodChannel `getInitialLink` — the cold-start link.
///
/// Navigation goes through `Get.toNamed`, which runs [DeepLinkMiddleware] so the
/// auth guard / pending-link restore all apply uniformly.
class DeepLinkService extends GetxService {
  DeepLinkService({EventChannel? events, MethodChannel? method})
      : _events = events ?? const EventChannel(_eventChannelName),
        _method = method ?? const MethodChannel(_methodChannelName);

  // Event + method channels MUST have distinct names: a channel name maps to a
  // single binary message handler, so reusing one would clobber the other.
  static const String _eventChannelName = 'com.pulsetrack/deeplinks/events';
  static const String _methodChannelName = 'com.pulsetrack/deeplinks/methods';

  final EventChannel _events;
  final MethodChannel _method;
  StreamSubscription<dynamic>? _sub;

  Future<DeepLinkService> init() async {
    _sub = _events.receiveBroadcastStream().listen(
      (dynamic event) => _navigate(parse(event as String?)),
      onError: (Object _) {/* no native channel — ignore */},
    );
    try {
      final initial = await _method.invokeMethod<String?>('getInitialLink');
      final route = parse(initial);
      if (route != null) {
        // Defer until the first frame so the navigator exists.
        Future<void>.microtask(() => _navigate(route));
      }
    } on PlatformException {
      // No initial link.
    } on MissingPluginException {
      // Native not wired (e.g. test host).
    }
    return this;
  }

  void _navigate(String? route) {
    if (route != null) Get.toNamed(route);
  }

  /// Pure, unit-tested URI -> route mapping.
  static String? parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;

    if (uri.scheme == 'pulsetrack') {
      final id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
      return _routeFor(uri.host, id);
    }

    if (uri.scheme == 'https' || uri.scheme == 'http') {
      final segs = uri.pathSegments;
      if (segs.length >= 2) return _routeFor(segs[0], segs[1]);
    }
    return null;
  }

  static String? _routeFor(String type, String id) {
    if (id.isEmpty) return null;
    return switch (type) {
      'habit' => AppRoutes.habitDetailFor(id),
      'focus' => AppRoutes.focusSessionFor(id),
      _ => null,
    };
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
