import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/category_description.dart';
import '../../ingredients/models/ingredient.dart';
import '../../ingredients/models/user_ingredient.dart';
import '../../recipes/data/recipe_availability_calculator.dart';
import '../../recipes/models/recipe_availability.dart';
import '../../recipes/models/recipe_sort.dart';
import '../../recipes/providers/recipe_providers.dart';
import '../../recipes/screens/recipes_screen.dart';
import '../../recipes/widgets/recipe_card.dart';
import '../../../shared/utils/abv_format.dart';
import '../../../shared/utils/system_bar_insets.dart';
import '../widgets/delete_ingredient_dialog.dart';
import '../widgets/edit_liquor_dialog.dart';

class MyBarIngredientDetailScreen extends ConsumerWidget {
  const MyBarIngredientDetailScreen({super.key, required this.instanceId});

  final String instanceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ingredientsById =
        ref.watch(ingredientsByIdProvider).value ?? const {};
    final availabilityAsync = ref.watch(recipeAvailabilityProvider);

    // Read the live owned item so edits reflect immediately.
    final userIngredient = ref
        .watch(userIngredientsProvider)
        .value
        ?.where((item) => item.instanceId == instanceId)
        .firstOrNull;

    // Removed (e.g. deleted from another screen) — bail out.
    if (userIngredient == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final ingredient = ingredientsById[userIngredient.ingredientId];
    final title = userIngredient.productName ?? ingredient?.name ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: l10n.editIngredient,
            onPressed: () async {
              final updated = await showEditLiquorDialog(
                context,
                userIngredient,
              );
              if (updated != null) {
                ref
                    .read(userIngredientsProvider.notifier)
                    .updateItem(instanceId, updated);
              }
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.deleteIngredient,
            onPressed: () async {
              final navigator = Navigator.of(context);
              final confirmed = await confirmDeleteIngredient(
                context,
                name: title,
              );
              if (!confirmed) return;
              await ref
                  .read(userIngredientsProvider.notifier)
                  .remove(userIngredient.instanceId);
              await navigator.maybePop();
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: availabilityAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (allAvailability) {
          final relatedRecipes = _relatedRecipes(
            allAvailability,
            userIngredient.ingredientId,
          );

          return ListView(
            // 시스템 내비게이션 바에 마지막 항목이 가리지 않도록 그만큼 더 띄운다.
            padding: bottomSafePadding(
              context,
              base: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            ),
            children: [
              _LiquorHeader(
                userIngredient: userIngredient,
                ingredient: ingredient,
              ),
              const SizedBox(height: 18),
              _InfoSection(
                userIngredient: userIngredient,
                ingredient: ingredient,
              ),
              const SizedBox(height: 18),
              _RecipeRecommendationPanel(
                recipes: relatedRecipes,
                ingredientsById: ingredientsById,
                onFavoriteToggle: (recipeId) =>
                    ref.read(favoritesProvider.notifier).toggle(recipeId),
              ),
            ],
          );
        },
      ),
    );
  }

  List<RecipeAvailability> _relatedRecipes(
    List<RecipeAvailability> allAvailability,
    String ingredientId,
  ) {
    final related = allAvailability.where((availability) {
      return availability.recipe.ingredients.any(
        (ingredient) => ingredient.ingredientId == ingredientId,
      );
    }).toList();

    const calculator = RecipeAvailabilityCalculator();
    return calculator.applySort(recipes: related, sort: RecipeSort.owned);
  }
}

class _LiquorHeader extends StatelessWidget {
  const _LiquorHeader({required this.userIngredient, required this.ingredient});

  final UserIngredient userIngredient;
  final Ingredient? ingredient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final title = userIngredient.productName ?? ingredient?.name ?? '';
    final category = ingredient?.name ?? '';
    final abv = userIngredient.abv;
    final subtitle = abv != null
        ? l10n.liquorCategoryAbv(category, formatAbv(abv))
        : category;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 76,
          height: 76,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: _photo(colorScheme),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              if (userIngredient.memo != null &&
                  userIngredient.memo!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  userIngredient.memo!,
                  style: const TextStyle(height: 1.45),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _photo(ColorScheme colorScheme) {
    final path = userIngredient.photoPath;
    if (path != null && path.isNotEmpty) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackIcon(colorScheme),
      );
    }
    return _fallbackIcon(colorScheme);
  }

  Widget _fallbackIcon(ColorScheme colorScheme) {
    return Icon(
      Icons.liquor_outlined,
      size: 34,
      color: colorScheme.onSurfaceVariant,
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.userIngredient, required this.ingredient});

  final UserIngredient userIngredient;
  final Ingredient? ingredient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.liquorDetailInfoTitle,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: l10n.liquorDetailCategoryLabel,
            value: ingredient?.name ?? userIngredient.ingredientId,
          ),
          if (userIngredient.abv != null)
            _InfoRow(
              label: l10n.liquorDetailAbvLabel,
              value: l10n.abvLabel(formatAbv(userIngredient.abv!)),
            ),
          if (ingredient != null) ...[
            const SizedBox(height: 12),
            Text(
              l10n.liquorDetailCategoryDescLabel,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              categoryDescription(l10n, ingredient!.category),
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeRecommendationPanel extends StatefulWidget {
  const _RecipeRecommendationPanel({
    required this.recipes,
    required this.ingredientsById,
    required this.onFavoriteToggle,
  });

  final List<RecipeAvailability> recipes;
  final Map<String, Ingredient> ingredientsById;
  final ValueChanged<String> onFavoriteToggle;

  @override
  State<_RecipeRecommendationPanel> createState() =>
      _RecipeRecommendationPanelState();
}

class _RecipeRecommendationPanelState
    extends State<_RecipeRecommendationPanel> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final readyCount = widget.recipes
        .where((recipe) => recipe.canMakeNow)
        .length;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.liquorDetailRecipesTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.liquorDetailRecipesSummary(
                            readyCount,
                            widget.recipes.length,
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _RecipeRecommendationList(
              recipes: widget.recipes,
              ingredientsById: widget.ingredientsById,
              onFavoriteToggle: widget.onFavoriteToggle,
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

class _RecipeRecommendationList extends StatelessWidget {
  const _RecipeRecommendationList({
    required this.recipes,
    required this.ingredientsById,
    required this.onFavoriteToggle,
  });

  final List<RecipeAvailability> recipes;
  final Map<String, Ingredient> ingredientsById;
  final ValueChanged<String> onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    if (recipes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Text(
          l10n.liquorDetailRecipesEmpty,
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        children: [
          Divider(height: 1, color: colorScheme.outlineVariant),
          const SizedBox(height: 12),
          for (var index = 0; index < recipes.length; index++) ...[
            RecipeCard(
              availability: recipes[index],
              ingredientsById: ingredientsById,
              onTap: () => openRecipeDetail(context, recipes[index]),
              onFavoriteToggle: () =>
                  onFavoriteToggle(recipes[index].recipe.id),
            ),
            if (index != recipes.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
