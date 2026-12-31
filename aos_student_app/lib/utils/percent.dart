// AOS26: percents as every page of AOS26 shows them (server D-99): one decimal,
// rounded down, so 99.97 never reads as all right.

/// 79.75 is 79.7. Adding fractions can end a hair under, such as 79.99999.
double floorPercent(num value) => (value * 10 + 1e-6).floorToDouble() / 10;

/// "79.7%", "80%".
String formatPercent(num value) {
  final floored = floorPercent(value);
  return '${floored.toStringAsFixed(floored == floored.roundToDouble() ? 0 : 1)}%';
}
