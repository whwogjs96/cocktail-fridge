import 'dart:convert';

import 'package:http/http.dart' as http;

import '../catalog/catalog_source.dart';
import '../../features/ingredients/models/ingredient.dart';
import '../../features/recipes/models/abv_range.dart';
import '../../features/recipes/models/recipe.dart';
import '../../features/recipes/models/recipe_difficulty.dart';
import '../../features/recipes/models/recipe_glass_type.dart';
import '../../features/recipes/models/recipe_ingredient.dart';
import '../../features/recipes/models/recipe_ingredient_role.dart';
import '../../features/recipes/models/recipe_method.dart';
import 'api_config.dart';

/// Server catalog payload: the master data version plus the full recipe and
/// ingredient lists to replace local copies with.
class CatalogPayload {
  const CatalogPayload({
    required this.version,
    required this.recipes,
    required this.ingredients,
  });

  final int version;
  final List<Recipe> recipes;
  final List<Ingredient> ingredients;
}

/// Thrown when the API is unreachable or returns an unexpected response.
class CatalogApiException implements Exception {
  const CatalogApiException(this.message);
  final String message;
  @override
  String toString() => 'CatalogApiException: $message';
}

/// HTTP client for the read-only catalog API.
class CatalogApi {
  CatalogApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  static const _timeout = Duration(seconds: 10);

  /// Lightweight version poll used on every launch.
  Future<int> fetchVersion() async {
    final body = await _getJson('/version');
    final version = body['version'];
    if (version is! int) {
      throw const CatalogApiException('malformed /version response');
    }
    return version;
  }

  /// Full catalog, pulled only when the server version is ahead of local.
  Future<CatalogPayload> fetchCatalog() async {
    final body = await _getJson('/catalog');
    try {
      final version = body['version'] as int;
      final recipes = (body['recipes'] as List)
          .map((e) => _recipeFromJson(e as Map<String, Object?>))
          .toList();
      final ingredients = (body['ingredients'] as List)
          .map((e) => _ingredientFromJson(e as Map<String, Object?>))
          .toList();
      return CatalogPayload(
        version: version,
        recipes: recipes,
        ingredients: ingredients,
      );
    } catch (e) {
      throw CatalogApiException('malformed /catalog response: $e');
    }
  }

  Future<Map<String, Object?>> _getJson(String path) async {
    final uri = Uri.parse('$_baseUrl$path');
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } catch (e) {
      throw CatalogApiException('request failed: $e');
    }
    if (response.statusCode != 200) {
      throw CatalogApiException('HTTP ${response.statusCode} for $path');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, Object?>;
  }

  void close() => _client.close();
}

Ingredient _ingredientFromJson(Map<String, Object?> json) {
  return Ingredient(
    id: json['id'] as String,
    name: json['name'] as String,
    category: IngredientCategory.values.byName(json['category'] as String),
    isAlcoholic: json['isAlcoholic'] as bool,
    aliases: (json['aliases'] as List).cast<String>(),
    purchasePriority: json['purchasePriority'] as int? ?? 0,
    parentIngredientId: json['parentIngredientId'] as String?,
    substituteIngredientIds:
        (json['substituteIngredientIds'] as List? ?? const []).cast<String>(),
    source: CatalogSource.remote,
  );
}

Recipe _recipeFromJson(Map<String, Object?> json) {
  return Recipe(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    // Server field is `imageUrl`; the app stores it in `imageAssetPath`.
    imageAssetPath: json['imageUrl'] as String? ?? '',
    difficulty: RecipeDifficulty.values.byName(json['difficulty'] as String),
    abv: _abvFromJson(json),
    baseIngredientId: json['baseIngredientId'] as String,
    glassType: RecipeGlassType.values.byName(json['glassType'] as String),
    method: RecipeMethod.values.byName(json['method'] as String),
    ingredients: (json['ingredients'] as List)
        .map((e) => _recipeIngredientFromJson(e as Map<String, Object?>))
        .toList(),
    steps: (json['steps'] as List).cast<String>(),
    tags: (json['tags'] as List).cast<String>(),
    flavorTags: (json['flavorTags'] as List).cast<String>(),
    occasionTags: (json['occasionTags'] as List).cast<String>(),
    source: CatalogSource.remote,
  );
}

RecipeIngredient _recipeIngredientFromJson(Map<String, Object?> json) {
  return RecipeIngredient(
    ingredientId: json['ingredientId'] as String,
    amountText: json['amountText'] as String,
    role: RecipeIngredientRole.values.byName(json['role'] as String),
  );
}

/// Reads the server's ABV pair. Both bounds are required; a recipe with one
/// agreed figure sends the same number twice.
AbvRange _abvFromJson(Map<String, Object?> json) {
  return AbvRange(
    (json['alcoholByVolumeMin'] as num).toDouble(),
    (json['alcoholByVolumeMax'] as num).toDouble(),
  );
}
