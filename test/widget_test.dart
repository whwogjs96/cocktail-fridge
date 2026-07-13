import 'package:cocktail_fridge/app/main_shell.dart';
import 'package:cocktail_fridge/core/database/app_database.dart';
import 'package:cocktail_fridge/core/database/seed_loader.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase appDb;
  late Database db;

  setUpAll(() async {
    sqfliteFfiInit();
    appDb = AppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    db = await appDb.database;
    await seedIfNeeded(db);
  });

  tearDownAll(() async {
    await appDb.close();
  });

  testWidgets('main shell renders all three tab labels', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            locale: Locale('ko'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MainShell(),
          ),
        ),
      );
      // Allow the async providers' real DB reads to complete.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    });

    // Smoke test: the main shell renders all three tab labels.
    expect(find.text('레시피'), findsWidgets);
    expect(find.text('좋아요'), findsOneWidget);
    expect(find.text('내 술장'), findsOneWidget);
  });
}
