import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/recipe_availability_calculator.dart';
import '../data/seed_recipe_state.dart';
import '../data/seed_recipes.dart';
import '../../ingredients/data/seed_ingredients.dart';
import '../models/recipe_availability.dart';
import '../models/recipe_filter.dart';
import '../models/recipe_sort.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_list_controls.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  static const _calculator = RecipeAvailabilityCalculator();

  RecipeSort _sort = RecipeSort.name;
  RecipeFilter _filter = RecipeFilter.all;

  late final List<RecipeAvailability> _allAvailability = _calculator
      .availabilityFor(
        recipes: seedRecipes,
        userIngredients: seedUserIngredients,
        favoriteRecipeIds: seedFavoriteRecipeIds,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final filtered = _calculator.applyFilter(
      recipes: _allAvailability,
      filter: _filter,
    );
    final visible = _calculator.applySort(recipes: filtered, sort: _sort);

    final readyCount = _allAvailability.where((r) => r.canMakeNow).length;
    final almostCount = _allAvailability
        .where(
          (r) =>
              !r.canMakeNow &&
              r.hasAnyOwnedRequiredIngredient &&
              r.missingRequiredCount <= 2,
        )
        .length;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(
            l10n.tabRecipes,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            RecipeSortButton(
              selected: _sort,
              onSelected: (value) => setState(() => _sort = value),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverList.list(
            children: [
              _RecipeSummary(readyCount: readyCount, almostCount: almostCount),
              const SizedBox(height: 18),
              RecipeFilters(
                selected: _filter,
                onSelected: (filter) => setState(() => _filter = filter),
              ),
            ],
          ),
        ),
        if (visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  l10n.recipesEmpty,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  RecipeCard(availability: visible[index]),
            ),
          ),
      ],
    );
  }
}

class _RecipeSummary extends StatelessWidget {
  const _RecipeSummary({required this.readyCount, required this.almostCount});

  final int readyCount;
  final int almostCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recipesHeadline,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.recipesSummaryCount(readyCount, almostCount),
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
