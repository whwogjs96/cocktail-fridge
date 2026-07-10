import 'package:cocktail_fridge/features/ingredients/data/ingredient_repository.dart';
import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeIngredientRepository implements IngredientRepository {
  const _FakeIngredientRepository(this.owned);

  final List<UserIngredient> owned;

  @override
  Future<List<Ingredient>> fetchCatalog() async => const [];

  @override
  Future<List<UserIngredient>> fetchUserIngredients() async => owned;
}

ProviderContainer _containerWith(List<UserIngredient> owned) {
  final container = ProviderContainer(
    overrides: [
      ingredientRepositoryProvider.overrideWithValue(
        _FakeIngredientRepository(owned),
      ),
    ],
  );
  return container;
}

void main() {
  test('updateItem replaces the matching instance only', () async {
    final container = _containerWith(const [
      UserIngredient(
        instanceId: 'a',
        ingredientId: 'gin',
        productName: '시그램 진',
        abv: 40,
      ),
    ]);
    addTearDown(container.dispose);

    await container.read(userIngredientsProvider.future);
    container
        .read(userIngredientsProvider.notifier)
        .updateItem(
          'a',
          const UserIngredient(
            instanceId: 'a',
            ingredientId: 'gin',
            productName: '봄베이 사파이어',
            abv: 47,
          ),
        );

    final list = container.read(userIngredientsProvider).value!;
    expect(list.single.productName, '봄베이 사파이어');
    expect(list.single.abv, 47);
  });

  test('multiple products of the same ingredient can coexist', () async {
    final container = _containerWith(const [
      UserIngredient(instanceId: 'a', ingredientId: 'gin', productName: '시그램 진'),
    ]);
    addTearDown(container.dispose);

    await container.read(userIngredientsProvider.future);
    final notifier = container.read(userIngredientsProvider.notifier);
    notifier.add(
      const UserIngredient(
        instanceId: 'b',
        ingredientId: 'gin',
        productName: '봄베이 사파이어',
      ),
    );

    var list = container.read(userIngredientsProvider).value!;
    expect(list.length, 2);
    expect(list.where((i) => i.ingredientId == 'gin').length, 2);

    // Removing one instance leaves the other.
    notifier.remove('a');
    list = container.read(userIngredientsProvider).value!;
    expect(list.single.instanceId, 'b');
  });

  test('copyWith clears a nullable field with explicit null', () {
    const item = UserIngredient(instanceId: 'a', ingredientId: 'gin', abv: 40);
    final cleared = item.copyWith(abv: null);
    expect(cleared.abv, isNull);
    expect(cleared.ingredientId, 'gin');
  });

  test('copyWith keeps omitted fields unchanged', () {
    const item = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      productName: '시그램 진',
      abv: 40,
    );
    final updated = item.copyWith(productName: '탱커레이');
    expect(updated.productName, '탱커레이');
    expect(updated.abv, 40);
  });
}
