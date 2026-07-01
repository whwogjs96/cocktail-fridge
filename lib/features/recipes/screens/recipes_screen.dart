import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';

enum RecipeSort { name, owned, abvDesc, abvAsc }

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  RecipeSort _sort = RecipeSort.name;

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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          sliver: SliverList.list(
            children: [
              const _RecipeSummary(),
              const SizedBox(height: 18),
              const _RecipeFilters(),
              const SizedBox(height: 18),
              _RecipeCard(
                title: l10n.recipeWhiskeyHighball,
                message: l10n.recipeWhiskeyHighballMessage,
                owned: [l10n.ingredientWhiskey, l10n.ingredientLemon],
                missing: [l10n.ingredientTonicWater],
              ),
              const SizedBox(height: 12),
              _RecipeCard(
                title: l10n.recipeGinTonic,
                message: l10n.recipeGinTonicMessage,
                owned: [
                  l10n.ingredientGin,
                  l10n.ingredientTonicWater,
                  l10n.ingredientLime,
                ],
                missing: const [],
              ),
              const SizedBox(height: 12),
              _RecipeCard(
                title: l10n.recipeKahluaMilk,
                message: l10n.recipeKahluaMilkMessage,
                owned: [l10n.ingredientKahlua],
                missing: [l10n.ingredientMilk],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecipeSummary extends StatelessWidget {
  const _RecipeSummary();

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
          l10n.recipesSummary,
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RecipeFilters extends StatelessWidget {
  const _RecipeFilters();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            selected: true,
            onSelected: (_) {},
            label: Text(l10n.filterAll),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: false,
            onSelected: (_) {},
            label: Text(l10n.filterReadyNow),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: false,
            onSelected: (_) {},
            label: Text(l10n.filterAlmostReady),
          ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.title,
    required this.message,
    required this.owned,
    required this.missing,
  });

  final String title;
  final String message;
  final List<String> owned;
  final List<String> missing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.tooltipFavorite,
                  onPressed: () {},
                  icon: const Icon(Icons.favorite_border),
                ),
              ],
            ),
            Text(
              message,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            _IngredientLine(label: l10n.ownedIngredients, values: owned),
            const SizedBox(height: 8),
            _IngredientLine(
              label: l10n.missingIngredients,
              values: missing.isEmpty ? [l10n.none] : missing,
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientLine extends StatelessWidget {
  const _IngredientLine({required this.label, required this.values});

  final String label;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        for (final value in values)
          Chip(visualDensity: VisualDensity.compact, label: Text(value)),
      ],
    );
  }
}
