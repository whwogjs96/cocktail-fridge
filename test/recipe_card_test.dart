import 'package:cocktail_fridge/features/ingredients/data/seed_ingredients.dart';
import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/data/recipe_availability_calculator.dart';
import 'package:cocktail_fridge/features/recipes/data/seed_recipes.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_availability.dart';
import 'package:cocktail_fridge/features/recipes/widgets/recipe_card.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Korean labels for the two ingredient groups on a recipe card.
const _ownedLabel = '보유 중';
const _missingLabel = '사야 함';

void main() {
  final ingredientsById = {for (final i in seedIngredients) i.id: i};

  RecipeAvailability availabilityFor(String recipeId, List<String> owned) {
    const calculator = RecipeAvailabilityCalculator();
    return calculator
        .availabilityFor(
          recipes: [seedRecipes.firstWhere((r) => r.id == recipeId)],
          ingredientCatalog: seedIngredients,
          userIngredients: [
            for (final id in owned)
              UserIngredient(instanceId: 'owned-$id', ingredientId: id),
          ],
          favoriteRecipeIds: const <String>{},
        )
        .single;
  }

  Future<void> pumpCard(
    WidgetTester tester,
    RecipeAvailability availability, {
    Map<String, Ingredient>? catalog,
  }) async {
    // Narrow phone width, where layout problems surface first.
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RecipeCard(
              availability: availability,
              ingredientsById: catalog ?? ingredientsById,
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('owning nothing hides the owned group instead of leaving a '
      'heading with no ingredients under it', (tester) async {
    await pumpCard(tester, availabilityFor('gin_tonic', const []));

    expect(find.text(_ownedLabel), findsNothing);
    expect(find.text(_missingLabel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('owning everything hides the missing group', (tester) async {
    await pumpCard(
      tester,
      availabilityFor('gin_tonic', const ['gin', 'tonic_water', 'lime']),
    );

    expect(find.text(_ownedLabel), findsOneWidget);
    expect(find.text(_missingLabel), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a partly stocked recipe shows both groups', (tester) async {
    await pumpCard(tester, availabilityFor('gin_tonic', const ['gin']));

    expect(find.text(_ownedLabel), findsOneWidget);
    expect(find.text(_missingLabel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the longest recipe lays out without overflowing', (
    tester,
  ) async {
    // Ramos Gin Fizz carries the most ingredients in the catalog.
    await pumpCard(tester, availabilityFor('ramos_gin_fizz', const []));

    expect(tester.takeException(), isNull);
  });
}
