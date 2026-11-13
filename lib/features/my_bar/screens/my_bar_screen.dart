import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../ingredients/models/ingredient.dart';
import '../../ingredients/models/user_ingredient.dart';
import '../../recipes/providers/recipe_providers.dart';
import '../../../shared/utils/abv_format.dart';
import '../widgets/delete_ingredient_dialog.dart';
import 'add_ingredient_screen.dart';
import 'my_bar_ingredient_detail_screen.dart';
import 'settings_screen.dart';

class MyBarScreen extends ConsumerWidget {
  const MyBarScreen({super.key});

  bool _isLiquor(IngredientCategory category) {
    return category.isLiquor;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final userIngredientsAsync = ref.watch(userIngredientsProvider);
    final ingredientsById =
        ref.watch(ingredientsByIdProvider).value ?? const {};

    final liquors = <UserIngredient>[];
    final mixers = <UserIngredient>[];
    for (final item in userIngredientsAsync.value ?? const []) {
      final ingredient = ingredientsById[item.ingredientId];
      if (ingredient != null && _isLiquor(ingredient.category)) {
        liquors.add(item);
      } else {
        mixers.add(item);
      }
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          // 스크롤 방향에 따라 튀어나오지 않도록 고정한다. 정렬은 항목 수를
          // 바꾸지 않으므로 목록이 밀리지도 않는다.
          pinned: true,
          title: Text(
            l10n.tabMyBar,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              tooltip: l10n.tooltipSettings,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          sliver: SliverList.list(
            children: [
              Text(
                l10n.myBarHeadline,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.myBarDescription,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              _SummaryRow(
                liquorCount: liquors.length,
                mixerCount: mixers.length,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AddIngredientScreen(),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: Text(l10n.addIngredient),
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                title: l10n.ownedLiquorSection,
                count: liquors.length,
              ),
              const SizedBox(height: 10),
              if (liquors.isEmpty) _EmptyHint(text: l10n.myBarLiquorEmpty),
              for (final liquor in liquors) ...[
                _LiquorTile(
                  userIngredient: liquor,
                  ingredientsById: ingredientsById,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MyBarIngredientDetailScreen(
                          instanceId: liquor.instanceId,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 16),
              _SectionHeader(title: l10n.mixerSection, count: mixers.length),
              const SizedBox(height: 12),
              if (mixers.isEmpty) _EmptyHint(text: l10n.myBarMixerEmpty),
              _MixerWrap(
                mixers: mixers,
                ingredientsById: ingredientsById,
                onDelete: (id, name) async {
                  final confirmed = await confirmDeleteIngredient(
                    context,
                    name: name,
                  );
                  if (!confirmed) return;
                  await ref.read(userIngredientsProvider.notifier).remove(id);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Placeholder shown in a My Bar section the user hasn't filled in yet, so an
/// empty section reads as guidance instead of a blank gap.
class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.liquorCount, required this.mixerCount});

  final int liquorCount;
  final int mixerCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: l10n.summaryLiquorLabel,
            value: liquorCount,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(label: l10n.summaryMixerLabel, value: mixerCount),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 8),
        Text(
          '$count',
          style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _LiquorTile extends StatelessWidget {
  const _LiquorTile({
    required this.userIngredient,
    required this.ingredientsById,
    required this.onTap,
  });

  final UserIngredient userIngredient;
  final Map<String, Ingredient> ingredientsById;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    final ingredient = ingredientsById[userIngredient.ingredientId];
    final name = userIngredient.productName ?? ingredient?.name ?? '';
    final category = ingredient?.name ?? '';
    final abv = userIngredient.abv;

    final subtitle = abv != null
        ? l10n.liquorCategoryAbv(category, formatAbv(abv))
        : category;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _LiquorThumbnail(photoPath: userIngredient.photoPath),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiquorThumbnail extends StatelessWidget {
  const _LiquorThumbnail({required this.photoPath});

  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final path = photoPath;

    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: path != null && path.isNotEmpty
          ? Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallbackIcon(colorScheme),
            )
          : _fallbackIcon(colorScheme),
    );
  }

  Widget _fallbackIcon(ColorScheme colorScheme) {
    return Icon(
      Icons.liquor_outlined,
      size: 22,
      color: colorScheme.onSurfaceVariant,
    );
  }
}

class _MixerWrap extends StatelessWidget {
  const _MixerWrap({
    required this.mixers,
    required this.ingredientsById,
    required this.onDelete,
  });

  final List<UserIngredient> mixers;
  final Map<String, Ingredient> ingredientsById;

  /// 삭제할 항목의 instanceId 와 화면에 보이는 이름을 함께 넘긴다. 확인
  /// 다이얼로그에서 무엇을 지우는지 보여주기 위해서다.
  final void Function(String instanceId, String name) onDelete;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final mixer in mixers)
          Builder(
            builder: (context) {
              final name =
                  ingredientsById[mixer.ingredientId]?.name ??
                  mixer.ingredientId;
              return Chip(
                label: Text(name),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () => onDelete(mixer.instanceId, name),
              );
            },
          ),
      ],
    );
  }
}
