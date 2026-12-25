// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';

import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:tuple/tuple.dart';

import '../../utils/resources/data_state.dart';

abstract class TaskRepository {

  Future<DataState<List<Task>>> taskByTag(TagTaskListRequest request);

  Future<DataState<List<Task>>> searchTask(TaskSearchRequest request);

  Future<DataState<List<Task>>> getFinishTasks(TaskListRequest request);

  Future<DataState<Task>> taskDetail(String id);

  StreamController<DownNow?> downNow();

  Stream<TaskSize> taskSize();

  Stream<List<Task>> pendingTaskStream();

  Stream<List<Task>> failTaskStream();

  Future<void> removeTask(Task task);

  void retryTask(Task task);

  StreamController<Task> completeTaskEvent();
}
