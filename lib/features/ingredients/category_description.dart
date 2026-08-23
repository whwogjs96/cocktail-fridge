import '../../l10n/generated/app_localizations.dart';
import 'models/ingredient.dart';

/// Human-readable description for an ingredient category.
String categoryDescription(
  AppLocalizations l10n,
  IngredientCategory category,
) {
  switch (category) {
    case IngredientCategory.spirit:
      return l10n.categoryDescSpirit;
    case IngredientCategory.liqueur:
      return l10n.categoryDescLiqueur;
    case IngredientCategory.vermouth:
      return l10n.categoryDescVermouth;
    case IngredientCategory.bitters:
      return l10n.categoryDescBitters;
    case IngredientCategory.wine:
      return l10n.categoryDescWine;
    case IngredientCategory.mixer:
      return l10n.categoryDescMixer;
    case IngredientCategory.citrus:
      return l10n.categoryDescCitrus;
    case IngredientCategory.juice:
      return l10n.categoryDescJuice;
    case IngredientCategory.syrup:
      return l10n.categoryDescSyrup;
    case IngredientCategory.dairy:
      return l10n.categoryDescDairy;
    case IngredientCategory.teaCoffee:
      return l10n.categoryDescTeaCoffee;
    case IngredientCategory.spice:
      return l10n.categoryDescSpice;
    case IngredientCategory.fruit:
      return l10n.categoryDescFruit;
    case IngredientCategory.garnish:
      return l10n.categoryDescGarnish;
    case IngredientCategory.other:
      return l10n.categoryDescOther;
  }
}
