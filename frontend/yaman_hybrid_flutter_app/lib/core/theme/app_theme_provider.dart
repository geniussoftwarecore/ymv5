// ============================================================================
// App Theme Provider - Phase 19
// إدارة المواضيع (Dark/Light/System) باستخدام Riverpod
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../themes/app_theme.dart';

/// Theme Preference Enum
enum ThemePreference {
  system, // اتبع إعدادات النظام
  light, // الوضع الفاتح
  dark, // الوضع الداكن
}

/// Theme State Model
class ThemeState {
  final ThemePreference preference;
  final bool isDarkMode;
  final ThemeMode themeMode;

  ThemeState({
    required this.preference,
    required this.isDarkMode,
    required this.themeMode,
  });

  ThemeState copyWith({
    ThemePreference? preference,
    bool? isDarkMode,
    ThemeMode? themeMode,
  }) {
    return ThemeState(
      preference: preference ?? this.preference,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// Theme Notifier
class ThemeNotifier extends StateNotifier<ThemeState> {
  static const String _themePreferenceKey = 'theme_preference';

  ThemeNotifier()
    : super(
        ThemeState(
          preference: ThemePreference.system,
          isDarkMode: false,
          themeMode: ThemeMode.light,
        ),
      ) {
    _loadSavedPreference();
  }

  /// Load saved theme preference from storage
  Future<void> _loadSavedPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themePreferenceKey);

      if (saved != null) {
        final preference = ThemePreference.values.firstWhere(
          (p) => p.toString() == saved,
          orElse: () => ThemePreference.system,
        );
        await _setTheme(preference);
      }
    } catch (e) {
      // Ignore errors, use default
    }
  }

  /// Set theme preference
  Future<void> setTheme(ThemePreference preference) async {
    await _setTheme(preference);

    // Save preference
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themePreferenceKey, preference.toString());
    } catch (e) {
      // Ignore errors
    }
  }

  /// Internal method to update theme state
  Future<void> _setTheme(ThemePreference preference) async {
    late ThemeMode themeMode;
    late bool isDarkMode;

    switch (preference) {
      case ThemePreference.system:
        themeMode = ThemeMode.system;
        // Will be determined by platform brightness
        isDarkMode = false; // Default to light for initial state
        break;
      case ThemePreference.light:
        themeMode = ThemeMode.light;
        isDarkMode = false;
        break;
      case ThemePreference.dark:
        themeMode = ThemeMode.dark;
        isDarkMode = true;
        break;
    }

    state = ThemeState(
      preference: preference,
      isDarkMode: isDarkMode,
      themeMode: themeMode,
    );
  }

  /// Toggle between light and dark theme
  Future<void> toggleTheme() async {
    final newPreference = state.isDarkMode
        ? ThemePreference.light
        : ThemePreference.dark;
    await setTheme(newPreference);
  }

  /// Update dark mode based on system brightness
  void updateForSystemBrightness(Brightness brightness) {
    if (state.preference == ThemePreference.system) {
      final isDarkMode = brightness == Brightness.dark;
      state = state.copyWith(isDarkMode: isDarkMode);
    }
  }
}

// ============================================================================
// PROVIDERS
// ============================================================================

/// Theme Notifier Provider
final themeNotifierProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((
  ref,
) {
  return ThemeNotifier();
});

/// Theme Mode Provider (for MaterialApp)
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeNotifierProvider).themeMode;
});

/// Current Theme Preference Provider
final currentThemePreferenceProvider = Provider<ThemePreference>((ref) {
  return ref.watch(themeNotifierProvider).preference;
});

/// Is Dark Mode Provider
final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(themeNotifierProvider).isDarkMode;
});

/// Light Theme Provider
final lightThemeProvider = Provider<ThemeData>((ref) {
  return AppTheme.lightTheme;
});

/// Dark Theme Provider
final darkThemeProvider = Provider<ThemeData>((ref) {
  // Create dark theme variant
  return ThemeData.dark().copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppTheme.primaryGreen,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    cardColor: const Color(0xFF1E1E1E),
  );
});
