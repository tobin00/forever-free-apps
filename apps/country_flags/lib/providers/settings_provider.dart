import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/flags_theme.dart';

class SettingsNotifier extends Notifier<ThemeMode> {
  static const _key = 'themeMode';

  @override
  ThemeMode build() {
    // Start with system default, then load persisted value asynchronously.
    _loadFromPrefs();
    return ThemeMode.system;
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      state = ThemeMode.values.firstWhere(
        (e) => e.name == raw,
        orElse: () => ThemeMode.system,
      );
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, ThemeMode>(
  SettingsNotifier.new,
);

/// Which look the app uses: Atlas (the default) or Arcade.
class AppStyleNotifier extends Notifier<AppStyle> {
  static const _key = 'appStyle';

  @override
  AppStyle build() {
    _loadFromPrefs();
    return AppStyle.atlas;
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      state = AppStyle.values.firstWhere(
        (e) => e.name == raw,
        orElse: () => AppStyle.atlas,
      );
    }
  }

  Future<void> setStyle(AppStyle style) async {
    state = style;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, style.name);
  }
}

final appStyleProvider = NotifierProvider<AppStyleNotifier, AppStyle>(
  AppStyleNotifier.new,
);
