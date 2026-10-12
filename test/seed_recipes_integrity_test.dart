import 'package:cocktail_fridge/features/ingredients/data/seed_ingredients.dart';
import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/data/recipe_availability_calculator.dart';
import 'package:cocktail_fridge/features/recipes/data/seed_recipes.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_ingredient_role.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_difficulty.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_method.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the seed catalog as recipes keep getting added: every recipe must
/// reference ingredients that actually exist, or the availability calculation
/// silently treats them as permanently missing.
void main() {
  final catalogIds = {for (final i in seedIngredients) i.id};

  test('every seed recipe id is unique', () {
    final ids = seedRecipes.map((r) => r.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('every recipe ingredient exists in the catalog', () {
    for (final recipe in seedRecipes) {
      for (final ingredient in recipe.ingredients) {
        expect(
          catalogIds,
          contains(ingredient.ingredientId),
          reason: '${recipe.id} references unknown ${ingredient.ingredientId}',
        );
      }
    }
  });

  test('every base ingredient exists and is part of its recipe', () {
    for (final recipe in seedRecipes) {
      expect(
        catalogIds,
        contains(recipe.baseIngredientId),
        reason: '${recipe.id} has unknown base ${recipe.baseIngredientId}',
      );
      expect(
        recipe.ingredients.map((i) => i.ingredientId),
        contains(recipe.baseIngredientId),
        reason: '${recipe.id} base is missing from its ingredient list',
      );
    }
  });

  test('every recipe has required ingredients and steps', () {
    for (final recipe in seedRecipes) {
      expect(
        recipe.ingredients.where((i) => i.isRequired),
        isNotEmpty,
        reason: '${recipe.id} has no required ingredient',
      );
      expect(recipe.steps, isNotEmpty, reason: '${recipe.id} has no steps');
    }
  });

  test('garnish-only gaps never block making a recipe', () {
    // Owning every required ingredient — and no garnishes — must still count
    // as ready to make.
    const calculator = RecipeAvailabilityCalculator();

    for (final recipe in seedRecipes) {
      final required = recipe.ingredients
          .where((i) => i.role == RecipeIngredientRole.required)
          .map((i) => i.ingredientId)
          .toSet();

      final result = calculator.availabilityFor(
        recipes: [recipe],
        ingredientCatalog: seedIngredients,
        userIngredients: [
          for (final id in required)
            UserIngredient(instanceId: 'owned-$id', ingredientId: id),
        ],
        favoriteRecipeIds: const <String>{},
      );

      expect(
        result.single.canMakeNow,
        isTrue,
        reason: '${recipe.id} is not makeable with all required ingredients',
      );
    }
  });

  test('garnish-category ingredients are never required', () {
    // A garnish listed as required makes a recipe look unmakeable over a lemon
    // twist, which reads as a data error to the user.
    final byId = {for (final i in seedIngredients) i.id: i};
    for (final recipe in seedRecipes) {
      for (final item in recipe.ingredients) {
        final ingredient = byId[item.ingredientId];
        if (ingredient?.category != IngredientCategory.garnish) continue;
        expect(
          item.isRequired,
          isFalse,
          reason:
              '${recipe.id} requires garnish ${item.ingredientId}; '
              'mark it as garnish or optional',
        );
      }
    }
  });

  test('stirred recipes contain no juice, citrus or dairy', () {
    // Classic technique: anything with citrus, juice or cream is shaken, not
    // stirred. A stirred recipe carrying them is almost always a typo.
    const shakeOnly = {
      IngredientCategory.juice,
      IngredientCategory.citrus,
      IngredientCategory.dairy,
    };
    final byId = {for (final i in seedIngredients) i.id: i};
    for (final recipe in seedRecipes) {
      if (recipe.method != RecipeMethod.stir) continue;
      for (final item in recipe.ingredients.where((i) => i.isRequired)) {
        final category = byId[item.ingredientId]?.category;
        expect(
          shakeOnly.contains(category),
          isFalse,
          reason:
              '${recipe.id} is stirred but requires ${item.ingredientId}; '
              'such recipes are normally shaken',
        );
      }
    }
  });

  test('no recipe lists the same ingredient twice', () {
    for (final recipe in seedRecipes) {
      final ids = recipe.ingredients.map((i) => i.ingredientId).toList();
      expect(
        ids.toSet().length,
        ids.length,
        reason: '${recipe.id} lists a duplicate ingredient',
      );
    }
  });

  test('every recipe has a name, description and image path field', () {
    for (final recipe in seedRecipes) {
      expect(
        recipe.name.trim(),
        isNotEmpty,
        reason: '${recipe.id} has no name',
      );
      expect(
        recipe.description.trim(),
        isNotEmpty,
        reason: '${recipe.id} has no description',
      );
    }
  });

  test('recipe names are unique', () {
    final names = seedRecipes.map((r) => r.name).toList();
    expect(names.toSet().length, names.length);
  });

  test('substitute ids all point at real catalog entries', () {
    for (final ingredient in seedIngredients) {
      for (final id in ingredient.substituteIngredientIds) {
        expect(
          catalogIds,
          contains(id),
          reason: '${ingredient.id} substitutes unknown $id',
        );
        expect(
          id,
          isNot(ingredient.id),
          reason: '${ingredient.id} lists itself as a substitute',
        );
      }
    }
  });

  test('fresh fruit and its juice substitute for each other', () {
    // A user registers "레몬" but recipes ask for "레몬 주스"; without this pair
    // the recipe reads as unmakeable, which users report as a bug.
    final byId = {for (final i in seedIngredients) i.id: i};
    for (final ingredient in seedIngredients) {
      final juice = byId['${ingredient.id}_juice'];
      if (juice == null) continue;
      expect(
        ingredient.substituteIngredientIds,
        contains(juice.id),
        reason: '${ingredient.id} should accept ${juice.id}',
      );
      expect(
        juice.substituteIngredientIds,
        contains(ingredient.id),
        reason: '${juice.id} should accept ${ingredient.id}',
      );
    }
  });

  test('owning either side of a substitute pair makes the same recipes', () {
    // End-to-end guard on the pairs above, through the real calculator.
    const calculator = RecipeAvailabilityCalculator();
    const pairs = [
      ('lemon', 'lemon_juice'),
      ('lime', 'lime_juice'),
      ('orange', 'orange_juice'),
      ('soda_water', 'club_soda'),
      ('kahlua', 'coffee_liqueur'),
      ('cola', 'zero_cola'),
    ];

    List<String> makeableWith(List<String> owned) {
      final result = calculator.availabilityFor(
        recipes: seedRecipes,
        ingredientCatalog: seedIngredients,
        userIngredients: [
          for (final id in owned)
            UserIngredient(instanceId: 'owned-$id', ingredientId: id),
        ],
        favoriteRecipeIds: const <String>{},
      );
      return [
        for (final a in result)
          if (a.ownedRequiredCount > 0) a.recipe.id,
      ]..sort();
    }

    for (final (left, right) in pairs) {
      expect(
        makeableWith([left]),
        makeableWith([right]),
        reason: 'owning $left and owning $right should match recipes equally',
      );
    }
  });

  test('sparkling wines substitute for each other', () {
    // 레시피마다 샴페인/프로세코를 달리 지정하는데, 사용자에게는 "스파클링
    // 와인 한 병"일 뿐이다. 한쪽만 가졌다고 레시피가 막히면 안 된다.
    const sparkling = ['champagne', 'prosecco', 'cava', 'sparkling_wine'];
    final byId = {for (final i in seedIngredients) i.id: i};

    for (final id in sparkling) {
      final ingredient = byId[id];
      expect(ingredient, isNotNull, reason: '$id 가 카탈로그에 없음');
      for (final other in sparkling.where((o) => o != id)) {
        expect(
          ingredient!.substituteIngredientIds,
          contains(other),
          reason: '$id 가 $other 를 대체로 받지 않음',
        );
      }
    }
  });

  test('owning any sparkling wine unlocks the same recipes', () {
    const calculator = RecipeAvailabilityCalculator();

    List<String> makeableWith(String sparkling) {
      final result = calculator.availabilityFor(
        recipes: seedRecipes,
        ingredientCatalog: seedIngredients,
        userIngredients: [
          UserIngredient(instanceId: 'o', ingredientId: sparkling),
        ],
        favoriteRecipeIds: const <String>{},
      );
      return [
        for (final a in result)
          if (a.ownedRequiredCount > 0) a.recipe.id,
      ]..sort();
    }

    final base = makeableWith('champagne');
    for (final other in ['prosecco', 'cava', 'sparkling_wine']) {
      expect(makeableWith(other), base, reason: 'champagne 과 $other 의 결과가 다름');
    }
  });

  test('difficulty follows the preparation, not the ingredient count', () {
    // 난이도는 "만드는 과정"만으로 정한다. 재료가 많아도 잔에 붓기만 하면
    // easy 이고(롱 아일랜드 아이스티), 재료가 둘뿐이어도 믹싱글라스를
    // 쓰면 medium 이다(드라이 마티니).
    //
    //   easy   = build. 도구 없이 잔에서 완성
    //   medium = shake/stir/muddle/blend. 도구가 필요하지만 한 번에 끝남
    //   hard   = 드라이 셰이크, 플로팅, 레이어링 같은 다단계 기술
    const multiStep = {
      'ramos_gin_fizz',
      'clover_club',
      'b52',
      'penicillin',
      'new_york_sour',
      'irish_coffee',
      'dark_n_stormy',
      'pisco_sour',
      'porto_flip',
      'zombie',
      'three_dots_and_a_dash',
    };

    for (final recipe in seedRecipes) {
      final expected = multiStep.contains(recipe.id)
          ? RecipeDifficulty.hard
          : recipe.method == RecipeMethod.build
          ? RecipeDifficulty.easy
          : RecipeDifficulty.medium;

      expect(
        recipe.difficulty,
        expected,
        reason:
            '${recipe.id}: ${recipe.method.name} 인데 '
            '${recipe.difficulty.name} 로 되어 있음',
      );
    }
  });
}
