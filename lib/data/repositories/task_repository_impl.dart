// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';

import 'package:pocket/data/datasources/local/database/convert/bean_convert.dart';
import 'package:pocket/data/datasources/local/task_service.dart';
import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/domain/repositories/task_repository.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/resources/data_state.dart';

import '../datasources/local/database/beans.dart';
import '../datasources/local/database_service.dart';

class TaskRepositoryImpl extends TaskRepository {
  final TaskService _taskService;
  final DatabaseService _databaseService;

  TaskRepositoryImpl(this._taskService, this._databaseService) {
    _taskService.exceptionRemove().listen((taskId) {
      _databaseService.taskDeleteById(taskId);
    });
  }


  @override
  Future<DataState<List<Task>>> taskByTag(TagTaskListRequest request) async {
    try {
      var tasks = await _databaseService.taskByTag(
          request.page, request.pageSize, request.tag);
      var result = await taskBeansToTasks(_taskService, tasks);
      return DataSuccess(result);
    } on Exception catch (e, stacktrace) {
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  Future<DataState<List<Task>>> searchTask(TaskSearchRequest request) async {
    try {
      var tasks = await _databaseService.searchTask(
          request.page, request.pageSize, request.search);
      var result = await taskBeansToTasks(_taskService, tasks);
      return DataSuccess(result);
    } on Exception catch (e, stacktrace) {
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  Future<DataState<List<Task>>> getFinishTasks(TaskListRequest request) async {
    try {
      var tasks = await _databaseService.tasks(request.prevId, request.pageSize, taskStateFinish);
      return DataSuccess(await taskBeansToTasks(_taskService, tasks));
    } on Exception catch (e, stacktrace) {
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  Stream<List<Task>> pendingTaskStream() {
    return _databaseService
        .pendingTaskStream()
        .asyncMap((event) => taskBeansToTasks(_taskService, event));
  }

  @override
  Stream<List<Task>> failTaskStream() {
    return _databaseService
        .failTaskStream()
        .asyncMap((event) => taskBeansToTasks(_taskService, event));
  }

  @override
  Future<DataState<Task>> taskDetail(String id) async {
    try {
      var task = await _taskService.taskDetail(id);
      return DataSuccess(task);
    } on Exception catch (e) {
      return DataFailed(e);
    }
  }

  @override
  StreamController<DownNow?> downNow() {
    return _taskService.downNow();
  }

  @override
  Stream<TaskSize> taskSize() {
    return _databaseService.taskSize();
  }

  @override
  Future<void> removeTask(Task task) async {
    await _taskService.removeTask(task);
    bool removed = await _databaseService.taskDelete(task.toTaskBean());
    if (!removed) {
      throw Exception("remove task failed");
    }
  }

  @override
  void retryTask(Task task) {
    return _taskService.retryTask(task);
  }

  @override
  StreamController<Task> completeTaskEvent() {
    return _taskService.completeTaskEvent();
  }
}

Future<List<Task>> taskBeansToTasks(
    TaskService taskService, List<TaskBean> taskBeans) {
  List<String> taskIds = taskBeans
      .map((e) => e.persistenceId)
      .where((element) => element != null)
      .cast<String>()
      .toList();
  return taskService.tasksByIds(taskIds);
}
