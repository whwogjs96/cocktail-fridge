import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ingredients/data/ingredient_repository.dart';
import '../../ingredients/models/ingredient.dart';
import '../../ingredients/models/user_ingredient.dart';
import '../data/favorite_repository.dart';
import '../data/recipe_availability_calculator.dart';
import '../data/recipe_repository.dart';
import '../models/recipe.dart';
import '../models/recipe_availability.dart';

/// Repositories. Override these in tests or when the API backend lands.
final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => const MockRecipeRepository(),
);

final ingredientRepositoryProvider = Provider<IngredientRepository>(
  (ref) => const MockIngredientRepository(),
);

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
  (ref) => const MockFavoriteRepository(),
);

final availabilityCalculatorProvider = Provider<RecipeAvailabilityCalculator>(
  (ref) => const RecipeAvailabilityCalculator(),
);

/// Raw catalog and recipe data loaded from repositories.
final recipesProvider = FutureProvider<List<Recipe>>(
  (ref) => ref.watch(recipeRepositoryProvider).fetchRecipes(),
);

final ingredientCatalogProvider = FutureProvider<List<Ingredient>>(
  (ref) => ref.watch(ingredientRepositoryProvider).fetchCatalog(),
);

final ingredientsByIdProvider = FutureProvider<Map<String, Ingredient>>((
  ref,
) async {
  final catalog = await ref.watch(ingredientCatalogProvider.future);
  return {for (final ingredient in catalog) ingredient.id: ingredient};
});

/// Mutable user state: owned ingredients and favorites.
class UserIngredientsNotifier extends AsyncNotifier<List<UserIngredient>> {
  @override
  Future<List<UserIngredient>> build() {
    return ref.watch(ingredientRepositoryProvider).fetchUserIngredients();
  }

  void remove(String ingredientId) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.where((item) => item.ingredientId != ingredientId).toList(),
    );
  }

  void add(UserIngredient ingredient) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([...current, ingredient]);
  }

  /// Replaces the owned item matching [ingredientId] with [updated].
  void updateItem(String ingredientId, UserIngredient updated) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([
      for (final item in current)
        if (item.ingredientId == ingredientId) updated else item,
    ]);
  }
}

final userIngredientsProvider =
    AsyncNotifierProvider<UserIngredientsNotifier, List<UserIngredient>>(
      UserIngredientsNotifier.new,
    );

class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() {
    return ref.watch(favoriteRepositoryProvider).fetchFavoriteIds();
  }

  void toggle(String recipeId) {
    final current = state.value;
    if (current == null) return;
    final next = {...current};
    if (!next.remove(recipeId)) next.add(recipeId);
    state = AsyncData(next);
  }
}

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

/// Derived: availability for every recipe, recomputed when data changes.
final recipeAvailabilityProvider =
    Provider<AsyncValue<List<RecipeAvailability>>>((ref) {
  final recipes = ref.watch(recipesProvider);
  final userIngredients = ref.watch(userIngredientsProvider);
  final favorites = ref.watch(favoritesProvider);
  final calculator = ref.watch(availabilityCalculatorProvider);

  if (recipes.isLoading ||
      userIngredients.isLoading ||
      favorites.isLoading) {
    return const AsyncLoading();
  }

  final error = recipes.error ?? userIngredients.error ?? favorites.error;
  if (error != null) {
    return AsyncError(error, StackTrace.current);
  }

  return AsyncData(
    calculator.availabilityFor(
      recipes: recipes.requireValue,
      userIngredients: userIngredients.requireValue,
      favoriteRecipeIds: favorites.requireValue,
    ),
  );
});
