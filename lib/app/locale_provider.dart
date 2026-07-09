import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-selectable app language. [system] follows the device: Korean devices
/// get Korean, everything else gets English.
enum AppLanguage { system, korean, english }

extension AppLanguageLocale on AppLanguage {
  /// The locale to force, or null to let the device decide.
  Locale? get locale {
    switch (this) {
      case AppLanguage.system:
        return null;
      case AppLanguage.korean:
        return const Locale('ko');
      case AppLanguage.english:
        return const Locale('en');
    }
  }

  String get storageValue => name;

  static AppLanguage fromStorage(String? value) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.name == value,
      orElse: () => AppLanguage.system,
    );
  }
}

const _prefsKey = 'app_language';

class AppLanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    // Load asynchronously; default to system until it resolves.
    _load();
    return AppLanguage.system;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppLanguageLocale.fromStorage(prefs.getString(_prefsKey));
  }

  Future<void> set(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, language.storageValue);
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);
