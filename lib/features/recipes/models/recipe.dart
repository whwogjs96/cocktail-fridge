import 'recipe_difficulty.dart';
import 'recipe_ingredient.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.imageAssetPath,
    required this.difficulty,
    required this.alcoholByVolume,
    required this.baseIngredientId,
    required this.ingredients,
    required this.steps,
    this.tags = const [],
    this.flavorTags = const [],
    this.occasionTags = const [],
  });

  final String id;
  final String name;
  final String description;
  final String imageAssetPath;
  final RecipeDifficulty difficulty;

  /// Estimated alcohol by volume of the finished cocktail.
  final double alcoholByVolume;

  final String baseIngredientId;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final List<String> tags;
  final List<String> flavorTags;
  final List<String> occasionTags;
}
