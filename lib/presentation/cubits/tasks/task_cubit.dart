// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';

import '../../../domain/models/task_model.dart';
import '../../../domain/repositories/task_repository.dart';
import '../../../utils/resources/data_state.dart';
import '../base/base_cubit.dart';

part 'task_state.dart';

class TaskCubit extends BaseCubit<TaskState, Task?> {
  final TaskRepository _taskRepository;

  TaskCubit(this._taskRepository) : super(const TaskLoading(), null);

  Future<void> getTask(String id) async {
    if (isBusy) return;
    await run(() async {
      final DataState<Task> response = await _taskRepository.taskDetail(id);
      if (response is DataSuccess) {
        emit(TaskSuccess(task: response.data));
      } else if (response is DataFailed) {
        emit(TaskFailed(error: response.error));
      }
    });
  }

  void reset() {
    emit(const TaskLoading());
  }
}
