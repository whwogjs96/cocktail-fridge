import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/models/ingredient.dart';
import '../models/recipe_availability.dart';
import '../models/recipe_difficulty.dart';
import '../models/recipe_ingredient.dart';
import '../providers/recipe_providers.dart';

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availabilityAsync = ref.watch(recipeAvailabilityProvider);
    final ingredientsById =
        ref.watch(ingredientsByIdProvider).value ?? const {};

    final availability = availabilityAsync.value
        ?.where((a) => a.recipe.id == recipeId)
        .firstOrNull;

    if (availability == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return _DetailView(
      availability: availability,
      ingredientsById: ingredientsById,
      onFavoriteToggle: () =>
          ref.read(favoritesProvider.notifier).toggle(recipeId),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({
    required this.availability,
    required this.ingredientsById,
    this.onFavoriteToggle,
  });

  final RecipeAvailability availability;
  final Map<String, Ingredient> ingredientsById;
  final VoidCallback? onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final recipe = availability.recipe;

    final tags = [...recipe.tags, ...recipe.flavorTags];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            leading: const _CircleButton(icon: Icons.arrow_back),
            actions: [
              _CircleButton(
                icon: availability.isFavorite
                    ? Icons.favorite
                    : Icons.favorite_border,
                iconColor: availability.isFavorite ? colorScheme.error : null,
                onPressed: onFavoriteToggle,
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.local_bar_outlined,
                  size: 48,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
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
                    const SizedBox(height: 14),
                    Text(
                      recipe.description,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const _Divider(),
              _IngredientsSection(
                availability: availability,
                ingredientsById: ingredientsById,
              ),
              const _Divider(),
              _StepsSection(steps: recipe.steps),
              if (tags.isNotEmpty) ...[
                const _Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final tag in tags) _TagChip(tag: tag)],
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ],
      ),
    );
  }
}

class _IngredientsSection extends StatelessWidget {
  const _IngredientsSection({
    required this.availability,
    required this.ingredientsById,
  });

  final RecipeAvailability availability;
  final Map<String, Ingredient> ingredientsById;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recipeIngredientsTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (availability.ownedIngredients.isNotEmpty) ...[
            _IngredientGroupLabel(text: l10n.ownedIngredients),
            const SizedBox(height: 8),
            for (final ingredient in availability.ownedIngredients)
              _IngredientRow(
                ingredient: ingredient,
                owned: true,
                ingredientsById: ingredientsById,
              ),
          ],
          if (availability.missingIngredients.isNotEmpty) ...[
            const SizedBox(height: 16),
            _IngredientGroupLabel(text: l10n.missingIngredients),
            const SizedBox(height: 8),
            for (final ingredient in availability.missingIngredients)
              _IngredientRow(
                ingredient: ingredient,
                owned: false,
                ingredientsById: ingredientsById,
              ),
          ],
        ],
      ),
    );
  }
}

class _IngredientGroupLabel extends StatelessWidget {
  const _IngredientGroupLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    required this.ingredient,
    required this.owned,
    required this.ingredientsById,
  });

  final RecipeIngredient ingredient;
  final bool owned;
  final Map<String, Ingredient> ingredientsById;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final name =
        ingredientsById[ingredient.ingredientId]?.name ??
        ingredient.ingredientId;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            owned ? Icons.check_circle_outline : Icons.add_circle_outline,
            size: 18,
            color: owned ? colorScheme.primary : colorScheme.error,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: const TextStyle(fontSize: 14))),
          Text(
            ingredient.amountText,
            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _StepsSection extends StatelessWidget {
  const _StepsSection({required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recipeStepsTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        steps[i],
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
              fontSize: 12,
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '#$tag',
        style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, this.iconColor, this.onPressed});

  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed ?? () => Navigator.of(context).maybePop(),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 20, color: iconColor ?? Colors.white),
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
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
