import 'package:sqflite/sqflite.dart';

import '../models/ingredient.dart';
import '../models/user_ingredient.dart';
import 'ingredient_repository.dart';

/// Reads the ingredient catalog and the user's owned ingredients from SQLite.
class SqliteIngredientRepository implements IngredientRepository {
  const SqliteIngredientRepository(this._db);

  final Database _db;

  @override
  Future<List<Ingredient>> fetchCatalog() async {
    final rows = await _db.query('ingredients');
    return rows.map(Ingredient.fromMap).toList();
  }

  @override
  Future<List<UserIngredient>> fetchUserIngredients() async {
    final rows = await _db.query('user_ingredients');
    return rows.map(UserIngredient.fromMap).toList();
  }
}
