import '../../../core/catalog/catalog_source.dart';
import 'abv_range.dart';
import 'recipe_difficulty.dart';
import 'recipe_glass_type.dart';
import 'recipe_ingredient.dart';
import 'recipe_method.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.imageAssetPath,
    required this.difficulty,
    required this.abv,
    required this.baseIngredientId,
    required this.glassType,
    required this.method,
    required this.ingredients,
    required this.steps,
    this.tags = const [],
    this.flavorTags = const [],
    this.occasionTags = const [],
    this.source = CatalogSource.local,
  });

  final String id;
  final String name;
  final String description;
  final String imageAssetPath;
  final RecipeDifficulty difficulty;

  /// Estimated alcohol by volume of the finished cocktail, as a range.
  final AbvRange abv;

  final String baseIngredientId;
  final RecipeGlassType glassType;
  final RecipeMethod method;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final List<String> tags;
  final List<String> flavorTags;
  final List<String> occasionTags;
  final CatalogSource source;

  /// The core recipe row (child tables — ingredients/steps/tags — are stored
  /// and read separately).
  Map<String, Object?> toRow() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_asset_path': imageAssetPath,
      'difficulty': difficulty.name,
      ...abv.toRow(),
      'base_ingredient_id': baseIngredientId,
      'glass_type': glassType.name,
      'method': method.name,
      'source': source.dbValue,
    };
  }

  /// Builds a Recipe from its core row plus the already-fetched child rows.
  factory Recipe.fromRow(
    Map<String, Object?> row, {
    required List<RecipeIngredient> ingredients,
    required List<String> steps,
    required List<String> tags,
    required List<String> flavorTags,
    required List<String> occasionTags,
  }) {
    return Recipe(
      id: row['id'] as String,
      name: row['name'] as String,
      description: row['description'] as String,
      imageAssetPath: row['image_asset_path'] as String,
      difficulty: RecipeDifficulty.values.byName(row['difficulty'] as String),
      abv: AbvRange.fromRow(
        row['alcohol_by_volume_min'],
        row['alcohol_by_volume_max'],
      ),
      baseIngredientId: row['base_ingredient_id'] as String,
      glassType: RecipeGlassType.values.byName(row['glass_type'] as String),
      method: RecipeMethod.values.byName(row['method'] as String),
      ingredients: ingredients,
      steps: steps,
      tags: tags,
      flavorTags: flavorTags,
      occasionTags: occasionTags,
      source: catalogSourceFromDb(row['source']),
    );
  }
}
