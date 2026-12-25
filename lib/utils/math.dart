// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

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
