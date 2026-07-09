import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import 'app_theme.dart';
import 'locale_provider.dart';
import 'splash_screen.dart';
import 'theme_provider.dart';

class SuljanggoApp extends ConsumerWidget {
  const SuljanggoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLanguageProvider);
    final themeSetting = ref.watch(appThemeProvider);

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeSetting.themeMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: language.locale,
      // When following the system, only Korean devices get Korean; every other
      // locale falls back to English.
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (language.locale != null) {
          return language.locale;
        }
        if (deviceLocale?.languageCode == 'ko') {
          return const Locale('ko');
        }
        return const Locale('en');
      },
      home: const SplashScreen(),
    );
  }
}
