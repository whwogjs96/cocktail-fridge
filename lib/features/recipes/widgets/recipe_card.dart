import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/models/ingredient.dart';
import '../models/recipe_availability.dart';
import '../models/recipe_difficulty.dart';
import '../models/recipe_ingredient.dart';
import '../../../shared/utils/abv_format.dart';
import 'recipe_image.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.availability,
    required this.ingredientsById,
    this.onTap,
    this.onFavoriteToggle,
  });

  final RecipeAvailability availability;
  final Map<String, Ingredient> ingredientsById;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final recipe = availability.recipe;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                              onPressed: onFavoriteToggle,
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
                                  '${l10n.abvLabel(formatAbvRange(recipe.abv))}',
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
                  // Each group is hidden when empty, so a card never shows a
                  // heading with nothing under it — which is every card until
                  // the user has added their first ingredient.
                  if (availability.ownedIngredients.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _IngredientLine(
                      label: l10n.ownedIngredients,
                      ingredients: availability.ownedIngredients,
                      owned: true,
                      ingredientsById: ingredientsById,
                    ),
                  ],
                  if (availability.missingIngredients.isNotEmpty) ...[
                    SizedBox(
                      height: availability.ownedIngredients.isEmpty ? 12 : 8,
                    ),
                    _IngredientLine(
                      label: l10n.missingIngredients,
                      ingredients: availability.missingIngredients,
                      owned: false,
                      ingredientsById: ingredientsById,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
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

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.imageAssetPath});

  final String imageAssetPath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: RecipeImage(assetPath: imageAssetPath, decodeWidth: 88),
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
    required this.ingredientsById,
  });

  final String label;
  final List<RecipeIngredient> ingredients;
  final bool owned;
  final Map<String, Ingredient> ingredientsById;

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
    return ingredientsById[ingredientId]?.name ?? ingredientId;
  }
}
