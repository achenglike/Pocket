import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pocket/data/datasources/local/taskcore/task_download.dart';
import 'package:pocket/utils/logger.dart';

import '../../../../domain/models/task_model.dart';
import '../../../../utils/html.dart';

typedef AppendTaskCall = void Function(Task task);

class TaskEngine {
  final String _taskPrefixName = "taskcell";
  final String _jsonName = "config.json";
  final String _taskFolderSub = "pocket_media";

  StreamController<DownNow?> progressNow = StreamController();
  StreamController<TaskSize> taskSize = StreamController();
  StreamController<List<Task>> pendingTaskStream = StreamController();
  StreamController<List<Task>> failTaskStream = StreamController();

  final List<Task> successTasks = [];
  final List<Task> pendingTasks = [];
  final List<Task> failTasks = [];
  late Directory _taskFolder;
  Completer<void>? _taskCompletion;
  AppendTaskCall? appendTaskCall;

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
        if (task.state == taskStateFinish) {
          successTasks.add(task);
        } else {
          pendingTasks.add(task);
        }
      }
    });
    successTasks.sort((a, b) => b.createTime.compareTo(a.createTime));
    pendingTasks.sort((a, b) => b.createTime.compareTo(a.createTime));
    _updateTaskSize();
    _startProcessing();
  }

  Future<void> _startProcessing() async {
    while (true) {
      // var pending = successTasks.where((element) =>
      //     element.state == taskStateWaiting ||
      //     element.state == taskStateLoading);
      var pending = pendingTasks;
      if (pending.isNotEmpty) {
        Task task = pending.first;
        try {
          await download(task, _localFolder(task), (count, total) {
            progressNow
                .add(DownNow(task, total == 0 ? 0 : count * 100 ~/ total));
          });
          task.state = taskStateFinish;
          _updateConfigLocal(task);
          pendingTasks.remove(task);
          successTasks.insert(0, task);
        } catch (message) {
          progressNow.add(null);
          logger.e(message);
          task.state = taskStateFail;
          pendingTasks.remove(task);
          failTasks.insert(0, task);
        }
        _updateTaskSize();
      } else {
        progressNow.add(null);
        _taskCompletion = Completer();
        await _taskCompletion?.future;
      }
    }
  }

  factory TaskEngine() => _instance;

  static late final TaskEngine _instance = TaskEngine._internal();

  Future<bool> appendTask(String url, String redirectUrl, String title, String content,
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
    appendTaskCall?.call(task);
    _updateTaskSize();

    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
    logger.i("insert task: $title, complete completer");
    return true;
  }

  void removeTask(Task task) {
    var folder = _localFolder(task);
    if (folder.existsSync()) {
      folder.deleteSync(recursive: true);
    }
    successTasks.removeWhere((element) => element.id == task.id);
    pendingTasks.removeWhere((element) => element.id == task.id);
    failTasks.removeWhere((element) => element.id == task.id);
    _updateTaskSize();
  }


  void retryTask(Task task) {
    failTasks.removeWhere((element) => element.id == task.id);
    pendingTasks.insert(0, task);
    _updateTaskSize();
    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
  }


  List<Task> tasksByIds(List<String> list) {
    var taskMap = <String, Task>{};
    // Add tasks from successTasks to the map
    for (var task in successTasks) {
      taskMap[task.id] = task;
    }
    // Add tasks from pendingTasks to the map, if not already present
    for (var task in pendingTasks) {
      if (!taskMap.containsKey(task.id)) {
        taskMap[task.id] = task;
      }
    }
    // Add tasks from failTasks to the map, if not already present
    for (var task in failTasks) {
      if (!taskMap.containsKey(task.id)) {
        taskMap[task.id] = task;
      }
    }
    // Create the final list of tasks based on the input list
    var tasks = list.map((id) => taskMap[id]).whereType<Task>().toList();
    return tasks;
  }

  void _updateTaskSize() {
    taskSize.add(
        TaskSize(successTasks.length, pendingTasks.length, failTasks.length));
    pendingTaskStream.add([...pendingTasks]);
    failTaskStream.add([...failTasks]);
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
    var taskDirectory = _localFolder(task);
    try {
      await taskDirectory.create(recursive: true);
      var configFile = File('${taskDirectory.path}/$_jsonName');
      await configFile.writeAsString(taskJson);
    } catch (e) {
      logger.e(e);
      return false;
    }
    return true;
  }

  Directory _localFolder(Task task) {
    return Directory(
        '${_taskFolder.path}/$_taskPrefixName-${task.createTime}-${task.id}');
  }

  List<String> taskLocalMedias(Task task, List<String> files) {
    var folder = _localFolder(task).path + "/";
    return files
        .map((url) => getFileNameFromUrl(url))
        .where((element) => element != null)
        .map((e) => folder + e!)
        .toList();
  }
}
