import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';

class MyBarScreen extends StatelessWidget {
  const MyBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: Text(
            l10n.tabMyBar,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              tooltip: l10n.tooltipSettings,
              onPressed: () {},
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
              FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: Text(l10n.addIngredient),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.addByPhoto),
              ),
              const SizedBox(height: 20),
              _IngredientSection(
                title: l10n.ownedLiquorSection,
                items: [
                  l10n.ingredientWhiskey,
                  l10n.ingredientGin,
                  l10n.ingredientKahlua,
                ],
              ),
              const SizedBox(height: 12),
              _IngredientSection(
                title: l10n.mixerSection,
                items: [
                  l10n.ingredientLemon,
                  l10n.ingredientLime,
                  l10n.ingredientTonicWater,
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IngredientSection extends StatelessWidget {
  const _IngredientSection({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in items)
                  Chip(
                    avatar: const Icon(Icons.check, size: 16),
                    label: Text(item),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
