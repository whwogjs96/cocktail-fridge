import 'recipe_ingredient_role.dart';

class RecipeIngredient {
  const RecipeIngredient({
    required this.ingredientId,
    required this.amountText,
    this.role = RecipeIngredientRole.required,
  });

  final String ingredientId;
  final String amountText;
  final RecipeIngredientRole role;

  bool get isRequired => role == RecipeIngredientRole.required;
}
