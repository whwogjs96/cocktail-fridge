import 'package:sqflite/sqflite.dart';

import 'favorite_repository.dart';

/// Reads favorited recipe ids from SQLite.
class SqliteFavoriteRepository implements FavoriteRepository {
  const SqliteFavoriteRepository(this._db);

  final Database _db;

  @override
  Future<Set<String>> fetchFavoriteIds() async {
    final rows = await _db.query('favorites', columns: ['recipe_id']);
    return {for (final row in rows) row['recipe_id'] as String};
  }

  @override
  Future<void> addFavorite(String recipeId) async {
    await _db.insert(
      'favorites',
      {'recipe_id': recipeId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<void> removeFavorite(String recipeId) async {
    await _db.delete(
      'favorites',
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
    );
  }
}
