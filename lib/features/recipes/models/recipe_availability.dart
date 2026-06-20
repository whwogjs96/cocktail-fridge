import '../../ingredients/models/ingredient.dart';
import 'recipe.dart';
import 'recipe_ingredient.dart';

class RecipeAvailability {
  const RecipeAvailability({
    required this.recipe,
    required this.ownedIngredients,
    required this.missingIngredients,
    required this.isFavorite,
  });

  final Recipe recipe;
  final List<RecipeIngredient> ownedIngredients;
  final List<RecipeIngredient> missingIngredients;
  final bool isFavorite;

  List<RecipeIngredient> get ownedRequiredIngredients {
    return ownedIngredients
        .where((ingredient) => ingredient.isRequired)
        .toList();
  }

  List<RecipeIngredient> get missingRequiredIngredients {
    return missingIngredients
        .where((ingredient) => ingredient.isRequired)
        .toList();
  }

  int get ownedRequiredCount => ownedRequiredIngredients.length;

  int get missingRequiredCount => missingRequiredIngredients.length;

  bool get canMakeNow => missingRequiredCount == 0;

  bool get hasAnyOwnedRequiredIngredient => ownedRequiredCount > 0;

  List<Ingredient> ownedIngredientDetails(
    Map<String, Ingredient> ingredientsById,
  ) {
    return _detailsFor(ownedIngredients, ingredientsById);
  }

  List<Ingredient> missingIngredientDetails(
    Map<String, Ingredient> ingredientsById,
  ) {
    return _detailsFor(missingIngredients, ingredientsById);
  }

  List<Ingredient> _detailsFor(
    List<RecipeIngredient> recipeIngredients,
    Map<String, Ingredient> ingredientsById,
  ) {
    return [
      for (final recipeIngredient in recipeIngredients)
        if (ingredientsById[recipeIngredient.ingredientId] != null)
          ingredientsById[recipeIngredient.ingredientId]!,
    ];
  }
}
