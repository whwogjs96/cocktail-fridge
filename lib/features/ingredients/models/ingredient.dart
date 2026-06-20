enum IngredientCategory {
  spirit,
  liqueur,
  mixer,
  citrus,
  juice,
  syrup,
  dairy,
  garnish,
  other,
}

class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.isAlcoholic,
    this.aliases = const [],
    this.purchasePriority = 0,
  });

  final String id;
  final String name;
  final IngredientCategory category;
  final bool isAlcoholic;
  final List<String> aliases;

  /// Higher values mean this ingredient is broadly useful across home recipes.
  final int purchasePriority;
}
