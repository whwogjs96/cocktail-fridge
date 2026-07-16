import 'seed_recipe_state.dart';

/// Source of the user's favorited recipe ids. Swap the mock implementation for
/// an API-backed one once the backend is ready.
abstract interface class FavoriteRepository {
  Future<Set<String>> fetchFavoriteIds();

  Future<void> addFavorite(String recipeId);

  Future<void> removeFavorite(String recipeId);
}

class MockFavoriteRepository implements FavoriteRepository {
  const MockFavoriteRepository();

  @override
  Future<Set<String>> fetchFavoriteIds() async => seedFavoriteRecipeIds;

  @override
  Future<void> addFavorite(String recipeId) async {}

  @override
  Future<void> removeFavorite(String recipeId) async {}
}
