import 'seed_recipe_state.dart';

/// Source of the user's favorited recipe ids. Swap the mock implementation for
/// an API-backed one once the backend is ready.
abstract interface class FavoriteRepository {
  Future<Set<String>> fetchFavoriteIds();
}

class MockFavoriteRepository implements FavoriteRepository {
  const MockFavoriteRepository();

  @override
  Future<Set<String>> fetchFavoriteIds() async => seedFavoriteRecipeIds;
}
