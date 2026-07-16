import '../models/ingredient.dart';
import '../models/user_ingredient.dart';
import 'seed_ingredients.dart';

/// Source of the ingredient catalog and the user's owned ingredients. Swap the
/// mock implementation for an API-backed one once the backend is ready.
abstract interface class IngredientRepository {
  Future<List<Ingredient>> fetchCatalog();

  Future<List<UserIngredient>> fetchUserIngredients();

  Future<void> addUserIngredient(UserIngredient ingredient);

  Future<void> updateUserIngredient(UserIngredient ingredient);

  Future<void> removeUserIngredient(String instanceId);
}

class MockIngredientRepository implements IngredientRepository {
  const MockIngredientRepository();

  @override
  Future<List<Ingredient>> fetchCatalog() async => seedIngredients;

  @override
  Future<List<UserIngredient>> fetchUserIngredients() async =>
      seedUserIngredients;

  @override
  Future<void> addUserIngredient(UserIngredient ingredient) async {}

  @override
  Future<void> updateUserIngredient(UserIngredient ingredient) async {}

  @override
  Future<void> removeUserIngredient(String instanceId) async {}
}
