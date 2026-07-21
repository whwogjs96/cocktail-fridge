import 'package:sqflite/sqflite.dart';

import '../../features/recipes/models/recipe.dart';
import 'catalog_api.dart';

/// Outcome of a launch-time catalog sync.
enum CatalogSyncStatus {
  /// Server version was ahead; local master data was replaced.
  updated,

  /// Local already matched the server version; nothing pulled.
  upToDate,

  /// Sync failed (offline/server down) but the local DB already has recipes,
  /// so the app can run with what it has.
  failedWithLocalData,

  /// Sync failed and the local DB is empty — the app cannot show anything.
  failedNoLocalData,
}

/// Key in the `meta` table holding the master-data version the local DB is at.
const String _dataVersionKey = 'data_version';

/// Syncs master data (recipes + ingredient catalog) from the server into the
/// local SQLite DB, using a monotonic version to decide when to pull.
class CatalogSyncService {
  CatalogSyncService({required this.db, CatalogApi? api})
    : _api = api ?? CatalogApi();

  final Database db;
  final CatalogApi _api;

  Future<int> localVersion() async {
    final rows = await db.query(
      'meta',
      where: 'key = ?',
      whereArgs: [_dataVersionKey],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    return int.tryParse(rows.first['value'] as String? ?? '') ?? 0;
  }

  Future<bool> hasLocalRecipes() async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM recipes'),
    );
    return (count ?? 0) > 0;
  }

  /// Runs one sync pass. Never throws for network errors — inspect the returned
  /// status instead.
  Future<CatalogSyncStatus> sync() async {
    try {
      final serverVersion = await _api.fetchVersion();
      final local = await localVersion();
      if (serverVersion <= local && await hasLocalRecipes()) {
        return CatalogSyncStatus.upToDate;
      }

      final payload = await _api.fetchCatalog();
      await _replaceMasterData(payload);
      return CatalogSyncStatus.updated;
    } on CatalogApiException {
      return (await hasLocalRecipes())
          ? CatalogSyncStatus.failedWithLocalData
          : CatalogSyncStatus.failedNoLocalData;
    }
  }

  /// Replaces all master rows in a single transaction and records the new
  /// version, so a failed pull leaves the previous data intact.
  Future<void> _replaceMasterData(CatalogPayload payload) async {
    await db.transaction((txn) async {
      await txn.delete('recipe_ingredients');
      await txn.delete('recipe_steps');
      await txn.delete('recipe_tags');
      await txn.delete('recipes');
      await txn.delete('ingredients');

      for (final ingredient in payload.ingredients) {
        await txn.insert('ingredients', ingredient.toMap());
      }

      for (final recipe in payload.recipes) {
        await _insertRecipe(txn, recipe);
      }

      await txn.insert('meta', {
        'key': _dataVersionKey,
        'value': payload.version.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<void> _insertRecipe(Transaction txn, Recipe recipe) async {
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

    await _insertTags(txn, recipe.id, recipe.tags, 'tag');
    await _insertTags(txn, recipe.id, recipe.flavorTags, 'flavor');
    await _insertTags(txn, recipe.id, recipe.occasionTags, 'occasion');
  }

  Future<void> _insertTags(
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
}
