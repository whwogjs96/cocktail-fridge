import 'package:cocktail_fridge/core/database/app_database.dart';
import 'package:cocktail_fridge/core/database/seed_loader.dart';
import 'package:cocktail_fridge/features/ingredients/data/sqlite_ingredient_repository.dart';
import 'package:cocktail_fridge/features/recipes/data/sqlite_favorite_repository.dart';
import 'package:cocktail_fridge/features/recipes/data/sqlite_recipe_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  Future<AppDatabase> freshDb() async {
    final appDb = AppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final db = await appDb.database;
    await seedIfNeeded(db);
    return appDb;
  }

  test('seeds recipes with assembled children', () async {
    final appDb = await freshDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    final recipes = await SqliteRecipeRepository(db).fetchRecipes();
    expect(recipes, isNotEmpty);

    final highball = recipes.firstWhere((r) => r.id == 'whiskey_highball');
    expect(highball.name, '위스키 하이볼');
    expect(highball.ingredients, isNotEmpty);
    expect(highball.steps, isNotEmpty);
    expect(highball.tags, contains('하이볼'));
    // Ingredients keep their stored order.
    expect(highball.ingredients.first.ingredientId, 'whiskey');
  });

  test('seeds ingredient catalog with aliases intact', () async {
    final appDb = await freshDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    final catalog = await SqliteIngredientRepository(db).fetchCatalog();
    final whiskey = catalog.firstWhere((i) => i.id == 'whiskey');
    expect(whiskey.aliases, contains('bourbon'));
  });

  test('seeds initial user data and favorites', () async {
    final appDb = await freshDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    final owned = await SqliteIngredientRepository(db).fetchUserIngredients();
    expect(owned.map((i) => i.ingredientId), contains('gin'));

    final favorites = await SqliteFavoriteRepository(db).fetchFavoriteIds();
    expect(favorites, contains('gin_tonic'));
  });

  test('seedIfNeeded is idempotent', () async {
    final appDb = await freshDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    await seedIfNeeded(db); // second call, same version
    final recipes = await SqliteRecipeRepository(db).fetchRecipes();
    final ids = recipes.map((r) => r.id).toList();
    expect(ids.toSet().length, ids.length); // no duplicates
  });
}
