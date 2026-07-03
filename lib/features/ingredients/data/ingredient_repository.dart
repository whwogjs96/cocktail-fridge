import '../models/ingredient.dart';
import '../models/user_ingredient.dart';
import 'seed_ingredients.dart';

/// Source of the ingredient catalog and the user's owned ingredients. Swap the
/// mock implementation for an API-backed one once the backend is ready.
abstract interface class IngredientRepository {
  Future<List<Ingredient>> fetchCatalog();

  Future<List<UserIngredient>> fetchUserIngredients();
}

class MockIngredientRepository implements IngredientRepository {
  const MockIngredientRepository();

  @override
  Future<List<Ingredient>> fetchCatalog() async => seedIngredients;

  @override
  Future<List<UserIngredient>> fetchUserIngredients() async =>
      seedUserIngredients;
}
