import 'package:flutter/material.dart';

/// Light/dark Material 3 themes (Task 7). Kept declarative & const-friendly so
/// the [ThemeController] only has to flip `ThemeMode`.
abstract final class AppTheme {
  static const Color _seed = Color(0xFF0A84FF);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0B0D),
      );
}
