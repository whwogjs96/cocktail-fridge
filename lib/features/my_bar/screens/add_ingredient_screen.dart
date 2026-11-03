import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/models/ingredient.dart';
import '../../ingredients/models/user_ingredient.dart';
import '../../recipes/providers/recipe_providers.dart';
import '../../../shared/utils/system_bar_insets.dart';
import 'add_liquor_screen.dart';

enum _AddFilter { all, liquor, mixer }

class AddIngredientScreen extends ConsumerStatefulWidget {
  const AddIngredientScreen({super.key});

  @override
  ConsumerState<AddIngredientScreen> createState() =>
      _AddIngredientScreenState();
}

class _AddIngredientScreenState extends ConsumerState<AddIngredientScreen> {
  String _query = '';
  _AddFilter _filter = _AddFilter.all;

  bool _isLiquor(IngredientCategory category) {
    return category.isLiquor;
  }

  bool _matchesFilter(Ingredient ingredient) {
    switch (_filter) {
      case _AddFilter.all:
        return true;
      case _AddFilter.liquor:
        return _isLiquor(ingredient.category);
      case _AddFilter.mixer:
        return !_isLiquor(ingredient.category);
    }
  }

  bool _matchesQuery(Ingredient ingredient) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    if (ingredient.name.toLowerCase().contains(q)) return true;
    return ingredient.aliases.any((a) => a.toLowerCase().contains(q));
  }

  Future<void> _add(Ingredient ingredient) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(userIngredientsProvider.notifier);

    if (_isLiquor(ingredient.category)) {
      FocusScope.of(context).unfocus();
      final result = await Navigator.of(context).push<UserIngredient>(
        MaterialPageRoute(
          builder: (_) => AddLiquorScreen(ingredient: ingredient),
        ),
      );
      if (result == null) return;
      notifier.add(result.copyWith(instanceId: _newInstanceId()));
    } else {
      notifier.add(
        UserIngredient(
          instanceId: _newInstanceId(),
          ingredientId: ingredient.id,
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.addedSnack(ingredient.name))));
  }

  String _newInstanceId() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(ingredientCatalogProvider).value ?? const [];
    final owned = ref.watch(userIngredientsProvider).value ?? const [];
    // Only non-liquor (mixer/extra) ingredients are limited to one; liquors can
    // have multiple products, so they are never marked as already-owned here.
    final ownedMixerIds = {for (final item in owned) item.ingredientId};

    final visible = catalog.where(_matchesFilter).where(_matchesQuery).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.addIngredientTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.addSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                _FilterChip(
                  label: l10n.addFilterAll,
                  selected: _filter == _AddFilter.all,
                  onTap: () => setState(() => _filter = _AddFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: l10n.addFilterLiquor,
                  selected: _filter == _AddFilter.liquor,
                  onTap: () => setState(() => _filter = _AddFilter.liquor),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: l10n.addFilterMixer,
                  selected: _filter == _AddFilter.mixer,
                  onTap: () => setState(() => _filter = _AddFilter.mixer),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Text(
                      l10n.addAllOwnedEmpty,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    // 마지막 항목이 시스템 내비게이션 바에 가리지 않게 한다.
                    padding: EdgeInsets.only(
                      bottom: systemBottomInset(context),
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 50),
                    itemBuilder: (context, index) {
                      final ingredient = visible[index];
                      // Liquors can be added repeatedly; only mixers dedupe.
                      final isOwned =
                          !_isLiquor(ingredient.category) &&
                          ownedMixerIds.contains(ingredient.id);
                      return _CatalogTile(
                        ingredient: ingredient,
                        isOwned: isOwned,
                        onAdd: isOwned ? null : () => _add(ingredient),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _CatalogTile extends StatelessWidget {
  const _CatalogTile({
    required this.ingredient,
    required this.isOwned,
    required this.onAdd,
  });

  final Ingredient ingredient;
  final bool isOwned;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isLiquor = ingredient.category.isLiquor;

    return Opacity(
      opacity: isOwned ? 0.5 : 1,
      child: ListTile(
        leading: Icon(
          isLiquor ? Icons.liquor_outlined : Icons.local_drink_outlined,
          color: colorScheme.onSurfaceVariant,
        ),
        title: Text(ingredient.name),
        trailing: isOwned
            ? Icon(Icons.check, color: colorScheme.primary)
            : IconButton(
                icon: Icon(Icons.add, color: colorScheme.primary),
                onPressed: onAdd,
              ),
        onTap: onAdd,
      ),
    );
  }
}
