import 'package:sqflite/sqflite.dart';

import '../models/recipe.dart';
import '../models/recipe_ingredient.dart';
import 'recipe_repository.dart';

/// Reads recipes and their child rows (ingredients/steps/tags) from SQLite and
/// assembles full [Recipe] objects.
class SqliteRecipeRepository implements RecipeRepository {
  const SqliteRecipeRepository(this._db);

  final Database _db;

  @override
  Future<List<Recipe>> fetchRecipes() async {
    final recipeRows = await _db.query('recipes', orderBy: 'name');
    final ingredientRows = await _db.query(
      'recipe_ingredients',
      orderBy: 'position',
    );
    final stepRows = await _db.query('recipe_steps', orderBy: 'step_order');
    final tagRows = await _db.query('recipe_tags', orderBy: 'position');

    final ingredientsByRecipe = <String, List<RecipeIngredient>>{};
    for (final row in ingredientRows) {
      (ingredientsByRecipe[row['recipe_id'] as String] ??= [])
          .add(RecipeIngredient.fromMap(row));
    }

    final stepsByRecipe = <String, List<String>>{};
    for (final row in stepRows) {
      (stepsByRecipe[row['recipe_id'] as String] ??= [])
          .add(row['text'] as String);
    }

    final tagsByRecipe = <String, Map<String, List<String>>>{};
    for (final row in tagRows) {
      final recipeId = row['recipe_id'] as String;
      final kind = row['kind'] as String;
      ((tagsByRecipe[recipeId] ??= {})[kind] ??= []).add(row['tag'] as String);
    }

    return [
      for (final row in recipeRows)
        Recipe.fromRow(
          row,
          ingredients:
              ingredientsByRecipe[row['id'] as String] ?? const [],
          steps: stepsByRecipe[row['id'] as String] ?? const [],
          tags: tagsByRecipe[row['id']]?['tag'] ?? const [],
          flavorTags: tagsByRecipe[row['id']]?['flavor'] ?? const [],
          occasionTags: tagsByRecipe[row['id']]?['occasion'] ?? const [],
        ),
    ];
  }
}
