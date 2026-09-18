/// Estimated alcohol strength of a finished cocktail, stored as a range.
///
/// A cocktail's strength is never a single exact number: the same recipe lands
/// on a different value depending on the product used (triple sec alone spans
/// 15-40%) and on how much the ice dilutes it. Recipes that do have one agreed
/// figure are stored as a degenerate range where [min] equals [max].
class AbvRange {
  const AbvRange(this.min, this.max)
    : assert(min >= 0, 'min must not be negative'),
      assert(max >= min, 'max must be greater than or equal to min');

  /// A range that collapses to a single value, for recipes with one agreed
  /// figure (e.g. a published reference value).
  const AbvRange.exact(double value) : min = value, max = value;

  final double min;
  final double max;

  /// True when this collapses to one value, so callers can render `8%`
  /// instead of `8~8%`.
  bool get isExact => min == max;

  /// Sort key for strength ordering. The midpoint keeps a wide range from
  /// being ranked purely by whichever end happens to be extreme.
  double get midpoint => (min + max) / 2;

  /// Stored as two columns; see [AbvRange.fromRow].
  Map<String, Object?> toRow() {
    return {'alcohol_by_volume_min': min, 'alcohol_by_volume_max': max};
  }

  /// Reads the pair back. Both columns are NOT NULL in the schema.
  factory AbvRange.fromRow(Object? min, Object? max) {
    return AbvRange((min as num).toDouble(), (max as num).toDouble());
  }

  @override
  bool operator ==(Object other) {
    return other is AbvRange && other.min == min && other.max == max;
  }

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => isExact ? 'AbvRange($min)' : 'AbvRange($min-$max)';
}
