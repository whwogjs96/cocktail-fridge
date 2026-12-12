import '../../ingredients/models/user_ingredient.dart';

class BackupIngredient {
  const BackupIngredient({
    required this.instanceId,
    required this.ingredientId,
    required this.hasPhoto,
    this.productName,
    this.abv,
    this.addedAt,
    this.memo,
  });

  factory BackupIngredient.fromUserIngredient(UserIngredient value) {
    return BackupIngredient(
      instanceId: value.instanceId,
      ingredientId: value.ingredientId,
      productName: value.productName,
      abv: value.abv,
      addedAt: value.addedAt,
      memo: value.memo,
      hasPhoto: value.photoPath != null && value.photoPath!.isNotEmpty,
    );
  }

  factory BackupIngredient.fromJson(Map<String, Object?> json) {
    final addedAt = json['addedAt'] as String?;
    return BackupIngredient(
      instanceId: json['instanceId'] as String,
      ingredientId: json['ingredientId'] as String,
      productName: json['productName'] as String?,
      abv: (json['abv'] as num?)?.toDouble(),
      addedAt: addedAt == null ? null : DateTime.parse(addedAt),
      memo: json['memo'] as String?,
      hasPhoto: json['hasPhoto'] as bool? ?? false,
    );
  }

  final String instanceId;
  final String ingredientId;
  final String? productName;
  final double? abv;
  final DateTime? addedAt;
  final String? memo;
  final bool hasPhoto;

  Map<String, Object?> toJson() => {
    'instanceId': instanceId,
    'ingredientId': ingredientId,
    'productName': productName,
    'abv': abv,
    'addedAt': addedAt?.toIso8601String(),
    'memo': memo,
    'hasPhoto': hasPhoto,
  };

  UserIngredient toUserIngredient({String? photoPath}) => UserIngredient(
    instanceId: instanceId,
    ingredientId: ingredientId,
    productName: productName,
    abv: abv,
    photoPath: photoPath,
    addedAt: addedAt,
    memo: memo,
  );
}

class BackupSnapshot {
  const BackupSnapshot({
    required this.createdAt,
    required this.userIngredients,
    required this.favoriteRecipeIds,
  });

  static const schemaVersion = 1;

  factory BackupSnapshot.fromJson(Map<String, Object?> json) {
    if (json['schemaVersion'] != schemaVersion) {
      throw const FormatException('Unsupported backup schema');
    }
    return BackupSnapshot(
      createdAt: DateTime.parse(json['createdAt'] as String),
      userIngredients: (json['userIngredients'] as List)
          .map(
            (item) => BackupIngredient.fromJson(
              (item as Map).cast<String, Object?>(),
            ),
          )
          .toList(),
      favoriteRecipeIds: (json['favoriteRecipeIds'] as List).cast<String>(),
    );
  }

  final DateTime createdAt;
  final List<BackupIngredient> userIngredients;
  final List<String> favoriteRecipeIds;

  Map<String, Object?> toJson() => {
    'schemaVersion': schemaVersion,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'userIngredients': userIngredients.map((item) => item.toJson()).toList(),
    'favoriteRecipeIds': favoriteRecipeIds,
  };
}

class RemoteBackup {
  const RemoteBackup({required this.snapshot, required this.updatedAt});

  final BackupSnapshot snapshot;
  final DateTime updatedAt;
}
