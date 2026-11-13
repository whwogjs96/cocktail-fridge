import 'package:cocktail_fridge/features/ingredients/data/ingredient_repository.dart';
import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/my_bar/screens/my_bar_ingredient_detail_screen.dart';
import 'package:cocktail_fridge/features/my_bar/screens/my_bar_screen.dart';
import 'package:cocktail_fridge/features/recipes/data/favorite_repository.dart';
import 'package:cocktail_fridge/features/recipes/data/recipe_repository.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Ingredients implements IngredientRepository {
  _Ingredients(this.items);

  final List<UserIngredient> items;

  @override
  Future<List<Ingredient>> fetchCatalog() async => const [
    Ingredient(
      id: 'gin',
      name: '진',
      category: IngredientCategory.spirit,
      isAlcoholic: true,
    ),
    Ingredient(
      id: 'tonic_water',
      name: '토닉워터',
      category: IngredientCategory.mixer,
      isAlcoholic: false,
    ),
  ];

  @override
  Future<List<UserIngredient>> fetchUserIngredients() async => List.of(items);

  @override
  Future<void> addUserIngredient(UserIngredient ingredient) async {
    items.add(ingredient);
  }

  @override
  Future<void> updateUserIngredient(UserIngredient ingredient) async {}

  @override
  Future<void> removeUserIngredient(String instanceId) async {
    items.removeWhere((item) => item.instanceId == instanceId);
  }
}

class _NoRecipes implements RecipeRepository {
  @override
  Future<List<Recipe>> fetchRecipes() async => const [];
}

class _NoFavorites implements FavoriteRepository {
  @override
  Future<Set<String>> fetchFavoriteIds() async => const {};
  @override
  Future<void> addFavorite(String recipeId) async {}
  @override
  Future<void> removeFavorite(String recipeId) async {}
}

/// 삭제는 되돌릴 수 없고 사진까지 함께 사라지므로, 지우기 전에 반드시 한 번
/// 묻는다. 취소하면 아무것도 지워지지 않아야 한다.
void main() {
  Widget wrap(Widget home, _Ingredients repository) {
    return ProviderScope(
      overrides: [
        ingredientRepositoryProvider.overrideWithValue(repository),
        recipeRepositoryProvider.overrideWithValue(_NoRecipes()),
        favoriteRepositoryProvider.overrideWithValue(_NoFavorites()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: home,
      ),
    );
  }

  group('보유 술 상세', () {
    const stored = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      productName: '봄베이',
    );

    testWidgets('휴지통을 눌러도 바로 지워지지 않고 확인을 먼저 묻는다', (tester) async {
      final repository = _Ingredients([stored]);
      await tester.pumpWidget(
        wrap(const MyBarIngredientDetailScreen(instanceId: 'a'), repository),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('삭제할까요?'), findsOneWidget);
      expect(repository.items, [stored], reason: '확인 전에 이미 지워짐');
    });

    testWidgets('취소하면 그대로 남는다', (tester) async {
      final repository = _Ingredients([stored]);
      await tester.pumpWidget(
        wrap(const MyBarIngredientDetailScreen(instanceId: 'a'), repository),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(repository.items, [stored]);
    });

    testWidgets('삭제를 고르면 지워진다', (tester) async {
      final repository = _Ingredients([stored]);
      await tester.pumpWidget(
        wrap(const MyBarIngredientDetailScreen(instanceId: 'a'), repository),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(repository.items, isEmpty);
    });
  });

  group('내 술장 믹서', () {
    const mixer = UserIngredient(instanceId: 'm', ingredientId: 'tonic_water');

    testWidgets('칩의 x 를 눌러도 확인을 먼저 묻는다', (tester) async {
      final repository = _Ingredients([mixer]);
      await tester.pumpWidget(
        wrap(const Scaffold(body: MyBarScreen()), repository),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('삭제할까요?'), findsOneWidget);
      expect(repository.items, [mixer], reason: '확인 전에 이미 지워짐');
    });

    testWidgets('취소하면 칩이 남는다', (tester) async {
      final repository = _Ingredients([mixer]);
      await tester.pumpWidget(
        wrap(const Scaffold(body: MyBarScreen()), repository),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(repository.items, [mixer]);
    });

    testWidgets('삭제를 고르면 칩이 사라진다', (tester) async {
      final repository = _Ingredients([mixer]);
      await tester.pumpWidget(
        wrap(const Scaffold(body: MyBarScreen()), repository),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(repository.items, isEmpty);
    });
  });
}
