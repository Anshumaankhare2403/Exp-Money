import 'package:flutter/material.dart';

/// Persistence contract for user-selected Light/Dark/System theme mode.
abstract interface class ThemePreferences {
  Future<ThemeMode> loadThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);
}
