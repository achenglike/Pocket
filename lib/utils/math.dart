int mapToRange(
    int value, int total, int minValue, int maxValue) {
  if (value < 0) {
    value = 0;
  }
  if (value > total) {
    value = total;
  }

  int range = maxValue - minValue;
  int scaledValue = value ~/ total * range;

  return minValue + scaledValue;
}
