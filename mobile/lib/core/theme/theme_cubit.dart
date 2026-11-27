import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cubit managing and persisting the application's active [ThemeMode].
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({
    ThemeMode initialMode = ThemeMode.system,
    SharedPreferences? preferences,
  }) : _preferences = preferences,
       super(_resolveInitialMode(initialMode, preferences));

  static const String _themeKey = 'taskflow_theme_mode';
  final SharedPreferences? _preferences;

  static ThemeMode _resolveInitialMode(
    ThemeMode fallback,
    SharedPreferences? preferences,
  ) {
    final stored = preferences?.getString(_themeKey);
    switch (stored) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return fallback;
    }
  }

  void toggleTheme() {
    final nextMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setTheme(nextMode);
  }

  void setTheme(ThemeMode mode) {
    emit(mode);
    _preferences?.setString(_themeKey, mode.name);
  }
}
