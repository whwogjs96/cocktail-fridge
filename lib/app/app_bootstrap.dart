import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../core/database/app_database.dart';
import '../core/database/seed_loader.dart';
import '../features/recipes/providers/recipe_providers.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_theme.dart';
import 'suljanggo_app.dart';
import 'widgets/highball_logo.dart';

typedef AppDatabaseInitializer = Future<Database> Function();

Future<Database> initializeAppDatabase() async {
  final appDatabase = AppDatabase();
  try {
    final db = await appDatabase.database;
    await seedIfNeeded(db);
    return db;
  } catch (_) {
    try {
      await appDatabase.close();
    } catch (_) {
      // 원래 초기화 오류를 유지한다.
    }
    rethrow;
  }
}

/// 앱 UI를 먼저 띄운 뒤 로컬 DB를 준비하고, 실패하면 재시도할 수 있게 한다.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({
    super.key,
    this.initialize = initializeAppDatabase,
    this.readyBuilder,
  });

  final AppDatabaseInitializer initialize;

  @visibleForTesting
  final Widget Function(Database database)? readyBuilder;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late Future<Database> _initialization = widget.initialize();

  void _retry() {
    setState(() {
      _initialization = widget.initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Database>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _BootstrapMaterialApp(state: _BootstrapState.loading);
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _BootstrapMaterialApp(
            state: _BootstrapState.failed,
            onRetry: _retry,
          );
        }

        final db = snapshot.requireData;
        return widget.readyBuilder?.call(db) ?? _ReadyApp(database: db);
      },
    );
  }
}

class _ReadyApp extends StatelessWidget {
  const _ReadyApp({required this.database});

  final Database database;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: Consumer(
        builder: (context, ref, child) {
          // 로컬 UI를 막지 않고 새 서버 카탈로그를 확인한다.
          ref.watch(startupCatalogSyncProvider);
          return child!;
        },
        child: const SuljanggoApp(),
      ),
    );
  }
}

enum _BootstrapState { loading, failed }

class _BootstrapMaterialApp extends StatelessWidget {
  const _BootstrapMaterialApp({required this.state, this.onRetry});

  final _BootstrapState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale?.languageCode == 'ko') return const Locale('ko');
        return const Locale('en');
      },
      home: _BootstrapScreen(state: state, onRetry: onRetry),
    );
  }
}

class _BootstrapScreen extends StatelessWidget {
  const _BootstrapScreen({required this.state, this.onRetry});

  final _BootstrapState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final isLoading = state == _BootstrapState.loading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HighballLogo(size: 80, color: colors.primary),
                  const SizedBox(height: 16),
                  Text(
                    l10n.appName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (isLoading) ...[
                    const SizedBox.square(
                      dimension: 28,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.bootstrapLoading,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ] else ...[
                    Icon(Icons.error_outline, size: 40, color: colors.error),
                    const SizedBox(height: 16),
                    Text(
                      l10n.bootstrapFailedTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.bootstrapFailedMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.bootstrapRetry),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
