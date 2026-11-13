import 'dart:io';

import 'package:cocktail_fridge/features/ingredients/data/ingredient_repository.dart';
import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:cocktail_fridge/shared/utils/user_photo_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 보유 술 목록만 들고 있는 저장소. 사진 정리가 실제로 일어나는지 보려는
/// 테스트이므로 DB 대신 메모리에 담는다.
class _InMemoryIngredientRepository implements IngredientRepository {
  _InMemoryIngredientRepository(this.items);

  final List<UserIngredient> items;

  @override
  Future<List<Ingredient>> fetchCatalog() async => const [];

  @override
  Future<List<UserIngredient>> fetchUserIngredients() async => List.of(items);

  @override
  Future<void> addUserIngredient(UserIngredient ingredient) async {
    items.add(ingredient);
  }

  @override
  Future<void> updateUserIngredient(UserIngredient ingredient) async {
    final index = items.indexWhere(
      (item) => item.instanceId == ingredient.instanceId,
    );
    if (index != -1) items[index] = ingredient;
  }

  @override
  Future<void> removeUserIngredient(String instanceId) async {
    items.removeWhere((item) => item.instanceId == instanceId);
  }
}

/// 술을 지우거나 사진을 바꿀 때 앱 소유 저장소에 복사해둔 파일이 남지 않아야
/// 한다. 남으면 쓰지 않는 사진이 계속 쌓인다.
void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('suljanggo_photo_cleanup');
  });

  tearDown(() => root.delete(recursive: true));

  Future<String> savePhoto(String name) async {
    final source = File('${root.path}/$name')..writeAsBytesSync([1, 2, 3]);
    return persistUserPhoto(source.path, rootDirectory: root);
  }

  ProviderContainer containerWith(IngredientRepository repository) {
    final container = ProviderContainer(
      overrides: [ingredientRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('술을 지우면 그 술의 사진 파일도 지워진다', () async {
    final photoPath = await savePhoto('picked.png');
    final repository = _InMemoryIngredientRepository([
      UserIngredient(
        instanceId: 'a',
        ingredientId: 'gin',
        photoPath: photoPath,
      ),
    ]);
    final container = containerWith(repository);

    await container.read(userIngredientsProvider.future);
    await container.read(userIngredientsProvider.notifier).remove('a');

    expect(await File(photoPath).exists(), isFalse);
  });

  test('사진을 바꾸면 이전 파일만 지워지고 새 파일은 남는다', () async {
    final oldPath = await savePhoto('old.png');
    final newPath = await savePhoto('new.png');
    const stored = UserIngredient(instanceId: 'a', ingredientId: 'gin');
    final repository = _InMemoryIngredientRepository([
      stored.copyWith(photoPath: oldPath),
    ]);
    final container = containerWith(repository);

    await container.read(userIngredientsProvider.future);
    await container
        .read(userIngredientsProvider.notifier)
        .updateItem('a', stored.copyWith(photoPath: newPath));

    expect(await File(oldPath).exists(), isFalse);
    expect(await File(newPath).exists(), isTrue);
  });

  test('사진 외의 항목만 고치면 사진은 그대로 남는다', () async {
    final photoPath = await savePhoto('keep.png');
    final stored = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      photoPath: photoPath,
    );
    final repository = _InMemoryIngredientRepository([stored]);
    final container = containerWith(repository);

    await container.read(userIngredientsProvider.future);
    await container
        .read(userIngredientsProvider.notifier)
        .updateItem('a', stored.copyWith(productName: '탱커레이'));

    expect(await File(photoPath).exists(), isTrue);
  });

  test('사진이 없는 술을 지워도 문제없이 끝난다', () async {
    final repository = _InMemoryIngredientRepository([
      const UserIngredient(instanceId: 'a', ingredientId: 'gin'),
    ]);
    final container = containerWith(repository);

    await container.read(userIngredientsProvider.future);
    await container.read(userIngredientsProvider.notifier).remove('a');

    expect(repository.items, isEmpty);
  });

  test('사진을 지우기로 하면 파일도 함께 사라진다', () async {
    // 수정 다이얼로그에서 사진을 제거하면 photoPath 가 null 로 돌아온다.
    final photoPath = await savePhoto('remove.png');
    final stored = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      photoPath: photoPath,
    );
    final repository = _InMemoryIngredientRepository([stored]);
    final container = containerWith(repository);

    await container.read(userIngredientsProvider.future);
    await container
        .read(userIngredientsProvider.notifier)
        .updateItem('a', stored.copyWith(photoPath: null));

    expect(await File(photoPath).exists(), isFalse);
    expect(repository.items.single.photoPath, isNull);
  });
}
