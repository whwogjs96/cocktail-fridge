import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/data/seed_ingredients.dart';
import '../data/recipe_availability_calculator.dart';
import '../data/seed_recipe_state.dart';
import '../data/seed_recipes.dart';
import '../models/recipe_availability.dart';
import '../models/recipe_difficulty.dart';
import '../models/recipe_filter.dart';
import '../models/recipe_ingredient.dart';
import '../models/recipe_sort.dart';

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

  String _sortLabel(AppLocalizations l10n, RecipeSort sort) {
    switch (sort) {
      case RecipeSort.name:
        return l10n.sortByName;
      case RecipeSort.owned:
        return l10n.sortByOwned;
      case RecipeSort.abvDesc:
        return l10n.sortByAbvDesc;
      case RecipeSort.abvAsc:
        return l10n.sortByAbvAsc;
    }
  }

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
          title: Text(l10n.tabRecipes),
          actions: [
            PopupMenuButton<RecipeSort>(
              tooltip: l10n.tooltipSort,
              icon: const Icon(Icons.sort),
              initialValue: _sort,
              onSelected: (value) => setState(() => _sort = value),
              itemBuilder: (context) => [
                for (final sort in RecipeSort.values)
                  PopupMenuItem(
                    value: sort,
                    child: Text(_sortLabel(l10n, sort)),
                  ),
              ],
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverList.list(
            children: [
              _RecipeSummary(readyCount: readyCount, almostCount: almostCount),
              const SizedBox(height: 18),
              _RecipeFilters(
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
                  _RecipeCard(availability: visible[index]),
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

class _RecipeFilters extends StatelessWidget {
  const _RecipeFilters({required this.selected, required this.onSelected});

  final RecipeFilter selected;
  final ValueChanged<RecipeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final labels = {
      RecipeFilter.all: l10n.filterAll,
      RecipeFilter.readyNow: l10n.filterReadyNow,
      RecipeFilter.almostReady: l10n.filterAlmostReady,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final entry in labels.entries) ...[
            FilterChip(
              selected: selected == entry.key,
              onSelected: (_) => onSelected(entry.key),
              label: Text(entry.value),
            ),
            if (entry.key != RecipeFilter.almostReady)
              const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.availability});

  final RecipeAvailability availability;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final recipe = availability.recipe;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Thumbnail(imageAssetPath: recipe.imageAssetPath),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              recipe.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.tooltipFavorite,
                            onPressed: () {},
                            icon: Icon(
                              availability.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: availability.isFavorite
                                  ? colorScheme.error
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _StatusBadge(availability: availability),
                          _MetaBadge(
                            text:
                                '${_difficultyLabel(l10n, recipe.difficulty)} · '
                                '${l10n.abvLabel(_formatAbv(recipe.alcoholByVolume))}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.description,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                _IngredientLine(
                  label: l10n.ownedIngredients,
                  ingredients: availability.ownedIngredients,
                  owned: true,
                ),
                if (availability.missingIngredients.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _IngredientLine(
                    label: l10n.missingIngredients,
                    ingredients: availability.missingIngredients,
                    owned: false,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _difficultyLabel(AppLocalizations l10n, RecipeDifficulty difficulty) {
  switch (difficulty) {
    case RecipeDifficulty.easy:
      return l10n.difficultyEasy;
    case RecipeDifficulty.medium:
      return l10n.difficultyMedium;
    case RecipeDifficulty.hard:
      return l10n.difficultyHard;
  }
}

String _formatAbv(double abv) {
  return abv == abv.roundToDouble()
      ? abv.toStringAsFixed(0)
      : abv.toStringAsFixed(1);
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.imageAssetPath});

  final String imageAssetPath;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 88,
      height: 88,
      color: colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.local_bar_outlined,
        color: colorScheme.onSurfaceVariant,
        size: 28,
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.availability});

  final RecipeAvailability availability;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    if (availability.canMakeNow) {
      return _Pill(
        text: l10n.badgeReadyNow,
        icon: Icons.check,
        background: colorScheme.primaryContainer,
        foreground: colorScheme.onPrimaryContainer,
      );
    }

    return _Pill(
      text: l10n.badgeAlmostReady(availability.missingRequiredCount),
      background: colorScheme.tertiaryContainer,
      foreground: colorScheme.onTertiaryContainer,
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return _Pill(
      text: text,
      background: colorScheme.surfaceContainerHighest,
      foreground: colorScheme.onSurfaceVariant,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _IngredientLine extends StatelessWidget {
  const _IngredientLine({
    required this.label,
    required this.ingredients,
    required this.owned,
  });

  final String label;
  final List<RecipeIngredient> ingredients;
  final bool owned;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final chipColor = owned
        ? colorScheme.primaryContainer
        : colorScheme.errorContainer;
    final textColor = owned
        ? colorScheme.onPrimaryContainer
        : colorScheme.onErrorContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final ingredient in ingredients)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: chipColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _ingredientName(ingredient.ingredientId),
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor,
                    decoration: owned ? null : TextDecoration.lineThrough,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  String _ingredientName(String ingredientId) {
    final ingredient = seedIngredientsById[ingredientId];
    return ingredient?.name ?? ingredientId;
  }
}
