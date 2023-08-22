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

  StreamController<TaskSize> taskCount() {
    return TaskEngine().taskSize;
  }

  StreamController<List<Task>> pendingTaskStream() {
    return TaskEngine().pendingTaskStream;
  }

  StreamController<List<Task>> failTaskStream() {
    return TaskEngine().failTaskStream;
  }

  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return SpiderEngine().pendingUrlStream();
  }

  // success tasks
  Future<List<Task>> successTasks(String startId, int count) async {
    if (!_initCompleter.isCompleted) {
      await _initCompleter.future;
    }
    var tasks = TaskEngine().successTasks;
    var idx = max(0, tasks.indexWhere((element) => element.id == startId));
    return _parseLocalMedia(
        tasks.sublist(idx, min(idx + count, tasks.length)));
  }

  List<Task> _parseLocalMedia(List<Task> tasks) {
    for (var task in tasks) {
      _parseSingleLocalMedia(task);
    }
    return tasks;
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
    var tasks = [...TaskEngine().successTasks, ...TaskEngine().pendingTasks, ...TaskEngine().failTasks];
    var task = tasks.firstWhere((element) => element.id == id);
    return _parseSingleLocalMedia(task);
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

  List<Task> tasksByIds(List<String> list) {
    return TaskEngine().tasksByIds(list);
  }

  setAppendTaskCallback(AppendTaskCall callback) {
    TaskEngine().appendTaskCall = callback;
  }
}
