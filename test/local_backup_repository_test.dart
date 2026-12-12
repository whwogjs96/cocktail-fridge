import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:cocktail_fridge/core/database/app_database.dart';
import 'package:cocktail_fridge/features/backup/data/local_backup_repository.dart';
import 'package:cocktail_fridge/features/backup/models/backup_snapshot.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';

void main() {
  sqfliteFfiInit();

  late Database db;

  setUp(() async {
    db = await AppDatabase(
      factoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    ).database;
  });

  tearDown(() => db.close());

  test(
    'creates a backup snapshot with owned items, photos, and favorites',
    () async {
      await db.insert(
        'user_ingredients',
        UserIngredient(
          instanceId: 'bottle-1',
          ingredientId: 'gin',
          productName: 'Test Gin',
          abv: 40,
          photoPath: '/tmp/owned_photos/gin.jpg',
          addedAt: DateTime.utc(2026, 12, 12),
          memo: 'memo',
        ).toMap(),
      );
      await db.insert('favorites', {'recipe_id': 'gin_tonic'});

      final snapshot = await LocalBackupRepository(db).createSnapshot();

      expect(snapshot.userIngredients, hasLength(1));
      expect(snapshot.userIngredients.single.hasPhoto, isTrue);
      expect(snapshot.userIngredients.single.productName, 'Test Gin');
      expect(snapshot.favoriteRecipeIds, ['gin_tonic']);
    },
  );

  test('restore replaces local user data as one snapshot', () async {
    await db.insert(
      'user_ingredients',
      const UserIngredient(instanceId: 'old', ingredientId: 'rum').toMap(),
    );
    await db.insert('favorites', {'recipe_id': 'old_recipe'});

    final snapshot = BackupSnapshot(
      createdAt: DateTime.utc(2026, 12, 12),
      userIngredients: const [
        BackupIngredient(
          instanceId: 'new',
          ingredientId: 'gin',
          productName: 'Restored Gin',
          hasPhoto: true,
        ),
      ],
      favoriteRecipeIds: const ['gin_tonic'],
    );

    await LocalBackupRepository(
      db,
    ).restore(snapshot, {'new': '/tmp/restored/gin.jpg'});

    final ingredients = await db.query('user_ingredients');
    final favorites = await db.query('favorites');
    expect(ingredients, hasLength(1));
    expect(ingredients.single['instance_id'], 'new');
    expect(ingredients.single['photo_path'], '/tmp/restored/gin.jpg');
    expect(favorites.single['recipe_id'], 'gin_tonic');
  });
}
