import 'package:sqflite/sqflite.dart';

import '../catalog/catalog_source.dart';
import '../../features/ingredients/data/seed_ingredients.dart';
import '../../features/recipes/data/seed_recipe_state.dart';
import '../../features/recipes/data/seed_recipes.dart';

/// App-local catalog version. Remote sync data is versioned separately.
const seedDataVersion = '1';

const _versionKey = 'seed_data_version';

/// Seeds master data (recipes + ingredient catalog) and the initial user data
/// into an empty/outdated database. Idempotent: skips when the stored version
/// already matches [seedDataVersion].
Future<void> seedIfNeeded(Database db) async {
  final rows = await db.query(
    'meta',
    where: 'key = ?',
    whereArgs: [_versionKey],
    limit: 1,
  );
  final current = rows.isEmpty ? null : rows.first['value'] as String?;
  if (current == seedDataVersion) return;

  await db.transaction((txn) async {
    await _seedMaster(txn);
    // Seed initial user data only on a truly fresh install.
    if (current == null) {
      await _seedUser(txn);
    }
    await txn.insert('meta', {
      'key': _versionKey,
      'value': seedDataVersion,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  });
}

Future<void> _seedMaster(Transaction txn) async {
  // Local catalog data is replaced independently from remote catalog data.
  await _deleteRecipeChildren(txn, CatalogSource.local);
  await txn.delete(
    'recipes',
    where: 'source = ?',
    whereArgs: [CatalogSource.local.dbValue],
  );
  await txn.delete(
    'ingredients',
    where: 'source = ?',
    whereArgs: [CatalogSource.local.dbValue],
  );

  for (final ingredient in seedIngredients) {
    await txn.insert('ingredients', ingredient.toMap());
  }

  for (final recipe in seedRecipes) {
    await txn.insert('recipes', recipe.toRow());

    for (var i = 0; i < recipe.ingredients.length; i++) {
      await txn.insert(
        'recipe_ingredients',
        recipe.ingredients[i].toMap(recipe.id, i),
      );
    }

    for (var i = 0; i < recipe.steps.length; i++) {
      await txn.insert('recipe_steps', {
        'recipe_id': recipe.id,
        'step_order': i,
        'text': recipe.steps[i],
      });
    }

    await _seedTags(txn, recipe.id, recipe.tags, 'tag');
    await _seedTags(txn, recipe.id, recipe.flavorTags, 'flavor');
    await _seedTags(txn, recipe.id, recipe.occasionTags, 'occasion');
  }
}

Future<void> _deleteRecipeChildren(
  Transaction txn,
  CatalogSource source,
) async {
  final where = '''
    recipe_id IN (
      SELECT id FROM recipes WHERE source = ?
    )
  ''';
  final whereArgs = [source.dbValue];
  await txn.delete('recipe_ingredients', where: where, whereArgs: whereArgs);
  await txn.delete('recipe_steps', where: where, whereArgs: whereArgs);
  await txn.delete('recipe_tags', where: where, whereArgs: whereArgs);
}

Future<void> _seedTags(
  Transaction txn,
  String recipeId,
  List<String> tags,
  String kind,
) async {
  for (var i = 0; i < tags.length; i++) {
    await txn.insert('recipe_tags', {
      'recipe_id': recipeId,
      'tag': tags[i],
      'kind': kind,
      'position': i,
    });
  }
}

Future<void> _seedUser(Transaction txn) async {
  for (final item in seedUserIngredients) {
    await txn.insert('user_ingredients', {
      'instance_id': item.instanceId,
      'ingredient_id': item.ingredientId,
      'product_name': item.productName,
      'abv': item.abv,
      'photo_path': item.photoPath,
      'added_at': item.addedAt?.toIso8601String(),
      'memo': item.memo,
    });
  }
  for (final id in seedFavoriteRecipeIds) {
    await txn.insert('favorites', {'recipe_id': id});
  }
}
