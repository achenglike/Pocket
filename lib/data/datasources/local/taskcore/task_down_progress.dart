// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/math.dart';

typedef DownProgress = void Function(int count, int total);

class ProgressCalculate {
  final Task task;
  final DownProgress downProgress;

  bool get singleMedia => task.medias.length == 1;

  int get maxPercentage =>
      task.medias.length == 1 ? 100 : task.medias.length + 1;
  int successCount = 0;

  ProgressCalculate(this.task, this.downProgress) {
    downProgress.call(0, maxPercentage);
  }

  void coverFinish() {
    if (!singleMedia) {
      downProgress.call(++successCount, maxPercentage);
    } else {
      downProgress.call(10, maxPercentage);
    }
  }

  void mediaFinish() {
    if (!singleMedia) {
      downProgress.call(++successCount, maxPercentage);
    }
  }

  void singleFileProgress(int count, int total) {
    if (singleMedia) {
      // count/total calculate to 90 percentage
      downProgress.call(mapToRange(count, total, 11, maxPercentage), maxPercentage);
    }
  }
}
