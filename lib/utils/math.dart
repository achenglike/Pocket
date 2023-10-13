int mapToRange(int value, int total, int minValue, int maxValue) {
  if (value < 0) {
    value = 0;
  }
  if (value > total) {
    value = total;
  }

  double range = maxValue.toDouble() - minValue;
  double scaledValue = (value / total) * range;

  return minValue + scaledValue.toInt();
}
