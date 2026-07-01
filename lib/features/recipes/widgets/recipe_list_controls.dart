import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../models/recipe_filter.dart';
import '../models/recipe_sort.dart';

String recipeSortLabel(AppLocalizations l10n, RecipeSort sort) {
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

class RecipeSortButton extends StatelessWidget {
  const RecipeSortButton({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final RecipeSort selected;
  final ValueChanged<RecipeSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopupMenuButton<RecipeSort>(
      tooltip: l10n.tooltipSort,
      icon: const Icon(Icons.sort),
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final sort in RecipeSort.values)
          PopupMenuItem(
            value: sort,
            child: Text(recipeSortLabel(l10n, sort)),
          ),
      ],
    );
  }
}

class RecipeFilters extends StatelessWidget {
  const RecipeFilters({
    super.key,
    required this.selected,
    required this.onSelected,
  });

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
