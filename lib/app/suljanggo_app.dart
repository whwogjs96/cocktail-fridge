import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import 'app_theme.dart';
import 'splash_screen.dart';

class SuljanggoApp extends StatelessWidget {
  const SuljanggoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SplashScreen(),
    );
  }
}
