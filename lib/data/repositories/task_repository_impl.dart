import 'dart:async';

import 'package:pocket/data/datasources/local/database/convert/bean_convert.dart';
import 'package:pocket/data/datasources/local/task_service.dart';
import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/domain/repositories/task_repository.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/resources/data_state.dart';
import 'package:tuple/tuple.dart';

import '../datasources/local/database/beans.dart';
import '../datasources/local/database_service.dart';

class TaskRepositoryImpl extends TaskRepository {
  final TaskService taskService;
  final DatabaseService databaseService;

  TaskRepositoryImpl(this.taskService, this.databaseService);

  @override
  Future<DataState<List<Task>>> getFinishTasks(TaskListRequest request) async {
    try {
      var tasks = await databaseService.tasks(request.prevId, request.pageSize, taskStateFinish);
      return DataSuccess(await taskBeansToTasks(taskService, tasks));
    } on Exception catch (e, stacktrace) {
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  Stream<List<Task>> pendingTaskStream() {
    return databaseService
        .pendingTaskStream()
        .asyncMap((event) => taskBeansToTasks(taskService, event));
  }

  @override
  Stream<List<Task>> failTaskStream() {
    return databaseService
        .failTaskStream()
        .asyncMap((event) => taskBeansToTasks(taskService, event));
  }

  @override
  void commitTaskUrl(String url) {
    taskService.commitTaskUrl(url);
  }

  @override
  Future<DataState<Task>> taskDetail(String id) async {
    try {
      var task = await taskService.taskDetail(id);
      return DataSuccess(task);
    } on Exception catch (e) {
      return DataFailed(e);
    }
  }

  @override
  StreamController<DownNow?> downNow() {
    return taskService.downNow();
  }

  @override
  Stream<TaskSize> taskSize() {
    return databaseService.taskSize();
  }

  @override
  StreamController<String?> urlParsing() {
    return taskService.urlParsing();
  }

  @override
  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return taskService.pendingUrlStream();
  }

  @override
  Future<void> removeTask(Task task) async {
    bool removed = await databaseService.taskDelete(task.toTaskBean());
    if (removed) {
      return taskService.removeTask(task);
    } else {
      throw Exception("remove task failed");
    }
  }

  @override
  void retryTask(Task task) {
    return taskService.retryTask(task);
  }

  @override
  void removeUrl(String url) {
    return taskService.removeUrl(url);
  }

  @override
  void retryUrl(String url) {
    return taskService.retryUrl(url);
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
