import 'dart:async';
import 'dart:math';

import 'package:pocket/data/datasources/local/taskcore/task_engine.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:tuple/tuple.dart';

import 'spider/spider_engine.dart';

class TaskService {
  final Completer<void> _initCompleter = Completer();

  TaskService() {
    TaskEngine()
        .init()
        .then((value) => SpiderEngine())
        .then((value) => {_initCompleter.complete()});
  }

  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return SpiderEngine().pendingUrlStream();
  }


  Task _parseSingleLocalMedia(Task task) {
    task.images = TaskEngine().taskLocalMedias(task, task.images);
    task.videos = TaskEngine().taskLocalMedias(task, task.videos);
    task.files = TaskEngine().taskLocalMedias(task, task.files);
    if (task.cover.isNotEmpty) {
      task.cover = TaskEngine().taskLocalMedias(task, [task.cover]).first;
    }
    return task;
  }

  void commitTaskUrl(String url) {
    SpiderEngine().process(url);
  }

  StreamController<String?> urlParsing() {
    return SpiderEngine().spiderParsing;
  }

  Future<Task> taskDetail(String id) async {
    return TaskEngine().readTask(id);
  }

  StreamController<DownNow?> downNow() {
    return TaskEngine().progressNow;
  }

  void removeTask(Task task) {
    TaskEngine().removeTask(task);
  }

  void retryTask(Task task) {
    TaskEngine().retryTask(task);
  }

  void removeUrl(String url) {
    SpiderEngine().removeUrl(url);
  }

  void retryUrl(String url) {
    SpiderEngine().retryUrl(url);
  }

  Future<List<Task>> tasksByIds(List<String> list) {
    return TaskEngine().readTasks(list);
  }

  setUpdateTaskCallback(UpdateTaskCall callback) {
    TaskEngine().updateTaskCall = callback;
  }
}
