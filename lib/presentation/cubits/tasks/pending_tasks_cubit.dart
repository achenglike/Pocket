// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/utils/logger.dart';

import '../../../domain/models/task_model.dart';
import '../../../domain/repositories/task_repository.dart';

part 'pending_tasks_state.dart';

class PendingTasksCubit extends Cubit<PendingTasksState> {
  final TaskRepository _taskRepository;

  PendingTasksCubit(this._taskRepository) : super(const PendingTasksInit()) {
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
    _taskRepository.retryTask(task);
  }
}
