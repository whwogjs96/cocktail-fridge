/// Formats an alcohol-by-volume value for display: whole numbers drop the
/// decimal (40), fractional values keep one place (7.5).
String formatAbv(double abv) {
  return abv == abv.roundToDouble()
      ? abv.toStringAsFixed(0)
      : abv.toStringAsFixed(1);
}
