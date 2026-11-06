import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/sync/catalog_sync_service.dart';
import '../../../core/sync/catalog_api.dart';
import '../../ingredients/data/ingredient_repository.dart';
import '../../ingredients/data/sqlite_ingredient_repository.dart';
import '../../ingredients/models/ingredient.dart';
import '../../ingredients/models/user_ingredient.dart';
import '../../../shared/utils/user_photo_storage.dart';
import '../data/favorite_repository.dart';
import '../data/recipe_availability_calculator.dart';
import '../data/recipe_repository.dart';
import '../data/sqlite_favorite_repository.dart';
import '../data/sqlite_recipe_repository.dart';
import '../models/recipe.dart';
import '../models/recipe_availability.dart';

/// The opened, seeded SQLite database. Must be overridden at app start (and in
/// tests) with a ready connection.
final databaseProvider = Provider<Database>(
  (ref) => throw StateError('databaseProvider must be overridden'),
);

/// Repositories, backed by SQLite. Override in tests or when the API lands.
final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => SqliteRecipeRepository(ref.watch(databaseProvider)),
);

final ingredientRepositoryProvider = Provider<IngredientRepository>(
  (ref) => SqliteIngredientRepository(ref.watch(databaseProvider)),
);

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
  (ref) => SqliteFavoriteRepository(ref.watch(databaseProvider)),
);

final availabilityCalculatorProvider = Provider<RecipeAvailabilityCalculator>(
  (ref) => const RecipeAvailabilityCalculator(),
);

/// Launch-time master-data sync (recipes + catalog) from the server.
final catalogSyncServiceProvider = Provider<CatalogSyncService>((ref) {
  final api = CatalogApi();
  ref.onDispose(api.close);
  return CatalogSyncService(db: ref.watch(databaseProvider), api: api);
});

/// Runs once per app launch, without blocking the local catalog UI.
final startupCatalogSyncProvider = FutureProvider<CatalogSyncStatus>((
  ref,
) async {
  final status = await ref.read(catalogSyncServiceProvider).sync();
  if (ref.mounted && status == CatalogSyncStatus.updated) {
    ref.invalidate(recipesProvider);
    ref.invalidate(ingredientCatalogProvider);
  }
  return status;
});

/// Raw catalog and recipe data loaded from repositories.
final recipesProvider = FutureProvider<List<Recipe>>(
  (ref) => ref.watch(recipeRepositoryProvider).fetchRecipes(),
);

final ingredientCatalogProvider = FutureProvider<List<Ingredient>>(
  (ref) => ref.watch(ingredientRepositoryProvider).fetchCatalog(),
);

final ingredientsByIdProvider = FutureProvider<Map<String, Ingredient>>((
  ref,
) async {
  final catalog = await ref.watch(ingredientCatalogProvider.future);
  return {for (final ingredient in catalog) ingredient.id: ingredient};
});

/// Mutable user state: owned ingredients and favorites.
class UserIngredientsNotifier extends AsyncNotifier<List<UserIngredient>> {
  @override
  Future<List<UserIngredient>> build() {
    return ref.watch(ingredientRepositoryProvider).fetchUserIngredients();
  }

  Future<void> remove(String instanceId) async {
    final current = state.value;
    if (current == null) return;
    final removed = current
        .where((item) => item.instanceId == instanceId)
        .firstOrNull;
    state = AsyncData(
      current.where((item) => item.instanceId != instanceId).toList(),
    );
    try {
      await ref
          .read(ingredientRepositoryProvider)
          .removeUserIngredient(instanceId);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
    // 저장까지 성공했을 때만 사진을 지운다. 되돌릴 수 없는 작업이라
    // 목록에 남아 있는 술의 사진을 없애는 일이 생기면 안 된다.
    await deleteUserPhoto(removed?.photoPath);
  }

  Future<void> add(UserIngredient ingredient) async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([...current, ingredient]);
    try {
      await ref
          .read(ingredientRepositoryProvider)
          .addUserIngredient(ingredient);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }

  /// Replaces the owned item matching [instanceId] with [updated].
  Future<void> updateItem(String instanceId, UserIngredient updated) async {
    final current = state.value;
    if (current == null) return;
    final previous = current
        .where((item) => item.instanceId == instanceId)
        .firstOrNull;
    state = AsyncData([
      for (final item in current)
        if (item.instanceId == instanceId) updated else item,
    ]);
    try {
      await ref
          .read(ingredientRepositoryProvider)
          .updateUserIngredient(updated);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
    // 저장까지 성공했고 사진이 실제로 바뀌었을 때만 이전 파일을 정리한다.
    if (previous?.photoPath != null &&
        previous!.photoPath != updated.photoPath) {
      await deleteUserPhoto(previous.photoPath);
    }
  }
}

final userIngredientsProvider =
    AsyncNotifierProvider<UserIngredientsNotifier, List<UserIngredient>>(
      UserIngredientsNotifier.new,
    );

class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() {
    return ref.watch(favoriteRepositoryProvider).fetchFavoriteIds();
  }

  Future<void> toggle(String recipeId) async {
    final current = state.value;
    if (current == null) return;
    final next = {...current};
    final repo = ref.read(favoriteRepositoryProvider);
    final wasFavorite = next.remove(recipeId);
    if (!wasFavorite) next.add(recipeId);
    state = AsyncData(next);

    try {
      if (wasFavorite) {
        await repo.removeFavorite(recipeId);
      } else {
        await repo.addFavorite(recipeId);
      }
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

/// Derived: availability for every recipe, recomputed when data changes.
final recipeAvailabilityProvider =
    Provider<AsyncValue<List<RecipeAvailability>>>((ref) {
      final recipes = ref.watch(recipesProvider);
      final ingredientCatalog = ref.watch(ingredientCatalogProvider);
      final userIngredients = ref.watch(userIngredientsProvider);
      final favorites = ref.watch(favoritesProvider);
      final calculator = ref.watch(availabilityCalculatorProvider);

      if (recipes.isLoading ||
          ingredientCatalog.isLoading ||
          userIngredients.isLoading ||
          favorites.isLoading) {
        return const AsyncLoading();
      }

      final error =
          recipes.error ??
          ingredientCatalog.error ??
          userIngredients.error ??
          favorites.error;
      if (error != null) {
        return AsyncError(error, StackTrace.current);
      }

      return AsyncData(
        calculator.availabilityFor(
          recipes: recipes.requireValue,
          ingredientCatalog: ingredientCatalog.requireValue,
          userIngredients: userIngredients.requireValue,
          favoriteRecipeIds: favorites.requireValue,
        ),
      );
    });
