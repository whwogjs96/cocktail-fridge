import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/data/seed_ingredients.dart';
import '../../recipes/data/recipe_availability_calculator.dart';
import '../../recipes/data/seed_recipe_state.dart';
import '../../recipes/data/seed_recipes.dart';
import '../../recipes/models/recipe_availability.dart';
import '../../recipes/models/recipe_filter.dart';
import '../../recipes/models/recipe_sort.dart';
import '../../recipes/widgets/recipe_card.dart';
import '../../recipes/widgets/recipe_list_controls.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  static const _calculator = RecipeAvailabilityCalculator();

  RecipeSort _sort = RecipeSort.name;
  RecipeFilter _filter = RecipeFilter.all;

  late final List<RecipeAvailability> _favorites = _calculator
      .availabilityFor(
        recipes: seedRecipes,
        userIngredients: seedUserIngredients,
        favoriteRecipeIds: seedFavoriteRecipeIds,
      )
      .where((availability) => availability.isFavorite)
      .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final filtered = _calculator.applyFilter(
      recipes: _favorites,
      filter: _filter,
    );
    final visible = _calculator.applySort(recipes: filtered, sort: _sort);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text(
            l10n.tabFavorites,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            if (_favorites.isNotEmpty)
              RecipeSortButton(
                selected: _sort,
                onSelected: (value) => setState(() => _sort = value),
              ),
          ],
        ),
        if (_favorites.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: const _FavoritesEmpty(),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            sliver: SliverList.list(
              children: [
                Text(
                  l10n.favoritesHeadline,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.favoritesDescription,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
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
      ],
    );
  }
}

class _FavoritesEmpty extends StatelessWidget {
  const _FavoritesEmpty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.favorite, color: colorScheme.primary),
                  const SizedBox(height: 12),
                  Text(
                    l10n.favoritesEmptyTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.favoritesEmptyDescription,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
