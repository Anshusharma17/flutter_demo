import 'dart:async';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:get/get.dart';

import '../services/font_scale_service.dart';
import '../services/storage_service.dart';

/// Discrete accessibility font-scale buckets (Task 7). Mapping the continuous
/// native scale into buckets makes "is large text active?" layout decisions
/// trivial and stable (no reflow thrash on tiny changes).
enum FontScale {
  small(0.85),
  normal(1.0),
  large(1.30),
  extraLarge(1.60);

  const FontScale(this.textScaleFactor);

  final double textScaleFactor;

  /// True when the layout (not just the font) should reflow to a stacked form.
  bool get isLarge => this == large || this == extraLarge;

  static FontScale fromSystemScale(double scale) {
    if (scale < 0.95) return small;
    if (scale < 1.15) return normal;
    if (scale < 1.45) return large;
    return extraLarge;
  }
}

/// Theme + dynamic font-scale state (Task 7).
///
/// NOTE: `flutter/material` is imported ONLY for the `ThemeMode` enum (a pure
/// value type), not for any widget — the controller stays widget-free per §3.
class ThemeController extends GetxController {
  ThemeController({
    required StorageService storage,
    required FontScaleService fontScaleService,
  })  : _storage = storage,
        _fontScaleService = fontScaleService;

  final StorageService _storage;
  final FontScaleService _fontScaleService;

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final Rx<FontScale> fontScale = FontScale.normal.obs;

  StreamSubscription<double>? _fontScaleSub;

  @override
  void onInit() {
    super.onInit();

    // Restore persisted preference.
    final saved = _storage.themeModeName;
    if (saved != null) {
      themeMode.value = ThemeMode.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => ThemeMode.system,
      );
    }

    // Worker (brief §3): react to theme changes -> apply live + persist. Using
    // `ever` instead of a manual setter keeps the single source of truth in the
    // Rx and means ANY mutation of `themeMode` is automatically applied.
    ever<ThemeMode>(themeMode, (mode) {
      Get.changeThemeMode(mode);
      _storage.themeModeName = mode.name;
    });

    // Subscribe to the native font-scale EventChannel.
    _fontScaleSub = _fontScaleService.scaleStream.listen((scale) {
      fontScale.value = FontScale.fromSystemScale(scale);
    });
  }

  void toggleTheme() {
    themeMode.value =
        themeMode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  void setThemeMode(ThemeMode mode) => themeMode.value = mode;

  @override
  void onClose() {
    _fontScaleSub?.cancel();
    super.onClose();
  }
}
