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

  Map<String, Object?> toMap(String recipeId, int position) {
    return {
      'recipe_id': recipeId,
      'ingredient_id': ingredientId,
      'amount_text': amountText,
      'role': role.name,
      'position': position,
    };
  }

  factory RecipeIngredient.fromMap(Map<String, Object?> map) {
    return RecipeIngredient(
      ingredientId: map['ingredient_id'] as String,
      amountText: map['amount_text'] as String,
      role: RecipeIngredientRole.values.byName(map['role'] as String),
    );
  }
}
