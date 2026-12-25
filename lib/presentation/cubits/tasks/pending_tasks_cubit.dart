// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';
import 'package:pocket/utils/logger.dart';

import '../../../domain/models/task_model.dart';
import '../../../domain/repositories/task_repository.dart';

part 'pending_tasks_state.dart';

class PendingTasksCubit extends Cubit<PendingTasksState> {
  final TaskRepository _taskRepository;
  final SpiderRepository _spiderRepository;

  PendingTasksCubit(this._taskRepository, this._spiderRepository) : super(const PendingTasksInit()) {
    _taskRepository.pendingTaskStream().listen((event) {
      emit(PendingTasksValue(tasks: event));
    }, onError: (e) {
      logger.e(e);
      emit(const PendingTasksFail());
    });
  }

  void removeTask(Task task) {
    _taskRepository.removeTask(task);
  }

  retryTask(Task task) {
    // If the task creation time exceeds 12 hours, return to the URL parsing process.
    if (DateTime.now().millisecondsSinceEpoch - task.createTime > 1000 * 60 * 60 * 12) {
      // take url
      String url = task.url;
      // delete task
      _taskRepository.removeTask(task).then((_) => {
        // add parse url
        _spiderRepository.commitTaskUrl(url)
      });

    } else {
      _taskRepository.retryTask(task);
    }
  }
}
