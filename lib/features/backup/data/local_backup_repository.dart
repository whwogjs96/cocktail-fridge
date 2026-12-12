import 'package:sqflite/sqflite.dart';

import '../../../shared/utils/user_photo_storage.dart';
import '../../ingredients/models/user_ingredient.dart';
import '../models/backup_snapshot.dart';

class LocalBackupRepository {
  const LocalBackupRepository(this._db);

  final Database _db;

  Future<BackupSnapshot> createSnapshot() async {
    final ingredientRows = await _db.query('user_ingredients');
    final favoriteRows = await _db.query('favorites', columns: ['recipe_id']);
    final ingredients = ingredientRows.map(UserIngredient.fromMap).toList();
    return BackupSnapshot(
      createdAt: DateTime.now().toUtc(),
      userIngredients: ingredients
          .map(BackupIngredient.fromUserIngredient)
          .toList(),
      favoriteRecipeIds: favoriteRows
          .map((row) => row['recipe_id'] as String)
          .toList(),
    );
  }

  Future<Map<String, String>> photoPaths() async {
    final rows = await _db.query(
      'user_ingredients',
      columns: ['instance_id', 'photo_path'],
      where: 'photo_path IS NOT NULL AND photo_path != ?',
      whereArgs: [''],
    );
    return {
      for (final row in rows)
        row['instance_id'] as String: row['photo_path'] as String,
    };
  }

  Future<void> restore(
    BackupSnapshot snapshot,
    Map<String, String> restoredPhotoPaths,
  ) async {
    final oldRows = await _db.query(
      'user_ingredients',
      columns: ['photo_path'],
      where: 'photo_path IS NOT NULL',
    );
    final oldPhotoPaths = oldRows
        .map((row) => row['photo_path'] as String?)
        .whereType<String>()
        .toList();

    try {
      await _db.transaction((txn) async {
        await txn.delete('favorites');
        await txn.delete('user_ingredients');
        final batch = txn.batch();
        for (final item in snapshot.userIngredients) {
          batch.insert(
            'user_ingredients',
            item
                .toUserIngredient(
                  photoPath: restoredPhotoPaths[item.instanceId],
                )
                .toMap(),
          );
        }
        for (final recipeId in snapshot.favoriteRecipeIds) {
          batch.insert('favorites', {
            'recipe_id': recipeId,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        await batch.commit(noResult: true);
      });
    } catch (_) {
      for (final path in restoredPhotoPaths.values) {
        await deleteUserPhoto(path);
      }
      rethrow;
    }

    final retained = restoredPhotoPaths.values.toSet();
    for (final path in oldPhotoPaths) {
      if (!retained.contains(path)) await deleteUserPhoto(path);
    }
  }
}
