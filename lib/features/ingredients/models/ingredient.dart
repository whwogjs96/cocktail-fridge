import 'dart:convert';

import '../../../core/catalog/catalog_source.dart';

enum IngredientCategory {
  spirit,
  liqueur,
  vermouth,
  bitters,
  wine,
  mixer,
  citrus,
  juice,
  syrup,
  dairy,
  teaCoffee,
  spice,
  fruit,
  garnish,
  other,
}

extension IngredientCategoryRole on IngredientCategory {
  bool get isLiquor {
    return switch (this) {
      IngredientCategory.spirit ||
      IngredientCategory.liqueur ||
      IngredientCategory.vermouth ||
      IngredientCategory.bitters ||
      IngredientCategory.wine => true,
      IngredientCategory.mixer ||
      IngredientCategory.citrus ||
      IngredientCategory.juice ||
      IngredientCategory.syrup ||
      IngredientCategory.dairy ||
      IngredientCategory.teaCoffee ||
      IngredientCategory.spice ||
      IngredientCategory.fruit ||
      IngredientCategory.garnish ||
      IngredientCategory.other => false,
    };
  }
}

class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.isAlcoholic,
    this.aliases = const [],
    this.purchasePriority = 0,
    this.parentIngredientId,
    this.substituteIngredientIds = const [],
    this.source = CatalogSource.local,
  });

  final String id;
  final String name;
  final IngredientCategory category;
  final bool isAlcoholic;
  final List<String> aliases;

  /// Higher values mean this ingredient is broadly useful across home recipes.
  final int purchasePriority;

  /// Broader catalog item this ingredient belongs to, e.g. `white_rum` -> `rum`.
  final String? parentIngredientId;

  /// Ingredient IDs that can reasonably satisfy this ingredient in recipes.
  final List<String> substituteIngredientIds;
  final CatalogSource source;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'is_alcoholic': isAlcoholic ? 1 : 0,
      'aliases': jsonEncode(aliases),
      'purchase_priority': purchasePriority,
      'parent_ingredient_id': parentIngredientId,
      'substitute_ingredient_ids': jsonEncode(substituteIngredientIds),
      'source': source.dbValue,
    };
  }

  factory Ingredient.fromMap(Map<String, Object?> map) {
    final decoded = jsonDecode(map['aliases'] as String? ?? '[]') as List;
    final decodedSubstitutes =
        jsonDecode(map['substitute_ingredient_ids'] as String? ?? '[]') as List;
    return Ingredient(
      id: map['id'] as String,
      name: map['name'] as String,
      category: IngredientCategory.values.byName(map['category'] as String),
      isAlcoholic: (map['is_alcoholic'] as int) == 1,
      aliases: decoded.cast<String>(),
      purchasePriority: map['purchase_priority'] as int? ?? 0,
      parentIngredientId: map['parent_ingredient_id'] as String?,
      substituteIngredientIds: decodedSubstitutes.cast<String>(),
      source: catalogSourceFromDb(map['source']),
    );
  }
}
