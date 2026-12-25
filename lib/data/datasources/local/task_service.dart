// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:pocket/data/datasources/local/taskcore/exceptions.dart';
import 'package:pocket/data/datasources/local/taskcore/task_engine.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';

class TaskService {
  StreamController<String> _exceptionRemoveTask = StreamController.broadcast();
  TaskService() {
    TaskEngine();
  }

  Future<Task> taskDetail(String id) async {
    return TaskEngine().readTask(id);
  }

  Future<Task> readTaskDir(String dir) async {
    return TaskEngine().readTaskDir(dir);
  }

  StreamController<DownNow?> downNow() {
    return TaskEngine().progressNow;
  }

  startPendingTasks(List<Task> tasks) {
    TaskEngine().startPendingTasks(tasks);
  }

  Future<bool> appendNewTask(Task task) {
    return TaskEngine().appendNewTask(task);
  }

  Future<void> removeTask(Task task) {
    return TaskEngine().removeTask(task);
  }
  
  Directory taskDirectory(String taskId) {
    return TaskEngine().taskDirectory(taskId);
  }

  void retryTask(Task task) {
    TaskEngine().retryTask(task);
  }

  Future<List<Task>> tasksByIds(List<String> list) async {
    List<Task> tasks = [];
    for (var id in list) {
      try {
        var task = await TaskEngine().readTask(id);
        tasks.add(task);
      } on LocalTaskNoFoundException catch (e) {
        logger.e("not found ${e.taskId}, run remove");
        _exceptionRemoveTask.add(e.taskId);
      } catch (e) {
        logger.e(e);
      }
    }
    return tasks;
  }

  setUpdateTaskCallback(UpdateTaskCall callback) {
    TaskEngine().updateTaskCall = callback;
  }

  StreamController<Task> completeTaskEvent() {
    return TaskEngine().completeTaskEvent;
  }

  Stream<String> exceptionRemove() {
    return _exceptionRemoveTask.stream;
  }
}
