import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/models/ingredient.dart';
import '../data/recipe_availability_calculator.dart';
import '../models/recipe_availability.dart';
import '../models/recipe_filter.dart';
import '../models/recipe_sort.dart';
import '../providers/recipe_providers.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_list_controls.dart';
import 'recipe_detail_screen.dart';

void openRecipeDetail(BuildContext context, RecipeAvailability availability) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RecipeDetailScreen(recipeId: availability.recipe.id),
    ),
  );
}

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  RecipeSort _sort = RecipeSort.name;
  RecipeFilter _filter = RecipeFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final availabilityAsync = ref.watch(recipeAvailabilityProvider);
    final ingredientsById =
        ref.watch(ingredientsByIdProvider).value ?? const {};

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          // 스크롤 방향에 따라 튀어나오지 않도록 고정한다. 정렬은 항목 수를
          // 바꾸지 않으므로 목록이 밀리지도 않는다.
          pinned: true,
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
        ...availabilityAsync.when(
          loading: () => const [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          error: (error, _) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('$error')),
            ),
          ],
          data: (all) => _buildContent(context, all, ingredientsById),
        ),
      ],
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    List<RecipeAvailability> all,
    Map<String, Ingredient> ingredientsById,
  ) {
    const calculator = RecipeAvailabilityCalculator();
    final filtered = calculator.applyFilter(recipes: all, filter: _filter);
    final visible = calculator.applySort(recipes: filtered, sort: _sort);

    final l10n = AppLocalizations.of(context);
    final readyCount = all.where((r) => r.canMakeNow).length;
    final almostCount = all
        .where(
          (r) =>
              !r.canMakeNow &&
              r.hasAnyOwnedRequiredIngredient &&
              r.missingRequiredCount <= 2,
        )
        .length;

    return [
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
