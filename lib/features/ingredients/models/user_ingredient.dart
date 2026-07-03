class UserIngredient {
  const UserIngredient({
    required this.ingredientId,
    this.productName,
    this.abv,
    this.photoPath,
    this.addedAt,
    this.memo,
  });

  /// Catalog ingredient this owned item maps to (e.g. 'gin'). Drives recipe
  /// matching and the displayed category.
  final String ingredientId;

  /// Actual product/brand name the user owns, e.g. '시그램 진'. Null falls back
  /// to the catalog ingredient name.
  final String? productName;

  /// Alcohol by volume of the owned bottle, in percent.
  final double? abv;

  /// Local path to a user-taken photo of the bottle.
  final String? photoPath;

  final DateTime? addedAt;
  final String? memo;
}
