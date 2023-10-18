// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/presentation/cubits/base/base_cubit.dart';
import 'package:pocket/presentation/models/task_view_model.dart';

import '../../../domain/models/task_model.dart';
import '../../../domain/repositories/task_repository.dart';
import '../../../utils/resources/data_state.dart';
import 'tasks_state.dart';

class TasksCubit extends BaseCubit<TasksState, List<TaskView>> {
  final TaskRepository _taskRepository;
  final defaultPageSize = 20;

  TasksCubit(this._taskRepository) : super(const TasksLoading(), []);

  String? _prev;

  Future<void> getSuccessTasks() async {
    if (isBusy) return;
    if (state is TasksSuccess && state.noMoreData) return;
    await run(() async {
      final DataState<List<Task>> response = await _taskRepository
          .getFinishTasks(TaskListRequest(_prev, defaultPageSize));
      if (response is DataSuccess) {
        final tasks = await from(response.data ?? []);
        final noMoreData = tasks.length < defaultPageSize;
        data.addAll(tasks);
        _prev = data.isEmpty ? null : data.last.id;
        emit(TasksSuccess(tasks: [...data], noMoreData: noMoreData));
      } else if (response is DataFailed) {
        emit(TasksFailed(error: response.error));
      }
    });
  }

  Future<void> refresh() async {
    if (isBusy) return;
    emit(TasksSuccess(tasks: [...data], noMoreData: false));
    data.clear();
    _prev = null;
    await getSuccessTasks();
  }

  void removeTask(TaskView task) {
    data.remove(task);
    if (_prev == task.id) {
      _prev = data.isEmpty ? null : data.last.id;
    }
    emit(const TasksLoading());
    emit(TasksSuccess(tasks: [...data], noMoreData: state.noMoreData));
    _taskRepository.removeTask(task.task);
  }
}
