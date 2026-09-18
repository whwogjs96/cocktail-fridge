import '../../features/recipes/models/abv_range.dart';

/// Formats an alcohol-by-volume value for display: whole numbers drop the
/// decimal (40), fractional values keep one place (7.5).
String formatAbv(double abv) {
  return abv == abv.roundToDouble()
      ? abv.toStringAsFixed(0)
      : abv.toStringAsFixed(1);
}

/// Formats an ABV range for display: an exact value renders as a single
/// number (`8`), a real range as `8~12`. The `%` sign comes from the
/// localized label wrapping this.
String formatAbvRange(AbvRange abv) {
  if (abv.isExact) return formatAbv(abv.min);
  return '${formatAbv(abv.min)}~${formatAbv(abv.max)}';
}
