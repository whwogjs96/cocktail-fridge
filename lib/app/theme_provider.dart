import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-selectable theme. [system] follows the device setting.
enum AppThemeSetting { system, light, dark }

extension AppThemeSettingMode on AppThemeSetting {
  ThemeMode get themeMode {
    switch (this) {
      case AppThemeSetting.system:
        return ThemeMode.system;
      case AppThemeSetting.light:
        return ThemeMode.light;
      case AppThemeSetting.dark:
        return ThemeMode.dark;
    }
  }

  static AppThemeSetting fromStorage(String? value) {
    return AppThemeSetting.values.firstWhere(
      (setting) => setting.name == value,
      orElse: () => AppThemeSetting.system,
    );
  }
}

const _prefsKey = 'app_theme';

class AppThemeNotifier extends Notifier<AppThemeSetting> {
  @override
  AppThemeSetting build() {
    _load();
    return AppThemeSetting.system;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppThemeSettingMode.fromStorage(prefs.getString(_prefsKey));
  }

  Future<void> set(AppThemeSetting setting) async {
    state = setting;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, setting.name);
  }
}

final appThemeProvider = NotifierProvider<AppThemeNotifier, AppThemeSetting>(
  AppThemeNotifier.new,
);
