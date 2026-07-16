import 'package:cocktail_fridge/features/recipes/data/favorite_repository.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFavoriteRepository implements FavoriteRepository {
  _FakeFavoriteRepository(Set<String> ids) : ids = {...ids};

  final Set<String> ids;

  @override
  Future<Set<String>> fetchFavoriteIds() async => {...ids};

  @override
  Future<void> addFavorite(String recipeId) async => ids.add(recipeId);

  @override
  Future<void> removeFavorite(String recipeId) async => ids.remove(recipeId);
}

void main() {
  test('favorites load from the injected repository', () async {
    final container = ProviderContainer(
      overrides: [
        favoriteRepositoryProvider.overrideWithValue(
          _FakeFavoriteRepository({'gin_tonic'}),
        ),
      ],
    );
    addTearDown(container.dispose);

    final favorites = await container.read(favoritesProvider.future);
    expect(favorites, {'gin_tonic'});
  });

  test('toggle adds and removes a favorite', () async {
    final container = ProviderContainer(
      overrides: [
        favoriteRepositoryProvider.overrideWithValue(
          _FakeFavoriteRepository({'gin_tonic'}),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(favoritesProvider.future);
    final notifier = container.read(favoritesProvider.notifier);

    notifier.toggle('mojito');
    expect(container.read(favoritesProvider).value, {'gin_tonic', 'mojito'});

    notifier.toggle('gin_tonic');
    expect(container.read(favoritesProvider).value, {'mojito'});
  });
}
