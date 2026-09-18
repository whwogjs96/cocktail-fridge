import 'package:cocktail_fridge/features/recipes/models/abv_range.dart';
import 'package:cocktail_fridge/features/recipes/data/seed_recipes.dart';
import 'package:cocktail_fridge/shared/utils/abv_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an exact range collapses to a single displayed value', () {
    const abv = AbvRange.exact(16);
    expect(abv.isExact, isTrue);
    expect(abv.midpoint, 16);
    expect(formatAbvRange(abv), '16');
  });

  test('a real range renders both ends and sorts by its midpoint', () {
    const abv = AbvRange(7, 10);
    expect(abv.isExact, isFalse);
    expect(abv.midpoint, 8.5);
    expect(formatAbvRange(abv), '7~10');
  });

  test('fractional bounds keep one decimal place', () {
    expect(formatAbvRange(const AbvRange.exact(8.9)), '8.9');
    expect(formatAbvRange(const AbvRange(7.5, 10.5)), '7.5~10.5');
  });

  test('round-trips through its database columns', () {
    const abv = AbvRange(5, 8);
    final row = abv.toRow();
    expect(
      AbvRange.fromRow(
        row['alcohol_by_volume_min'],
        row['alcohol_by_volume_max'],
      ),
      abv,
    );
  });

  test('every seed recipe has a sane abv range', () {
    for (final recipe in seedRecipes) {
      expect(
        recipe.abv.min,
        greaterThan(0),
        reason: '${recipe.id} has a non-positive minimum abv',
      );
      expect(
        recipe.abv.max,
        greaterThanOrEqualTo(recipe.abv.min),
        reason: '${recipe.id} has max below min',
      );
      // Nothing served in a glass should read stronger than neat spirit.
      expect(
        recipe.abv.max,
        lessThanOrEqualTo(40),
        reason: '${recipe.id} claims an implausible abv',
      );
    }
  });
}
