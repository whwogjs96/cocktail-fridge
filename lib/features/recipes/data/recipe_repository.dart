import '../models/recipe.dart';
import 'seed_recipes.dart';

/// Source of cocktail recipe definitions. Swap the mock implementation for an
/// API-backed one once the Cloudflare Workers backend is ready.
abstract interface class RecipeRepository {
  Future<List<Recipe>> fetchRecipes();
}

class MockRecipeRepository implements RecipeRepository {
  const MockRecipeRepository();

  @override
  Future<List<Recipe>> fetchRecipes() async => seedRecipes;
}
