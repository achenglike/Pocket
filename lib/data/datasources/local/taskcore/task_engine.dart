import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pocket/data/datasources/local/taskcore/task_download.dart';
import 'package:pocket/utils/logger.dart';

import '../../../../domain/models/task_model.dart';
import '../../../../utils/html.dart';

typedef UpdateTaskCall = void Function(Task task);

class TaskEngine {
  final String _taskPrefixName = "taskcell";
  final String _jsonName = "config.json";
  final String _taskFolderSub = "pocket_media";

  StreamController<DownNow?> progressNow = StreamController();

  final List<Task> pendingTasks = [];
  final List<Task> failTasks = [];
  late Directory _taskFolder;
  Completer<void>? _taskCompletion;
  UpdateTaskCall? updateTaskCall;

  TaskEngine._internal();

  Future<void> init() async {
    var directory = await getApplicationSupportDirectory();
    _taskFolder = Directory(directory.path + "/" + _taskFolderSub);
    await _taskFolder.create(recursive: true);
    // load tasks from local storage
    var paths = _taskFolder.listSync().map((e) => e.path);
    await Future.forEach<String>(paths, (path) async {
      var task = await _readTaskConfig(path);
      if (task != null) {
        // todo 从数据库中读取任务状态
        if (task.state != taskStateFinish) {
          pendingTasks.add(task);
        }
      }
    });
    pendingTasks.sort((a, b) => b.createTime.compareTo(a.createTime));
    _startProcessing();
  }

  Future<void> _startProcessing() async {
    while (true) {
      var pending = pendingTasks;
      if (pending.isNotEmpty) {
        Task task = pending.first;
        try {
          await download(task, _localFolder(task.id), (count, total) {
            progressNow
                .add(DownNow(task, total == 0 ? 0 : count * 100 ~/ total));
          });
          task.state = taskStateFinish;
          _updateConfigLocal(task);
          pendingTasks.remove(task);
        } catch (message) {
          progressNow.add(null);
          logger.e(message);
          task.state = taskStateFail;
          _updateConfigLocal(task);
          pendingTasks.remove(task);
          failTasks.insert(0, task);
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

  Future<bool> appendTask(
      String url, String redirectUrl, String title, String content,
      {bool richText = false,
      String cover = "",
      List<String> images = const [],
      List<String> videos = const [],
      List<String> files = const []}) async {
    // 1 create task
    Task task = newTask(url, redirectUrl, title, content,
        cover: cover,
        richText: richText,
        images: images,
        videos: videos,
        files: files);
    // 2 create task local config
    var localSuccess = await _updateConfigLocal(task);
    if (!localSuccess) {
      return false;
    }
    // 3 append task to queue
    pendingTasks.insert(0, task);

    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
    logger.i("insert task: $title, complete completer");
    return true;
  }

  void removeTask(Task task) {
    var folder = _localFolder(task.id);
    if (folder.existsSync()) {
      folder.deleteSync(recursive: true);
    }
    pendingTasks.removeWhere((element) => element.id == task.id);
    failTasks.removeWhere((element) => element.id == task.id);
  }

  void retryTask(Task task) {
    failTasks.removeWhere((element) => element.id == task.id);
    pendingTasks.insert(0, task);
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

  Future<List<Task>> readTasks(List<String> list) async {
    List<Task> tasks = [];
    for (var id in list) {
      var task = await readTask(id);
      try {
        tasks.add(task);
      } catch (e) {
        logger.e(e);
      }
    }
    return tasks;
  }

  Future<Task> readTask(String taskId) async {
    var dir = _localFolder(taskId);
    var task = await _readTaskConfig(dir.path);
    if (task != null && task.state == taskStateFinish) {
      task.images = TaskEngine().taskLocalMedias(task, task.images);
      task.videos = TaskEngine().taskLocalMedias(task, task.videos);
      task.files = TaskEngine().taskLocalMedias(task, task.files);
      if (task.cover.isNotEmpty) {
        task.cover = TaskEngine().taskLocalMedias(task, [task.cover]).first;
      }
    }
    if (task == null) {
      throw Exception("task $taskId not found");
    }
    return task;
  }

  List<String> taskLocalMedias(Task task, List<String> files) {
    var folder = _localFolder(task.id).path + "/";
    return files
        .map((url) => getFileNameFromUrl(url))
        .where((element) => element != null)
        .map((e) => folder + e!)
        .toList();
  }
}
