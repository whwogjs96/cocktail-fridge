import 'package:cocktail_fridge/features/recipes/data/favorite_repository.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFavoriteRepository implements FavoriteRepository {
  const _FakeFavoriteRepository(this.ids);

  final Set<String> ids;

  @override
  Future<Set<String>> fetchFavoriteIds() async => ids;
}

void main() {
  test('favorites load from the injected repository', () async {
    final container = ProviderContainer(
      overrides: [
        favoriteRepositoryProvider.overrideWithValue(
          const _FakeFavoriteRepository({'gin_tonic'}),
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
          const _FakeFavoriteRepository({'gin_tonic'}),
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
