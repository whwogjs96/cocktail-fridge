import 'package:cocktail_fridge/features/ingredients/data/seed_ingredients.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/data/recipe_availability_calculator.dart';
import 'package:cocktail_fridge/features/recipes/models/abv_range.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_difficulty.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_glass_type.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_method.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = RecipeAvailabilityCalculator();

  final whiteRumRecipe = Recipe(
    id: 'test_daiquiri',
    name: '테스트 다이키리',
    description: '대체 재료 계산 테스트용 레시피',
    imageAssetPath: '',
    difficulty: RecipeDifficulty.easy,
    abv: const AbvRange.exact(14),
    baseIngredientId: 'white_rum',
    glassType: RecipeGlassType.coupe,
    method: RecipeMethod.shake,
    ingredients: const [
      RecipeIngredient(ingredientId: 'white_rum', amountText: '45ml'),
    ],
    steps: const ['흔들어요.'],
  );

  test('allows configured substitutes for a recipe ingredient', () {
    final result = calculator.availabilityFor(
      recipes: [whiteRumRecipe],
      ingredientCatalog: seedIngredients,
      userIngredients: const [
        UserIngredient(instanceId: 'owned-rum', ingredientId: 'rum'),
      ],
      favoriteRecipeIds: const <String>{},
    );

    expect(result.single.canMakeNow, isTrue);
  });

  test('does not allow unconfigured rum variants as exact substitutes', () {
    final result = calculator.availabilityFor(
      recipes: [whiteRumRecipe],
      ingredientCatalog: seedIngredients,
      userIngredients: const [
        UserIngredient(instanceId: 'owned-dark-rum', ingredientId: 'dark_rum'),
      ],
      favoriteRecipeIds: const <String>{},
    );

    expect(result.single.canMakeNow, isFalse);
    expect(result.single.missingRequiredCount, 1);
  });
}
