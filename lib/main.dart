import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/suljanggo_app.dart';
import 'core/database/app_database.dart';
import 'core/database/seed_loader.dart';
import 'features/recipes/providers/recipe_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appDatabase = AppDatabase();
  final db = await appDatabase.database;
  // Local catalog data is always available; server sync adds remote catalog
  // data on top when possible.
  await seedIfNeeded(db);

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: Consumer(
        builder: (context, ref, child) {
          // Observe completion/errors without delaying the offline-first UI.
          ref.watch(startupCatalogSyncProvider);
          return child!;
        },
        child: const SuljanggoApp(),
      ),
    ),
  );
}
