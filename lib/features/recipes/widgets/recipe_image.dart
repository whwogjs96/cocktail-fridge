import 'package:flutter/material.dart';

/// Renders a recipe's bundled asset image, falling back to a cocktail icon on a
/// neutral surface when the asset is missing or fails to decode. Used by the
/// recipe card thumbnail and the detail-screen header.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.assetPath,
    this.iconSize = 28,
  });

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

    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback(),
    );
  }
}
