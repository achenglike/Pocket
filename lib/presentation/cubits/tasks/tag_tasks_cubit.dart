// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/repositories/task_repository.dart';
import 'package:pocket/presentation/cubits/base/base_cubit.dart';

import '../../../domain/models/task_model.dart';
import '../../../utils/resources/data_state.dart';
import '../../models/task_view_model.dart';
import 'tasks_state.dart';

class TagTasksCubit extends BaseCubit<TasksState, List<TaskView>> {
  final TaskRepository _taskRepository;
  final defaultPageSize = 20;

  TagTasksCubit(this._taskRepository) : super(const TasksLoading(), []);

  int _page = 0;
  Tag? _tag;

  void setTag(Tag tag) {
    _tag = tag;
    emit(const TasksLoading());
    data.clear();
    _page = 0;
  }

  Future<void> getTagTasks() async {
    if (isBusy) return;
    if (state is TasksSuccess && state.noMoreData) return;
    await run(() async {
      final DataState<List<Task>> response = await _taskRepository
          .taskByTag(TagTaskListRequest(_page, defaultPageSize, tag: _tag));
      if (response is DataSuccess) {
        final tasks = await from(response.data ?? []);
        final noMoreData = tasks.length < defaultPageSize;

        data.addAll(tasks);
        _page++;
        emit(TasksSuccess(tasks: data, noMoreData: noMoreData));
      } else if (response is DataFailed) {
        emit(TasksFailed(error: response.error));
      }
    });
  }

  Future<void> refresh() async {
    if (isBusy) return;
    emit(TasksSuccess(tasks: [...data], noMoreData: false));
    data.clear();
    _page = 0;
    await getTagTasks();
  }
}
