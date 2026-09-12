import '../../ingredients/models/ingredient.dart';
import '../../ingredients/models/user_ingredient.dart';
import '../models/recipe.dart';
import '../models/recipe_availability.dart';
import '../models/recipe_difficulty.dart';
import '../models/recipe_filter.dart';
import '../models/recipe_ingredient.dart';
import '../models/recipe_sort.dart';

class RecipeAvailabilityCalculator {
  const RecipeAvailabilityCalculator({this.almostReadyMissingLimit = 2});

  final int almostReadyMissingLimit;

  List<RecipeAvailability> availabilityFor({
    required List<Recipe> recipes,
    required List<Ingredient> ingredientCatalog,
    required List<UserIngredient> userIngredients,
    required Set<String> favoriteRecipeIds,
  }) {
    final ownedIngredientIds = userIngredients
        .map((ingredient) => ingredient.ingredientId)
        .toSet();
    final acceptableIngredientIdsById = _acceptableIngredientIdsById(
      ingredientCatalog,
    );

    return [
      for (final recipe in recipes)
        _availabilityFor(
          recipe: recipe,
          ownedIngredientIds: ownedIngredientIds,
          acceptableIngredientIdsById: acceptableIngredientIdsById,
          favoriteRecipeIds: favoriteRecipeIds,
        ),
    ]..sort(_compareRecommended);
  }

  List<RecipeAvailability> applyFilter({
    required List<RecipeAvailability> recipes,
    required RecipeFilter filter,
  }) {
    final filtered = recipes.where((recipe) {
      return switch (filter) {
        RecipeFilter.all => true,
        RecipeFilter.readyNow => recipe.canMakeNow,
        RecipeFilter.almostReady =>
          !recipe.canMakeNow &&
              recipe.hasAnyOwnedRequiredIngredient &&
              recipe.missingRequiredCount <= almostReadyMissingLimit,
      };
    }).toList();

    if (filter == RecipeFilter.almostReady) {
      filtered.sort(_compareAlmostReady);
      return filtered;
    }

    filtered.sort(_compareRecommended);
    return filtered;
  }

  List<RecipeAvailability> applySort({
    required List<RecipeAvailability> recipes,
    required RecipeSort sort,
  }) {
    final sorted = [...recipes];
    switch (sort) {
      case RecipeSort.name:
        sorted.sort(
          (left, right) => left.recipe.name.compareTo(right.recipe.name),
        );
      case RecipeSort.owned:
        sorted.sort(
          (left, right) => _compareBy([
            right.ownedRequiredCount.compareTo(left.ownedRequiredCount),
            left.missingRequiredCount.compareTo(right.missingRequiredCount),
            left.recipe.name.compareTo(right.recipe.name),
          ]),
        );
      case RecipeSort.abvDesc:
        sorted.sort(
          (left, right) => _compareBy([
            right.recipe.alcoholByVolume.compareTo(left.recipe.alcoholByVolume),
            left.recipe.name.compareTo(right.recipe.name),
          ]),
        );
      case RecipeSort.abvAsc:
        sorted.sort(
          (left, right) => _compareBy([
            left.recipe.alcoholByVolume.compareTo(right.recipe.alcoholByVolume),
            left.recipe.name.compareTo(right.recipe.name),
          ]),
        );
    }
    return sorted;
  }

  RecipeAvailability _availabilityFor({
    required Recipe recipe,
    required Set<String> ownedIngredientIds,
    required Map<String, Set<String>> acceptableIngredientIdsById,
    required Set<String> favoriteRecipeIds,
  }) {
    final ownedIngredients = <RecipeIngredient>[];
    final missingIngredients = <RecipeIngredient>[];

    for (final ingredient in recipe.ingredients) {
      final acceptableIngredientIds =
          acceptableIngredientIdsById[ingredient.ingredientId] ??
          {ingredient.ingredientId};
      if (ownedIngredientIds.intersection(acceptableIngredientIds).isNotEmpty) {
        ownedIngredients.add(ingredient);
      } else {
        missingIngredients.add(ingredient);
      }
    }

    return RecipeAvailability(
      recipe: recipe,
      ownedIngredients: ownedIngredients,
      missingIngredients: missingIngredients,
      isFavorite: favoriteRecipeIds.contains(recipe.id),
    );
  }

  int _compareAlmostReady(RecipeAvailability left, RecipeAvailability right) {
    return _compareBy([
      left.missingRequiredCount.compareTo(right.missingRequiredCount),
      left.recipe.difficulty.compareToDifficulty(right.recipe.difficulty),
      left.recipe.alcoholByVolume.compareTo(right.recipe.alcoholByVolume),
      left.recipe.name.compareTo(right.recipe.name),
    ]);
  }

  int _compareRecommended(RecipeAvailability left, RecipeAvailability right) {
    return _compareBy([
      _boolOrder(right.canMakeNow).compareTo(_boolOrder(left.canMakeNow)),
      left.missingRequiredCount.compareTo(right.missingRequiredCount),
      left.recipe.difficulty.compareToDifficulty(right.recipe.difficulty),
      left.recipe.alcoholByVolume.compareTo(right.recipe.alcoholByVolume),
      left.recipe.name.compareTo(right.recipe.name),
    ]);
  }

  int _compareBy(List<int> comparisons) {
    for (final comparison in comparisons) {
      if (comparison != 0) {
        return comparison;
      }
    }

    return 0;
  }

  int _boolOrder(bool value) => value ? 1 : 0;

  Map<String, Set<String>> _acceptableIngredientIdsById(
    List<Ingredient> ingredientCatalog,
  ) {
    return {
      for (final ingredient in ingredientCatalog)
        ingredient.id: {ingredient.id, ...ingredient.substituteIngredientIds},
    };
  }
}

extension on RecipeDifficulty {
  int compareToDifficulty(RecipeDifficulty other) {
    return sortOrder.compareTo(other.sortOrder);
  }
}
