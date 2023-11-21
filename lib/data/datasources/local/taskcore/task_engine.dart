// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pocket/data/datasources/local/taskcore/task_download.dart';
import 'package:pocket/utils/logger.dart';

import '../../../../domain/models/task_model.dart';
import '../../../../utils/html.dart';
import 'exceptions.dart';

typedef UpdateTaskCall = void Function(Task task);

class TaskEngine {
  final String _taskPrefixName = "taskcell";
  final String _jsonName = "config.json";
  final String _taskFolderSub = "pocket_media";

  final StreamController<DownNow?> progressNow = StreamController.broadcast();
  final StreamController<Task> completeTaskEvent = StreamController.broadcast();
  TaskCancelToken? _cancelToken;

  final List<Task> pendingTasks = [];
  final List<Task> failTasks = [];
  late Directory _taskFolder;
  Completer<void>? _taskCompletion;
  UpdateTaskCall? updateTaskCall;

  TaskEngine._internal() {
    getApplicationSupportDirectory().then((directory) {
      _taskFolder = Directory(directory.path + "/" + _taskFolderSub);
      _taskFolder.createSync(recursive: true);
      _startProcessing();
    });
  }

  Future<void> _startProcessing() async {
    while (true) {
      var pending = pendingTasks;
      if (pending.isNotEmpty) {
        Task task = pending.first;
        task.state = taskStateLoading;
        try {
          _cancelToken = TaskCancelToken(task);
          await download(task, _localFolder(task.id), (count, total) {
            progressNow
                .add(DownNow(task, total == 0 ? 0 : count * 100 ~/ total));
          }, _cancelToken!);
          task.state = taskStateFinish;
          await _updateConfigLocal(task);
          pendingTasks.remove(task);
          completeTaskEvent.add(await readTask(task.id));
        } catch (message, stack) {
          progressNow.add(null);
          logger.e('task cell fail', message, stack);
          task.state = taskStateFail;
          await _updateConfigLocal(task);
          pendingTasks.remove(task);
          failTasks.insert(0, task);
        } finally {
          _cancelToken = null;
        }
      } else {
        progressNow.add(null);
        _taskCompletion = Completer();
        await _taskCompletion?.future;
      }
    }
  }

  factory TaskEngine() => _instance;

  static late final TaskEngine _instance = TaskEngine._internal();

  startPendingTasks(List<Task> tasks) {
    pendingTasks.addAll(tasks);
    pendingTasks.sort((a, b) => b.createTime.compareTo(a.createTime));
    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
  }

  Future<bool> appendNewTask(Task task) async {
    var localSuccess = await _updateConfigLocal(task);
    if (!localSuccess) {
      return false;
    }
    // 3 append task to queue
    pendingTasks.insert(0, task);

    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
    logger.i("insert task: ${task.title}, complete completer");
    return true;
  }

  Future<void> removeTask(Task task) async {
    pendingTasks.removeWhere((element) => element.id == task.id);

    if (_cancelToken?.task.id == task.id) {
      _cancelToken?.cancel("use remove task cancel it");
      await Future.delayed(const Duration(seconds: 1));
    }
    var folder = _localFolder(task.id);
    if (folder.existsSync()) {
      folder.deleteSync(recursive: true);
    }
    failTasks.removeWhere((element) => element.id == task.id);
  }

  void retryTask(Task task) async {
    failTasks.removeWhere((element) => element.id == task.id);
    task.state = taskStateWaiting;
    pendingTasks.insert(0, task);
    await _updateConfigLocal(task);
    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
  }

  Future<Task?> _readTaskConfig(String path) async {
    if (path.split("/").last.startsWith(_taskPrefixName)) {
      var configFile = File('$path/$_jsonName');
      if (configFile.existsSync()) {
        var json = await configFile.readAsString();
        return Task.fromJson(jsonDecode(json));
      }
    }
    return null;
  }

  Future<bool> _updateConfigLocal(Task task) async {
    var taskJson = jsonEncode(task.toJson());
    // use createtime as part path, if task is to many, we can use path order and load by page
    var taskDirectory = _localFolder(task.id);
    try {
      await taskDirectory.create(recursive: true);
      var configFile = File('${taskDirectory.path}/$_jsonName');
      await configFile.writeAsString(taskJson);
    } catch (e) {
      logger.e(e);
      return false;
    }
    updateTaskCall?.call(task);
    return true;
  }

  Directory _localFolder(String taskId) {
    return Directory('${_taskFolder.path}/$_taskPrefixName-$taskId');
  }

  Directory taskDirectory(String taskId) => _localFolder(taskId);

  Future<List<Task>> readTasks(List<String> list) async {
    List<Task> tasks = [];
    for (var id in list) {
      try {
        var task = await readTask(id);
        tasks.add(task);
      } catch (e) {
        logger.e(e);
      }
    }
    return tasks;
  }

  Future<Task> readTaskDir(String dir) async {
    var task = await _readTaskConfig(dir);
    if (task == null) {
      throw LocalTaskNoFoundException(dir, message: "read task from $dir fail");
    }
    return task;
  }

  Future<Task> readTask(String taskId) async {
    var dir = _localFolder(taskId);
    var task = await _readTaskConfig(dir.path);
    if (task != null && task.state == taskStateFinish) {
      task.medias =  TaskEngine().taskLocalMedias(task, task.medias);
      if (task.cover != null) {
        task.cover = TaskEngine().taskLocalMedias(task, [task.cover!]).first;
      }
    }
    if (task == null) {
      throw LocalTaskNoFoundException(taskId, message: "task $taskId not found");
    }
    return task;
  }

  List<Media> taskLocalMedias(Task task, List<Media> files) {
    var folder = _localFolder(task.id).path + "/";
    return files
        .map((e) {
          var fileName = getFileNameFromUrl(e.url, type: e.type.convertUrlType());
          if (fileName != null) {
            return Media(folder + fileName, e.contentMainType);
          } else {
            return null;
          }
        })
        .whereType<Media>()
        .toList();
  }
}
