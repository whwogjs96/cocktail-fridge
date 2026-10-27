import 'package:sqflite/sqflite.dart';

import '../catalog/catalog_source.dart';
import '../../features/recipes/models/recipe.dart';
import 'catalog_api.dart';

/// Outcome of a user-triggered catalog sync.
///
/// The app always ships with a local catalog, so a failure here never leaves
/// the user with nothing — it only means the remote additions were not pulled.
enum CatalogSyncStatus {
  /// Server version was ahead; remote catalog data was replaced.
  updated,

  /// Local already matched the server version; nothing pulled.
  upToDate,

  /// Could not reach the server, or it returned something unusable.
  failed,
}

/// Key in the `meta` table holding the remote catalog version the local DB is at.
const String _dataVersionKey = 'data_version';

/// Syncs remote catalog data (recipes + ingredient catalog) from the server
/// into SQLite. App-local catalog data is stored separately and is not touched.
class CatalogSyncService {
  CatalogSyncService({required this.db, CatalogApi? api})
    : _api = api ?? CatalogApi();

  final Database db;
  final CatalogApi _api;
  Future<CatalogSyncStatus>? _inFlight;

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

  /// Runs one sync pass: asks the server for its version and pulls the full
  /// catalog only when it is ahead of what the local DB holds. Never throws for
  /// network errors — inspect the returned status instead.
  Future<CatalogSyncStatus> sync() {
    return _inFlight ??= _syncOnce().whenComplete(() => _inFlight = null);
  }

  Future<CatalogSyncStatus> _syncOnce() async {
    try {
      final serverVersion = await _api.fetchVersion();
      final local = await localVersion();
      if (serverVersion <= local) {
        return CatalogSyncStatus.upToDate;
      }

      final payload = await _api.fetchCatalog();
      await _replaceRemoteData(payload);
      return CatalogSyncStatus.updated;
    } on CatalogApiException {
      return CatalogSyncStatus.failed;
    }
  }

  /// Replaces remote rows in a single transaction and records the new remote
  /// version, so a failed pull leaves both local and previous remote data intact.
  Future<void> _replaceRemoteData(CatalogPayload payload) async {
    await db.transaction((txn) async {
      await _deleteRecipeChildren(txn, CatalogSource.remote);
      await txn.delete(
        'recipes',
        where: 'source = ?',
        whereArgs: [CatalogSource.remote.dbValue],
      );
      await txn.delete(
        'ingredients',
        where: 'source = ?',
        whereArgs: [CatalogSource.remote.dbValue],
      );

      for (final ingredient in payload.ingredients) {
        await txn.insert(
          'ingredients',
          ingredient.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      for (final recipe in payload.recipes) {
        if (await _hasLocalRecipe(txn, recipe.id)) {
          continue;
        }
        await _insertRecipe(txn, recipe);
      }

      await txn.insert('meta', {
        'key': _dataVersionKey,
        'value': payload.version.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<void> _insertRecipe(Transaction txn, Recipe recipe) async {
    await txn.insert(
      'recipes',
      recipe.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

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

  Future<bool> _hasLocalRecipe(Transaction txn, String recipeId) async {
    final rows = await txn.query(
      'recipes',
      columns: ['id'],
      where: 'id = ? AND source = ?',
      whereArgs: [recipeId, CatalogSource.local.dbValue],
      limit: 1,
    );
    return rows.isNotEmpty;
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
}
