import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/sync/catalog_sync_service.dart';
import '../features/recipes/providers/recipe_providers.dart';
import '../l10n/generated/app_localizations.dart';
import 'main_shell.dart';
import 'sync_error_screen.dart';
import 'widgets/highball_logo.dart';

/// First screen shown on launch. Runs the master-data sync and then either
/// enters the app or, when the first sync fails with no local data, shows a
/// retryable network error.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _failed = false;
  bool _syncing = true;

  @override
  void initState() {
    super.initState();
    _runSync();
  }

  Future<void> _runSync() async {
    setState(() {
      _failed = false;
      _syncing = true;
    });

    final status = await ref.read(catalogSyncServiceProvider).sync();
    if (!mounted) return;

    if (status == CatalogSyncStatus.failedNoLocalData) {
      setState(() {
        _failed = true;
        _syncing = false;
      });
      return;
    }

    // updated / upToDate / failedWithLocalData → the app has data to show.
    // Ensure freshly synced data is re-read from the DB.
    ref.invalidate(recipesProvider);
    ref.invalidate(ingredientCatalogProvider);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return SyncErrorScreen(onRetry: _runSync);
    }

    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HighballLogo(size: 96, color: colorScheme.onPrimary),
            const SizedBox(height: 20),
            Text(
              l10n.appName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 28),
            if (_syncing)
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colorScheme.onPrimary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
