import 'dart:io';

import 'package:cocktail_fridge/features/ingredients/data/ingredient_repository.dart';
import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/data/favorite_repository.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:cocktail_fridge/shared/utils/user_photo_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 저장이 항상 실패하는 저장소. 디스크가 가득 찼거나 DB 파일이 잠긴 상황을
/// 대신한다.
class _FailingIngredientRepository implements IngredientRepository {
  _FailingIngredientRepository(this.items);

  final List<UserIngredient> items;

  @override
  Future<List<Ingredient>> fetchCatalog() async => const [];

  @override
  Future<List<UserIngredient>> fetchUserIngredients() async => List.of(items);

  @override
  Future<void> addUserIngredient(UserIngredient ingredient) async {
    throw const FileSystemException('disk full');
  }

  @override
  Future<void> updateUserIngredient(UserIngredient ingredient) async {
    throw const FileSystemException('disk full');
  }

  @override
  Future<void> removeUserIngredient(String instanceId) async {
    throw const FileSystemException('disk full');
  }
}

class _FailingFavoriteRepository implements FavoriteRepository {
  _FailingFavoriteRepository(this.ids);

  final Set<String> ids;

  @override
  Future<Set<String>> fetchFavoriteIds() async => Set.of(ids);

  @override
  Future<void> addFavorite(String recipeId) async {
    throw const FileSystemException('disk full');
  }

  @override
  Future<void> removeFavorite(String recipeId) async {
    throw const FileSystemException('disk full');
  }
}

/// 화면을 먼저 바꾸고 나중에 저장하는 낙관적 업데이트를 쓰고 있다. 저장이
/// 실패하면 화면을 되돌려야 한다. 되돌리지 않으면 사용자는 저장된 줄 알지만
/// 앱을 다시 켰을 때 사라져 있다.
void main() {
  const stored = UserIngredient(
    instanceId: 'a',
    ingredientId: 'gin',
    productName: '봄베이',
  );

  ProviderContainer containerWith({
    IngredientRepository? ingredients,
    FavoriteRepository? favorites,
  }) {
    final container = ProviderContainer(
      overrides: [
        if (ingredients != null)
          ingredientRepositoryProvider.overrideWithValue(ingredients),
        if (favorites != null)
          favoriteRepositoryProvider.overrideWithValue(favorites),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('추가가 실패하면 목록에서 다시 빠진다', () async {
    final repository = _FailingIngredientRepository([]);
    final container = containerWith(ingredients: repository);
    await container.read(userIngredientsProvider.future);

    await expectLater(
      container.read(userIngredientsProvider.notifier).add(stored),
      throwsA(isA<FileSystemException>()),
    );

    expect(container.read(userIngredientsProvider).value, isEmpty);
  });

  test('삭제가 실패하면 목록에 그대로 남는다', () async {
    final repository = _FailingIngredientRepository([stored]);
    final container = containerWith(ingredients: repository);
    await container.read(userIngredientsProvider.future);

    await expectLater(
      container.read(userIngredientsProvider.notifier).remove('a'),
      throwsA(isA<FileSystemException>()),
    );

    expect(container.read(userIngredientsProvider).value, [stored]);
  });

  test('수정이 실패하면 이전 값으로 돌아간다', () async {
    final repository = _FailingIngredientRepository([stored]);
    final container = containerWith(ingredients: repository);
    await container.read(userIngredientsProvider.future);

    await expectLater(
      container
          .read(userIngredientsProvider.notifier)
          .updateItem('a', stored.copyWith(productName: '탱커레이')),
      throwsA(isA<FileSystemException>()),
    );

    final value = container.read(userIngredientsProvider).value;
    expect(value?.single.productName, '봄베이');
  });

  test('좋아요 저장이 실패하면 눌리기 전으로 돌아간다', () async {
    final repository = _FailingFavoriteRepository({});
    final container = containerWith(favorites: repository);
    await container.read(favoritesProvider.future);

    await expectLater(
      container.read(favoritesProvider.notifier).toggle('gin_tonic'),
      throwsA(isA<FileSystemException>()),
    );

    expect(container.read(favoritesProvider).value, isEmpty);
  });

  test('좋아요 해제가 실패하면 다시 눌린 상태로 돌아간다', () async {
    final repository = _FailingFavoriteRepository({'gin_tonic'});
    final container = containerWith(favorites: repository);
    await container.read(favoritesProvider.future);

    await expectLater(
      container.read(favoritesProvider.notifier).toggle('gin_tonic'),
      throwsA(isA<FileSystemException>()),
    );

    expect(container.read(favoritesProvider).value, {'gin_tonic'});
  });

  test('삭제가 실패하면 사진 파일도 지우지 않는다', () async {
    // 목록에 남아 있는 술의 사진을 없애면 되돌릴 방법이 없다.
    final root = await Directory.systemTemp.createTemp('suljanggo_rollback');
    addTearDown(() => root.delete(recursive: true));
    final source = File('${root.path}/picked.png')..writeAsBytesSync([1]);
    final photoPath = await persistUserPhoto(source.path, rootDirectory: root);

    final repository = _FailingIngredientRepository([
      stored.copyWith(photoPath: photoPath),
    ]);
    final container = containerWith(ingredients: repository);
    await container.read(userIngredientsProvider.future);

    await expectLater(
      container.read(userIngredientsProvider.notifier).remove('a'),
      throwsA(isA<FileSystemException>()),
    );

    expect(await File(photoPath).exists(), isTrue);
  });
}
