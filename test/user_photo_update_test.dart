import 'dart:io';

import 'package:cocktail_fridge/features/ingredients/data/ingredient_repository.dart';
import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:cocktail_fridge/shared/utils/user_photo_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 사진을 바꾸거나 지울 때 쓰이지 않는 파일이 저장소에 남으면 안 되고,
/// 반대로 아직 쓰이는 사진을 지워서도 안 된다. 사진은 되돌릴 방법이 없다.
class _Repository implements IngredientRepository {
  _Repository(this.items);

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
    final at = items.indexWhere(
      (item) => item.instanceId == ingredient.instanceId,
    );
    items[at] = ingredient;
  }

  @override
  Future<void> removeUserIngredient(String instanceId) async {
    items.removeWhere((item) => item.instanceId == instanceId);
  }
}

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('suljanggo_photo_update');
  });
  tearDown(() => root.delete(recursive: true));

  Future<String> savePhoto(String name) async {
    final source = File('${root.path}/$name')..writeAsBytesSync([1]);
    return persistUserPhoto(source.path, rootDirectory: root);
  }

  ProviderContainer containerFor(_Repository repository) {
    final container = ProviderContainer(
      overrides: [ingredientRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('사진을 바꾸면 이전 파일이 지워진다', () async {
    final oldPhoto = await savePhoto('old.png');
    final newPhoto = await savePhoto('new.png');
    final stored = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      photoPath: oldPhoto,
    );
    final container = containerFor(_Repository([stored]));
    await container.read(userIngredientsProvider.future);

    await container
        .read(userIngredientsProvider.notifier)
        .updateItem('a', stored.copyWith(photoPath: newPhoto));

    expect(await File(oldPhoto).exists(), isFalse, reason: '이전 사진이 남았다');
    expect(await File(newPhoto).exists(), isTrue);
  });

  test('사진을 제거하면 파일도 지워진다', () async {
    final photo = await savePhoto('photo.png');
    final stored = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      photoPath: photo,
    );
    final container = containerFor(_Repository([stored]));
    await container.read(userIngredientsProvider.future);

    await container
        .read(userIngredientsProvider.notifier)
        .updateItem('a', stored.copyWith(photoPath: null));

    expect(await File(photo).exists(), isFalse);
  });

  test('이름만 바꾸면 사진은 그대로 남는다', () async {
    final photo = await savePhoto('photo.png');
    final stored = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      photoPath: photo,
    );
    final container = containerFor(_Repository([stored]));
    await container.read(userIngredientsProvider.future);

    await container
        .read(userIngredientsProvider.notifier)
        .updateItem('a', stored.copyWith(productName: '탱커레이'));

    expect(await File(photo).exists(), isTrue, reason: '쓰이는 사진을 지웠다');
  });

  test('갤러리 원본은 앱이 지우지 않는다', () async {
    // 사용자가 고른 원본 사진은 앱 저장소 밖에 있다. 여기까지 지우면
    // 사용자의 사진첩에서 사진이 사라진다.
    final outside = File('${root.path}/gallery.png')..writeAsBytesSync([1]);

    await deleteUserPhoto(outside.path);

    expect(await outside.exists(), isTrue);
  });
}
