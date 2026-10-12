import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/models/ingredient.dart';
import '../../recipes/data/recipe_availability_calculator.dart';
import '../../recipes/models/recipe_availability.dart';
import '../../recipes/models/recipe_filter.dart';
import '../../recipes/models/recipe_sort.dart';
import '../../recipes/providers/recipe_providers.dart';
import '../../recipes/screens/recipes_screen.dart';
import '../../recipes/widgets/recipe_card.dart';
import '../../recipes/widgets/recipe_list_controls.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  RecipeSort _sort = RecipeSort.name;
  RecipeFilter _filter = RecipeFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final availabilityAsync = ref.watch(recipeAvailabilityProvider);
    final ingredientsById =
        ref.watch(ingredientsByIdProvider).value ?? const {};

    final favorites =
        availabilityAsync.value?.where((a) => a.isFavorite).toList() ??
        const <RecipeAvailability>[];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          // 스크롤 방향에 따라 튀어나오지 않도록 고정한다. 정렬은 항목 수를
          // 바꾸지 않으므로 목록이 밀리지도 않는다.
          pinned: true,
          title: Text(
            l10n.tabFavorites,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            if (favorites.isNotEmpty)
              RecipeSortButton(
                selected: _sort,
                onSelected: (value) => setState(() => _sort = value),
              ),
          ],
        ),
        if (availabilityAsync.isLoading)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (favorites.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _FavoritesEmpty(),
          )
        else
          ..._buildList(context, favorites, ingredientsById),
      ],
    );
  }

  List<Widget> _buildList(
    BuildContext context,
    List<RecipeAvailability> favorites,
    Map<String, Ingredient> ingredientsById,
  ) {
    const calculator = RecipeAvailabilityCalculator();
    final filtered = calculator.applyFilter(
      recipes: favorites,
      filter: _filter,
    );
    final visible = calculator.applySort(recipes: filtered, sort: _sort);
    final l10n = AppLocalizations.of(context);

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        sliver: SliverList.list(
          children: [
            Text(
              l10n.favoritesHeadline,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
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
            itemBuilder: (context, index) => RecipeCard(
              availability: visible[index],
              ingredientsById: ingredientsById,
              onTap: () => openRecipeDetail(context, visible[index]),
              onFavoriteToggle: () => ref
                  .read(favoritesProvider.notifier)
                  .toggle(visible[index].recipe.id),
            ),
          ),
        ),
    ];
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
