import 'package:cocktail_fridge/core/database/app_database.dart';
import 'package:cocktail_fridge/core/database/seed_loader.dart';
import 'package:cocktail_fridge/features/ingredients/data/sqlite_ingredient_repository.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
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
    expect(highball.glassType.name, 'highball');
    expect(highball.method.name, 'build');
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

    final whiteRum = catalog.firstWhere((i) => i.id == 'white_rum');
    expect(whiteRum.parentIngredientId, 'rum');
    expect(whiteRum.substituteIngredientIds, contains('rum'));
  });

  test('a fresh install starts with an empty bar', () async {
    // Nothing in My Bar may be pre-filled: everything the user sees there has
    // to be something they added themselves.
    final appDb = await freshDb();
    addTearDown(appDb.close);
    final db = await appDb.database;

    final owned = await SqliteIngredientRepository(db).fetchUserIngredients();
    expect(owned, isEmpty);

    final favorites = await SqliteFavoriteRepository(db).fetchFavoriteIds();
    expect(favorites, isEmpty);
  });

  test('user ingredient writes persist and read back', () async {
    final appDb = await freshDb();
    addTearDown(appDb.close);
    final db = await appDb.database;
    final repo = SqliteIngredientRepository(db);

    await repo.addUserIngredient(
      const UserIngredient(
        instanceId: 'x1',
        ingredientId: 'gin',
        productName: '봄베이 사파이어',
        abv: 47,
      ),
    );
    var owned = await repo.fetchUserIngredients();
    final added = owned.firstWhere((i) => i.instanceId == 'x1');
    expect(added.productName, '봄베이 사파이어');
    expect(added.abv, 47);

    await repo.updateUserIngredient(added.copyWith(productName: '탱커레이'));
    owned = await repo.fetchUserIngredients();
    expect(owned.firstWhere((i) => i.instanceId == 'x1').productName, '탱커레이');

    await repo.removeUserIngredient('x1');
    owned = await repo.fetchUserIngredients();
    expect(owned.where((i) => i.instanceId == 'x1'), isEmpty);
  });

  test('favorite writes persist and read back', () async {
    final appDb = await freshDb();
    addTearDown(appDb.close);
    final db = await appDb.database;
    final repo = SqliteFavoriteRepository(db);

    await repo.addFavorite('mojito');
    expect(await repo.fetchFavoriteIds(), contains('mojito'));

    await repo.removeFavorite('mojito');
    expect(await repo.fetchFavoriteIds(), isNot(contains('mojito')));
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
