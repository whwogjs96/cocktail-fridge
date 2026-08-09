import 'package:flutter/material.dart';

/// Renders a recipe image from either a bundled asset path or a network URL,
/// falling back to a cocktail icon on a neutral surface when loading fails.
/// Used by the recipe card thumbnail and the detail-screen header.
class RecipeImage extends StatelessWidget {
  const RecipeImage({super.key, required this.assetPath, this.iconSize = 28});

  /// Existing model field name is asset-oriented, but synced catalog data may
  /// provide an HTTPS URL. This widget accepts both formats.
  final String assetPath;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Widget fallback() {
      return Container(
        color: colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.local_bar_outlined,
          size: iconSize,
          color: colorScheme.onSurfaceVariant,
        ),
      );
    }

    if (assetPath.isEmpty) return fallback();
    final uri = Uri.tryParse(assetPath);
    final isNetworkImage =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;

    if (isNetworkImage) {
      return Image.network(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      );
    }

    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback(),
    );
  }
}
