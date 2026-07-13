class UserIngredient {
  const UserIngredient({
    required this.instanceId,
    required this.ingredientId,
    this.productName,
    this.abv,
    this.photoPath,
    this.addedAt,
    this.memo,
  });

  /// Unique id for this specific owned bottle. Lets the user own multiple
  /// products of the same catalog ingredient (e.g. two different gins).
  final String instanceId;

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

  Map<String, Object?> toMap() {
    return {
      'instance_id': instanceId,
      'ingredient_id': ingredientId,
      'product_name': productName,
      'abv': abv,
      'photo_path': photoPath,
      'added_at': addedAt?.toIso8601String(),
      'memo': memo,
    };
  }

  factory UserIngredient.fromMap(Map<String, Object?> map) {
    final addedAtRaw = map['added_at'] as String?;
    return UserIngredient(
      instanceId: map['instance_id'] as String,
      ingredientId: map['ingredient_id'] as String,
      productName: map['product_name'] as String?,
      abv: (map['abv'] as num?)?.toDouble(),
      photoPath: map['photo_path'] as String?,
      addedAt: addedAtRaw == null ? null : DateTime.parse(addedAtRaw),
      memo: map['memo'] as String?,
    );
  }

  static const _unset = Object();

  /// Returns a copy with the given fields replaced. Nullable fields accept an
  /// explicit `null` to clear them; omitting an argument keeps the current
  /// value.
  UserIngredient copyWith({
    String? instanceId,
    String? ingredientId,
    Object? productName = _unset,
    Object? abv = _unset,
    Object? photoPath = _unset,
    Object? addedAt = _unset,
    Object? memo = _unset,
  }) {
    return UserIngredient(
      instanceId: instanceId ?? this.instanceId,
      ingredientId: ingredientId ?? this.ingredientId,
      productName: productName == _unset
          ? this.productName
          : productName as String?,
      abv: abv == _unset ? this.abv : abv as double?,
      photoPath: photoPath == _unset ? this.photoPath : photoPath as String?,
      addedAt: addedAt == _unset ? this.addedAt : addedAt as DateTime?,
      memo: memo == _unset ? this.memo : memo as String?,
    );
  }
}
