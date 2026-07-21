import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/suljanggo_app.dart';
import 'core/database/app_database.dart';
import 'features/recipes/providers/recipe_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appDatabase = AppDatabase();
  final db = await appDatabase.database;
  // Master data (recipes/catalog) is no longer bundled — the splash screen
  // syncs it from the server on launch.

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const SuljanggoApp(),
    ),
  );
}
