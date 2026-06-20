class UserIngredient {
  const UserIngredient({required this.ingredientId, this.addedAt, this.memo});

  final String ingredientId;
  final DateTime? addedAt;
  final String? memo;
}
